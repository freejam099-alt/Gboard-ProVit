import Flutter
import UIKit
import Security
import AVFoundation
import Speech
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        if let url = launchOptions?[.url] as? URL, url.scheme == "gboardpro" {
            GboardNativeBridge.shared.queueDeepLink(url)
        }
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    override func application(
        _ app: UIApplication,
        open url: URL,
        options: [UIApplication.OpenURLOptionsKey: Any] = [:]
    ) -> Bool {
        if url.scheme == "gboardpro" {
            GboardNativeBridge.shared.queueDeepLink(url)
            return true
        }
        return super.application(app, open: url, options: options)
    }

    func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
        GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
        GboardNativeBridge.shared.attach(messenger: engineBridge.applicationRegistrar.messenger())
    }
}

final class GboardNativeBridge: NSObject, FlutterStreamHandler {
    static let shared = GboardNativeBridge()

    private let suiteName = "group.com.smartworldarafath.gboardpro"
    private let darwinNotifyName = "com.smartworldarafath.gboardpro.prefsChanged"
    private let stateService = "com.smartworldarafath.gboardpro.shared_state.v1"
    private let stateAccount = "preferences"
    private let apiKeyService = "com.smartworldarafath.gboardpro.gemini_api_key.v1"
    private let apiKeyAccount = "gemini_user_key"
    private let defaultsStateKey = "flutter_shared_state_json_v1"

    private var methodChannel: FlutterMethodChannel?
    private var eventSink: FlutterEventSink?
    private var pendingDeepLinkHost: String?

    private let audioEngine = AVAudioEngine()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var isListening = false

    private override init() {
        super.init()
        registerDarwinObserver()
    }

    func attach(messenger: FlutterBinaryMessenger) {
        let mChannel = FlutterMethodChannel(
            name: "com.smartworldarafath.gboardpro/bridge",
            binaryMessenger: messenger
        )
        mChannel.setMethodCallHandler { [weak self] call, result in
            self?.handle(call: call, result: result)
        }
        self.methodChannel = mChannel

        let eChannel = FlutterEventChannel(
            name: "com.smartworldarafath.gboardpro/events",
            binaryMessenger: messenger
        )
        eChannel.setStreamHandler(self)
    }

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        self.eventSink = events
        if let route = pendingDeepLinkHost {
            pendingDeepLinkHost = nil
            DispatchQueue.main.async {
                events(["type": "deep_link", "route": route])
            }
        }
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        self.eventSink = nil
        return nil
    }

    func queueDeepLink(_ url: URL) {
        guard url.scheme == "gboardpro" else { return }
        let route = url.host ?? "settings"
        if let sink = eventSink {
            DispatchQueue.main.async {
                sink(["type": "deep_link", "route": route])
            }
        } else {
            pendingDeepLinkHost = route
        }
    }

    private func registerDarwinObserver() {
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        let observer = Unmanaged.passUnretained(self).toOpaque()
        let callback: CFNotificationCallback = { _, obs, _, _, _ in
            guard let obs else { return }
            let bridge = Unmanaged<GboardNativeBridge>.fromOpaque(obs).takeUnretainedValue()
            DispatchQueue.main.async {
                bridge.eventSink?(["type": "prefs_changed"])
            }
        }
        CFNotificationCenterAddObserver(
            center,
            observer,
            callback,
            darwinNotifyName as CFString,
            nil,
            .deliverImmediately
        )
    }

    private func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
        let args = call.arguments as? [String: Any]
        switch call.method {
        case "loadStateJson":
            result(loadKeychainString(service: stateService, account: stateAccount)
                   ?? sharedDefaults.string(forKey: defaultsStateKey))

        case "saveStateJson":
            guard let json = args?["json"] as? String else {
                result(false)
                return
            }
            sharedDefaults.set(json, forKey: defaultsStateKey)
            saveKeychainString(json, service: stateService, account: stateAccount)
            postDarwinNotification()
            result(true)

        case "saveGeminiApiKey":
            let key = (args?["key"] as? String) ?? ""
            saveKeychainString(key, service: apiKeyService, account: apiKeyAccount)
            postDarwinNotification()
            result(true)

        case "loadGeminiApiKey":
            result(loadKeychainString(service: apiKeyService, account: apiKeyAccount) ?? "")

        case "copyToClipboard":
            if let text = args?["text"] as? String {
                UIPasteboard.general.string = text
            }
            result(true)

        case "openUrl":
            if let urlStr = args?["url"] as? String, let url = URL(string: urlStr) {
                DispatchQueue.main.async {
                    UIApplication.shared.open(url)
                }
            }
            result(true)

        case "openAppSettings":
            if let url = URL(string: UIApplication.openSettingsURLString) {
                DispatchQueue.main.async {
                    UIApplication.shared.open(url)
                }
            }
            result(true)

        case "getPendingDeepLink":
            let route = pendingDeepLinkHost
            pendingDeepLinkHost = nil
            result(route)

        case "getDeviceSummary":
            let d = UIDevice.current
            let sys = d.userInterfaceIdiom == .pad ? "iPadOS" : "iOS"
            result("\(d.model) (\(sys) \(d.systemVersion))")

        case "checkKeyboardEnabled":
            let keyboards = UserDefaults.standard.dictionaryRepresentation()["AppleKeyboards"] as? [String] ?? []
            let enabled = keyboards.contains { $0.localizedCaseInsensitiveContains("gboardpro") }
            result(enabled)

        case "getNotificationStatus":
            UNUserNotificationCenter.current().getNotificationSettings { settings in
                DispatchQueue.main.async {
                    result(settings.authorizationStatus == .authorized ? "Authorized" : "Not Authorized")
                }
            }

        case "requestNotificationPermission":
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                DispatchQueue.main.async {
                    result(granted)
                }
            }

        case "startSpeechRecognition":
            let localeId = (args?["locale"] as? String) ?? "en-US"
            startSpeech(localeIdentifier: localeId)
            result(true)

        case "stopSpeechRecognition":
            stopSpeech()
            result(true)

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private var sharedDefaults: UserDefaults {
        UserDefaults(suiteName: suiteName) ?? .standard
    }

    private func postDarwinNotification() {
        let name = CFNotificationName(darwinNotifyName as CFString)
        CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), name, nil, nil, true)
    }

    private func saveKeychainString(_ value: String, service: String, account: String) {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        let baseQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        if trimmed.isEmpty && service == apiKeyService {
            SecItemDelete(baseQuery as CFDictionary)
            return
        }
        guard let data = trimmed.data(using: .utf8) else { return }
        let status = SecItemUpdate(baseQuery as CFDictionary, [kSecValueData as String: data] as CFDictionary)
        if status == errSecItemNotFound {
            var addQuery = baseQuery
            addQuery[kSecValueData as String] = data
            addQuery[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
            _ = SecItemAdd(addQuery as CFDictionary, nil)
        } else if status != errSecSuccess {
            SecItemDelete(baseQuery as CFDictionary)
            var addQuery = baseQuery
            addQuery[kSecValueData as String] = data
            addQuery[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
            _ = SecItemAdd(addQuery as CFDictionary, nil)
        }
    }

    private func loadKeychainString(service: String, account: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data,
              let str = String(data: data, encoding: .utf8) else {
            return nil
        }
        return str
    }

    private func startSpeech(localeIdentifier: String) {
        SFSpeechRecognizer.requestAuthorization { [weak self] authStatus in
            DispatchQueue.main.async {
                guard let self else { return }
                switch authStatus {
                case .authorized:
                    AVAudioSession.sharedInstance().requestRecordPermission { granted in
                        DispatchQueue.main.async {
                            if granted {
                                self.beginAudioRecognition(localeIdentifier: localeIdentifier)
                            } else {
                                self.emitSpeechError("Microphone permission denied. Enable it in Settings > Gboard Pro.")
                            }
                        }
                    }
                case .denied, .restricted:
                    self.emitSpeechError("Speech Recognition permission denied. Enable it in iOS Settings > Privacy & Security.")
                default:
                    self.emitSpeechError("Speech Recognition unavailable on this device.")
                }
            }
        }
    }

    private func beginAudioRecognition(localeIdentifier: String) {
        stopSpeech()
        let candidate = localeIdentifier.isEmpty ? "en-US" : localeIdentifier
        let recognizer = SFSpeechRecognizer(locale: Locale(identifier: candidate))
            ?? SFSpeechRecognizer(locale: Locale(identifier: "en-US"))

        guard let recognizer, recognizer.isAvailable else {
            emitSpeechError("Speech recognizer temporarily unavailable.")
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
                emitSpeechError("Microphone format unavailable. Check mic permissions and try again.")
                stopSpeech()
                return
            }

            inputNode.removeTap(onBus: 0)
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
                request.append(buffer)
                guard let channelData = buffer.floatChannelData?[0] else { return }
                let count = Int(buffer.frameLength)
                guard count > 0 else { return }
                var sum: Float = 0
                for i in 0..<count { sum += abs(channelData[i]) }
                let avg = min(1.0, Double(sum / Float(count)) * 14.0)
                DispatchQueue.main.async {
                    self?.eventSink?(["type": "speech_audio", "level": avg])
                }
            }

            audioEngine.prepare()
            try audioEngine.start()
            isListening = true
            eventSink?(["type": "speech_state", "listening": true, "locale": recognizer.locale.identifier])

            recognitionTask = recognizer.recognitionTask(with: request) { [weak self] res, err in
                DispatchQueue.main.async {
                    guard let self else { return }
                    if let res {
                        self.eventSink?([
                            "type": "speech_partial",
                            "text": res.bestTranscription.formattedString,
                            "isFinal": res.isFinal
                        ])
                    }
                    if let err {
                        self.emitSpeechError(err.localizedDescription)
                        self.stopSpeech()
                    } else if res?.isFinal ?? false {
                        self.stopSpeech()
                    }
                }
            }
        } catch {
            emitSpeechError(error.localizedDescription)
            stopSpeech()
        }
    }

    private func emitSpeechError(_ msg: String) {
        eventSink?(["type": "speech_error", "message": msg])
    }

    private func stopSpeech() {
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask?.cancel()
        recognitionTask = nil
        if isListening {
            isListening = false
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
            eventSink?(["type": "speech_state", "listening": false])
        }
    }
}
