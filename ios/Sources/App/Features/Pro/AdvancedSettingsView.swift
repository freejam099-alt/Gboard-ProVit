import SwiftUI

struct AdvancedSettingsView: View {
    @EnvironmentObject private var store: GboardSettingsStore
    let palette: GboardPalette
    @State private var geminiKeyInput = ""
    @State private var keySavedBanner: String? = nil
    @State private var testStatus = ""
    @State private var isTesting = false

    var body: some View {
        ZStack {
            palette.windowBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    SettingsCardGroup(palette: palette, title: "AI & VOICE FEATURES (ANDROID PARITY)") {
                        SettingsToggleRow(
                            title: "Enable AI Writing Tools",
                            summary: "Proofread, tone rewrite (Friendly, Casual, Pro, Short) & smart toolbar strip",
                            icon: "wand.and.stars",
                            palette: palette,
                            isOn: $store.aiWritingToolsEnabled
                        )
                        CardDivider(palette: palette)
                        SettingsToggleRow(
                            title: "Support all keyboards",
                            summary: "Enable AI Writing Tools across all enabled languages & layouts",
                            icon: "globe",
                            palette: palette,
                            isOn: $store.aiAllKeyboardsEnabled
                        )
                        CardDivider(palette: palette)
                        SettingsToggleRow(
                            title: "Enable Advanced Voice Typing",
                            summary: "Gemini Rambler conversational dictation, filler removal & spoken commands",
                            icon: "mic.fill",
                            palette: palette,
                            isOn: $store.advancedVoiceEnabled
                        )
                    }

                    SettingsCardGroup(palette: palette, title: "BOARD UI & TYPOGRAPHY PATCHES") {
                        SettingsToggleRow(
                            title: "Rounded keys",
                            summary: "Material 3 Expressive rounded & pill keycap geometry",
                            icon: "square.on.circle",
                            palette: palette,
                            isOn: $store.roundedKeysEnabled
                        )
                        CardDivider(palette: palette)
                        SettingsToggleRow(
                            title: "Google Sans Flex typography",
                            summary: "Rounded geometric keycap font across keyboard & previews",
                            icon: "textformat",
                            palette: palette,
                            isOn: $store.googleSansEnabled
                        )
                        CardDivider(palette: palette)
                        SettingsToggleRow(
                            title: "Undo button",
                            summary: "Show 1-tap Undo chip after AI rewrites, autocorrect, or double-space edits",
                            icon: "arrow.uturn.backward",
                            palette: palette,
                            isOn: $store.undoButtonEnabled
                        )
                        CardDivider(palette: palette)
                        SettingsToggleRow(
                            title: "Frequently used emojis",
                            summary: "Pin your most used & recent emojis at the top of the Emoji drawer",
                            icon: "face.smiling",
                            palette: palette,
                            isOn: $store.frequentEmojisEnabled
                        )
                    }

                    SettingsCardGroup(palette: palette, title: "AI WRITING TOOLS BACKEND TYPE") {
                        backendRow(
                            id: "cloud",
                            title: "Google Cloud (Gemini API + Smart Fallback)",
                            summary: "Uses your personal Gemini API key via HTTPS when provided, with instant on-device fallback"
                        )
                        CardDivider(palette: palette)
                        backendRow(
                            id: "on_device",
                            title: "Private On-Device Engine",
                            summary: "100% offline processing with Apple spellchecker, filler removal & tone rules"
                        )
                    }

                    SettingsCardGroup(palette: palette, title: "GEMINI API KEY (OPTIONAL CLOUD AI)") {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Stored securely in your device Keychain and shared with the Gboard Pro Keyboard. Leave blank to use the free offline Rambler engine.")
                                .font(.system(size: 12.5))
                                .foregroundColor(palette.textSecondary)

                            SecureField("Paste Gemini API key (AIza...) or leave empty", text: $geminiKeyInput)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .padding(12)
                                .background(RoundedRectangle(cornerRadius: 12).fill(palette.surfaceAlt))
                                .foregroundColor(palette.textPrimary)

                            HStack(spacing: 10) {
                                Button {
                                    KeychainSharedBridge.saveGeminiApiKey(geminiKeyInput)
                                    KeychainSharedBridge.postSettingsChangedNotification()
                                    keySavedBanner = geminiKeyInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                        ? "API key cleared (using Offline Engine)."
                                        : "API key saved securely in Keychain ✓"
                                } label: {
                                    Text("Save Key")
                                        .font(.system(size: 13.5, weight: .bold))
                                        .foregroundColor(palette.ctaForeground)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 9)
                                        .background(Capsule().fill(palette.accent))
                                }
                                .buttonStyle(.plain)

                                Button {
                                    isTesting = true
                                    testStatus = "Testing..."
                                    Task {
                                        let sample = "um hey i think uh we should meet at 4 actually make it 5 make it friendly"
                                        let res = await GeminiRamblerEngine.processVoiceWithAI(
                                            sample,
                                            apiKey: geminiKeyInput.isEmpty ? KeychainSharedBridge.loadGeminiApiKey() : geminiKeyInput,
                                            backend: store.writingToolsBackend
                                        )
                                        isTesting = false
                                        testStatus = "\(res.usedCloudAI ? "[Gemini Cloud]" : "[On-Device]") -> \(res.text)"
                                    }
                                } label: {
                                    Text(isTesting ? "Testing..." : "Test Rambler")
                                        .font(.system(size: 13.5, weight: .semibold))
                                        .foregroundColor(palette.accent)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 9)
                                        .background(Capsule().fill(palette.surfaceAlt))
                                        .overlay(Capsule().stroke(palette.surfaceStroke, lineWidth: 1))
                                }
                                .buttonStyle(.plain)
                                .disabled(isTesting)
                            }

                            if let keySavedBanner {
                                Text(keySavedBanner)
                                    .font(.system(size: 12.5, weight: .semibold))
                                    .foregroundColor(palette.accent)
                            }
                            if !testStatus.isEmpty {
                                Text(testStatus)
                                    .font(.system(size: 12.5))
                                    .foregroundColor(palette.textSecondary)
                            }
                        }
                        .padding(16)
                    }
                }
                .frame(maxWidth: 680)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
            }
        }
        .navigationTitle("Advanced Settings")
        .onAppear {
            geminiKeyInput = KeychainSharedBridge.loadGeminiApiKey()
        }
    }

    @ViewBuilder
    private func backendRow(id: String, title: String, summary: String) -> some View {
        let selected = (store.writingToolsBackend == id)
        Button {
            store.writingToolsBackend = id
        } label: {
            HStack(spacing: 14) {
                Image(systemName: selected ? "largecircle.fill.circle" : "circle")
                    .font(.system(size: 20))
                    .foregroundColor(selected ? palette.accent : palette.textSecondary)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 15.5, weight: .medium))
                        .foregroundColor(palette.textPrimary)
                    Text(summary)
                        .font(.system(size: 12.5))
                        .foregroundColor(palette.textSecondary)
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 13)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
