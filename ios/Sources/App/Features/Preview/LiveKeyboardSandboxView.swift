import SwiftUI

struct LiveKeyboardSandboxView: View {
    @EnvironmentObject private var store: GboardSettingsStore
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    let palette: GboardPalette
    @State private var sampleText = ""
    @State private var undoHistory: [String] = []
    @State private var showRamblerSheet = false
    @State private var statusBanner = ""

    private var previewHeight: CGFloat {
        let isWidePad = (UIDevice.current.userInterfaceIdiom == .pad && horizontalSizeClass != .compact)
        let base: CGFloat = isWidePad ? 330 : 284
        let extra: CGFloat = store.numberRowEnabled ? (isWidePad ? 52 : 44) : 0
        return base + extra
    }

    var body: some View {
        ZStack {
            palette.windowBackground.ignoresSafeArea()
            VStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("LIVE IPHONE / IPAD KEYBOARD SANDBOX")
                        .font(.system(size: 11.5, weight: .bold))
                        .tracking(0.8)
                        .foregroundColor(palette.accent)
                    TextField("Tap here or use the interactive keyboard below...", text: $sampleText, axis: .vertical)
                        .lineLimit(3...6)
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 12).fill(palette.surfaceAlt))
                        .foregroundColor(palette.textPrimary)
                    if !statusBanner.isEmpty {
                        Text(statusBanner)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(palette.accent)
                    }
                }
                .padding(16)
                .gboardCard(palette: palette)
                .padding(.horizontal, 16)

                Spacer()

                InAppKeyboardPreviewContainer(
                    palette: palette,
                    store: store,
                    onInsertText: { text in
                        sampleText.append(text)
                        statusBanner = ""
                    },
                    onBackspace: {
                        if !sampleText.isEmpty { sampleText.removeLast() }
                    },
                    canUndo: store.undoButtonEnabled && !undoHistory.isEmpty,
                    onUndo: {
                        if let prev = undoHistory.popLast() {
                            sampleText = prev
                            statusBanner = "Undid last AI rewrite."
                        }
                    },
                    onOpenRambler: {
                        showRamblerSheet = true
                    },
                    onApplyWritingTool: { style in
                        guard store.aiWritingToolsEnabled else {
                            statusBanner = "Enable AI Writing Tools in Pro > Advanced Settings."
                            return
                        }
                        let trimmed = sampleText.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else {
                            statusBanner = "Type a sentence above first, or tap the glowing Mic orb to speak!"
                            return
                        }
                        undoHistory.append(sampleText)
                        let apiKey = KeychainSharedBridge.loadGeminiApiKey()
                        if store.writingToolsBackend == "cloud" && !apiKey.isEmpty {
                            statusBanner = "Applying \(style.title) with Gemini AI..."
                            Task {
                                let res = await GeminiRamblerEngine.transformAsync(trimmed, style: style, apiKey: apiKey, backend: store.writingToolsBackend)
                                sampleText = res.text
                                statusBanner = res.usedCloudAI ? "✓ \(style.title) (Gemini Cloud)" : "✓ \(style.title) (On-Device)"
                            }
                        } else {
                            sampleText = GeminiRamblerEngine.transform(trimmed, style: style)
                            statusBanner = "✓ Applied \(style.title)"
                        }
                    }
                )
                .frame(height: previewHeight)
            }
            .frame(maxWidth: 740)
            .frame(maxWidth: .infinity)
            .padding(.top, 10)
        }
        .navigationTitle("Live Keyboard")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showRamblerSheet) {
            RamblerDictationSheet(palette: palette, autoStart: true) { dictated in
                if !sampleText.isEmpty && !sampleText.hasSuffix(" ") {
                    sampleText.append(" ")
                }
                sampleText.append(dictated)
            }
            .environmentObject(store)
        }
    }
}
