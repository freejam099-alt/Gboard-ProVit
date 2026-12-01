import SwiftUI

struct LiveKeyboardSandboxView: View {
    @EnvironmentObject private var store: GboardSettingsStore
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    let palette: GboardPalette
    @State private var sampleText = ""
    @State private var showRamblerSheet = false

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
                }
                .padding(16)
                .gboardCard(palette: palette)
                .padding(.horizontal, 16)

                Spacer()

                InAppKeyboardPreviewContainer(
                    palette: palette,
                    store: store,
                    onInsertText: { sampleText.append($0) },
                    onBackspace: {
                        if !sampleText.isEmpty { sampleText.removeLast() }
                    },
                    onOpenRambler: {
                        showRamblerSheet = true
                    },
                    onApplyWritingTool: { style in
                        guard !sampleText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
                        sampleText = GeminiRamblerEngine.transform(sampleText, style: style)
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
