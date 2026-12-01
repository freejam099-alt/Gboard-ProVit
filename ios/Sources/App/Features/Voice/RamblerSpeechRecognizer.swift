import Foundation
import AVFoundation
import Speech

@MainActor
final class RamblerSpeechRecognizer: ObservableObject {
    @Published var isListening = false
    @Published var rawTranscript = ""
    @Published var cleanedTranscript = ""
    @Published var statusMessage = "Tap the mic and just speak naturally..."
    @Published var audioLevel: Double = 0.0
    @Published var authorizationGranted = false
    @Published var isProcessingAI = false
    @Published var canUndo = false

    private let audioEngine = AVAudioEngine()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var speechRecognizer: SFSpeechRecognizer?
    private var activeLocaleId: String = "en-US"
    private var undoHistory: [String] = []

    init(localeIdentifier: String = "en-US") {
        configureLocale(localeIdentifier)
    }

    func configureLocale(_ localeIdentifier: String) {
        let candidate = localeIdentifier.isEmpty ? "en-US" : localeIdentifier
        if let rec = SFSpeechRecognizer(locale: Locale(identifier: candidate)), rec.isAvailable {
            speechRecognizer = rec
            activeLocaleId = candidate
        } else {
            speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
            activeLocaleId = "en-US"
        }
    }

    func requestPermissionsAndStart() {
        SFSpeechRecognizer.requestAuthorization { [weak self] authStatus in
            Task { @MainActor [weak self] in
                guard let self else { return }
                switch authStatus {
                case .authorized:
                    AVAudioSession.sharedInstance().requestRecordPermission { granted in
                        Task { @MainActor [weak self] in
                            guard let self else { return }
                            self.authorizationGranted = granted
                            if granted {
                                self.startSession()
                            } else {
                                self.statusMessage = "Microphone permission is required. Enable it in Settings > Gboard Pro."
                            }
                        }
                    }
                case .denied, .restricted:
                    self.statusMessage = "Speech Recognition permission denied. Enable it in Settings > Privacy & Security."
                case .notDetermined:
                    self.statusMessage = "Waiting for Speech Recognition permission..."
                @unknown default:
                    self.statusMessage = "Speech Recognition unavailable on this device."
                }
            }
        }
    }

    func toggle() {
        if isListening {
            stop()
        } else {
            requestPermissionsAndStart()
        }
    }

    func startSession() {
        stop()

        if speechRecognizer == nil {
            configureLocale(activeLocaleId)
        }
        guard let recognizer = speechRecognizer, recognizer.isAvailable else {
            statusMessage = "Speech recognizer unavailable right now. You can type or paste below to use AI Writing Tools."
            return
        }

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)

            let request = SFSpeechAudioBufferRecognitionRequest()
            request.shouldReportPartialResults = true
            self.recognitionRequest = request

            let inputNode = audioEngine.inputNode
            let recordingFormat = inputNode.outputFormat(forBus: 0)
            guard recordingFormat.sampleRate > 0 && recordingFormat.channelCount > 0 else {
                statusMessage = "Microphone format unavailable. Check mic permissions and retry."
                stop()
                return
            }
            inputNode.removeTap(onBus: 0)
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
                request.append(buffer)
                guard let channelData = buffer.floatChannelData?[0] else { return }
                let count = Int(buffer.frameLength)
                guard count > 0 else { return }
                var sum: Float = 0
                for i in 0..<count {
                    sum += abs(channelData[i])
                }
                let avg = Double(sum / Float(count))
                Task { @MainActor [weak self] in
                    self?.audioLevel = min(1.0, avg * 14.0)
                }
            }

            audioEngine.prepare()
            try audioEngine.start()
            isListening = true
            statusMessage = "Listening via Gemini Rambler (\(activeLocaleId))..."

            recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    if let result {
                        let spoken = result.bestTranscription.formattedString
                        self.rawTranscript = spoken
                        switch GeminiRamblerEngine.resolveVoiceAction(spoken, existingContext: "") {
                        case .undoLast:
                            self.undoLastEdit()
                        case .clearAll, .clearLastSentence:
                            self.pushUndoIfChanged()
                            self.cleanedTranscript = ""
                        case .replaceDocument(let text), .insert(let text):
                            self.cleanedTranscript = text
                        }
                    }
                    if let error {
                        if self.cleanedTranscript.isEmpty {
                            self.statusMessage = "Tap the mic and speak clearly (\(error.localizedDescription))."
                        }
                        self.stop()
                    } else if result?.isFinal ?? false {
                        self.stop()
                    }
                }
            }
        } catch {
            statusMessage = "Could not start audio engine: \(error.localizedDescription)"
            stop()
        }
    }

    func applyStyle(_ style: WritingToolStyle, backend: String) {
        let source = cleanedTranscript.isEmpty ? rawTranscript : cleanedTranscript
        guard !source.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            statusMessage = "Speak or type some text first, then tap an AI Writing Tool."
            return
        }
        pushUndoIfChanged()
        let key = KeychainSharedBridge.loadGeminiApiKey()
        if backend == "cloud" && !key.isEmpty {
            isProcessingAI = true
            statusMessage = "Refining with Gemini AI (\(style.title))..."
            Task { @MainActor [weak self] in
                guard let self else { return }
                let result = await GeminiRamblerEngine.transformAsync(source, style: style, apiKey: key, backend: backend)
                self.cleanedTranscript = result.text
                self.isProcessingAI = false
                self.statusMessage = result.usedCloudAI
                    ? "Refined with Gemini Cloud AI (\(style.title))."
                    : "Refined cleanly offline (\(style.title))."
            }
        } else {
            cleanedTranscript = GeminiRamblerEngine.transform(source, style: style)
            statusMessage = "Applied \(style.title)!"
        }
    }

    func polishVoiceWithAI(backend: String) {
        let source = rawTranscript.isEmpty ? cleanedTranscript : rawTranscript
        guard !source.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        pushUndoIfChanged()
        let key = KeychainSharedBridge.loadGeminiApiKey()
        isProcessingAI = true
        Task { @MainActor [weak self] in
            guard let self else { return }
            let result = await GeminiRamblerEngine.processVoiceWithAI(source, apiKey: key, backend: backend)
            self.cleanedTranscript = result.text
            self.isProcessingAI = false
            self.statusMessage = result.usedCloudAI ? "Polished via Gemini Cloud AI." : "Tidied with on-device Rambler."
        }
    }

    func undoLastEdit() {
        guard let prev = undoHistory.popLast() else { return }
        cleanedTranscript = prev
        canUndo = !undoHistory.isEmpty
        statusMessage = "Reverted previous edit."
    }

    private func pushUndoIfChanged() {
        if !cleanedTranscript.isEmpty && undoHistory.last != cleanedTranscript {
            undoHistory.append(cleanedTranscript)
            canUndo = true
        }
    }

    func stop() {
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask?.cancel()
        recognitionTask = nil
        isListening = false
        audioLevel = 0
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        if !cleanedTranscript.isEmpty && !isProcessingAI {
            statusMessage = "Tap ✓ to save and paste directly from Gboard Pro."
        }
    }
}
