import SwiftUI

/// Interactive SwiftUI keyboard preview embedded inside host app so testing works immediately without switching system keyboards.
struct InAppKeyboardPreviewContainer: View {
    let palette: GboardPalette
    @ObservedObject var store: GboardSettingsStore
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    let onInsertText: (String) -> Void
    let onBackspace: () -> Void
    var canUndo: Bool = false
    var onUndo: (() -> Void)? = nil
    var onOpenRambler: (() -> Void)? = nil
    var onApplyWritingTool: ((WritingToolStyle) -> Void)? = nil

    @State private var shifted = false
    @State private var symbolsMode = false
    @State private var emojiMode = false
    @State private var showWritingTools = false

    private var activeLang: KeyboardLanguageItem {
        LanguageCatalog.item(for: store.activeLanguageCode)
    }

    private var isWidePad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad && horizontalSizeClass != .compact
    }

    private var keyHeight: CGFloat { isWidePad ? 48 : 42 }
    private var keySpacing: CGFloat { isWidePad ? 7 : 5 }

    var body: some View {
        VStack(spacing: 6) {
            if store.showSuggestionStrip {
                HStack(spacing: 6) {
                    WaterDropOrbIcon(systemName: "g.circle.fill", palette: palette, size: 32)
                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                            showWritingTools.toggle()
                        }
                    } label: {
                        WaterDropOrbIcon(systemName: "sparkles", palette: palette, size: 32)
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    if showWritingTools {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                if canUndo {
                                    Button {
                                        onUndo?()
                                    } label: {
                                        Text("↶ Undo")
                                            .font(.system(size: 12, weight: .bold, design: store.googleSansEnabled ? .rounded : .default))
                                            .foregroundColor(palette.ctaForeground)
                                            .padding(.horizontal, 9)
                                            .padding(.vertical, 5)
                                            .background(Capsule().fill(palette.accent))
                                    }
                                    .buttonStyle(.plain)
                                }
                                ForEach(WritingToolStyle.allCases) { style in
                                    Button {
                                        onApplyWritingTool?(style)
                                    } label: {
                                        Text(style.shortBadge)
                                            .font(.system(size: 12, weight: .semibold, design: store.googleSansEnabled ? .rounded : .default))
                                            .foregroundColor(palette.accent)
                                            .padding(.horizontal, 9)
                                            .padding(.vertical, 5)
                                            .background(Capsule().fill(palette.surfaceAlt))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    } else if canUndo {
                        Button {
                            onUndo?()
                        } label: {
                            Text("↶ Undo")
                                .font(.system(size: 12.5, weight: .bold, design: store.googleSansEnabled ? .rounded : .default))
                                .foregroundColor(palette.ctaForeground)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Capsule().fill(palette.accent))
                        }
                        .buttonStyle(.plain)
                        ForEach(GboardSuggestionEngine.suggestions(for: "").prefix(2), id: \.self) { word in
                            Button {
                                onInsertText(word + " ")
                            } label: {
                                Text(word)
                                    .font(.system(size: 14, weight: .medium, design: store.googleSansEnabled ? .rounded : .default))
                                    .foregroundColor(palette.textPrimary)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 6)
                            }
                            .buttonStyle(.plain)
                        }
                    } else {
                        ForEach(GboardSuggestionEngine.suggestions(for: ""), id: \.self) { word in
                            Button {
                                onInsertText(word + " ")
                            } label: {
                                Text(word)
                                    .font(.system(size: 14, weight: .medium, design: store.googleSansEnabled ? .rounded : .default))
                                    .foregroundColor(palette.textPrimary)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Spacer()

                    Button {
                        emojiMode.toggle()
                    } label: {
                        WaterDropOrbIcon(systemName: emojiMode ? "keyboard" : "face.smiling", palette: palette, size: 32)
                    }
                    .buttonStyle(.plain)

                    Button {
                        onOpenRambler?()
                    } label: {
                        ZStack {
                            Circle()
                                .fill(palette.accent)
                                .frame(width: 34, height: 34)
                            Image(systemName: "mic.fill")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(palette.ctaForeground)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("btn_keyboard_rambler_mic")
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Group {
                        if palette.isLiquidGlass {
                            Capsule()
                                .fill(palette.surface.opacity(0.82))
                                .overlay(Capsule().stroke(palette.surfaceStroke, lineWidth: 0.8))
                        }
                    }
                )
                .padding(.horizontal, 6)
                .padding(.top, 6)
            }

            if emojiMode {
                let orderedEmojis = store.frequentEmojisEnabled && !store.recentEmojis.isEmpty
                    ? (store.recentEmojis + LanguageCatalog.emojiGrid.filter { !store.recentEmojis.contains($0) })
                    : LanguageCatalog.emojiGrid
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 38))], spacing: 8) {
                        ForEach(orderedEmojis, id: \.self) { emoji in
                            Button {
                                store.recordEmojiUse(emoji)
                                onInsertText(emoji)
                            } label: {
                                Text(emoji).font(.system(size: 26))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(10)
                }
            } else {
                let rows = symbolsMode ? LanguageCatalog.symbolRows : activeLang.rows
                if store.numberRowEnabled && !symbolsMode {
                    keyRow(LanguageCatalog.numberRow, isFirstLetterRow: false, isFunctionRow: false)
                        .padding(.horizontal, 6)
                }
                ForEach(Array(rows.enumerated()), id: \.offset) { idx, row in
                    HStack(spacing: keySpacing) {
                        if idx == 1 && row.count == 9 && !symbolsMode {
                            Spacer().frame(width: isWidePad ? 26 : 12)
                        }
                        if idx == rows.count - 1 {
                            specialKey(icon: symbolsMode ? "textformat.abc" : (shifted ? "shift.fill" : "shift"), width: isWidePad ? 84 : 42) {
                                if !symbolsMode { shifted.toggle() }
                            }
                        }
                        keyRow(row, isFirstLetterRow: idx == 0 && !symbolsMode, isFunctionRow: false)
                        if idx == 1 && row.count == 9 && !symbolsMode {
                            Spacer().frame(width: isWidePad ? 26 : 12)
                        }
                        if idx == rows.count - 1 {
                            specialKey(icon: "delete.left", width: isWidePad ? 84 : 42) {
                                onBackspace()
                            }
                        }
                    }
                    .padding(.horizontal, 6)
                }
                HStack(spacing: keySpacing) {
                    specialKey(title: symbolsMode ? "ABC" : "?123", width: isWidePad ? 86 : 48, isCapsule: true) {
                        symbolsMode.toggle()
                    }
                    specialKey(title: ",", width: isWidePad ? 54 : 32) {
                        onInsertText(",")
                    }
                    specialKey(icon: "globe", width: isWidePad ? 54 : 34) {
                        store.cycleActiveLanguage()
                    }
                    Button {
                        onInsertText(" ")
                    } label: {
                        Text(activeLang.layoutLabel)
                            .font(.system(size: isWidePad ? 15 : 13.5, weight: .medium))
                            .foregroundColor(palette.textSecondary)
                            .frame(maxWidth: .infinity, minHeight: keyHeight)
                            .background(keyShape(isFunction: false, isCapsule: true))
                    }
                    .buttonStyle(.plain)
                    specialKey(title: ".", width: isWidePad ? 54 : 32) {
                        onInsertText(".")
                    }
                    specialKey(icon: "return", width: isWidePad ? 98 : 54, isAccent: true, isCapsule: true) {
                        onInsertText("\n")
                    }
                }
                .padding(.horizontal, 6)
                .padding(.bottom, 8)
            }
        }
        .background(Color(hex: palette.keyboardBackgroundHex))
        .cornerRadius(palette.isLiquidGlass ? 22 : 14)
    }

    @ViewBuilder
    private func keyRow(_ keys: [String], isFirstLetterRow: Bool, isFunctionRow: Bool) -> some View {
        let showHints = isFirstLetterRow && !store.numberRowEnabled && activeLang.code == "en-US" && keys.count == 10
        HStack(spacing: keySpacing) {
            ForEach(Array(keys.enumerated()), id: \.offset) { idx, key in
                let display = shifted ? key.uppercased() : key
                Button {
                    onInsertText(display)
                    if shifted { shifted = false }
                } label: {
                    ZStack(alignment: .topTrailing) {
                        Text(display)
                            .font(.system(size: isWidePad ? 21 : 19, weight: .regular, design: store.googleSansEnabled ? .rounded : .default))
                            .foregroundColor(palette.textPrimary)
                            .frame(maxWidth: .infinity, minHeight: keyHeight)
                        if showHints {
                            Text(LanguageCatalog.numberRow[idx])
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundColor(palette.textSecondary.opacity(0.75))
                                .padding(.top, 2)
                                .padding(.trailing, 4)
                        }
                    }
                    .background(keyShape(isFunction: isFunctionRow, isCapsule: false))
                }
                .buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder
    private func specialKey(title: String? = nil, icon: String? = nil, width: CGFloat, isAccent: Bool = false, isCapsule: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Group {
                if let icon {
                    Image(systemName: icon).font(.system(size: 16, weight: .medium))
                } else if let title {
                    Text(title).font(.system(size: 14, weight: .semibold))
                }
            }
            .foregroundColor(isAccent ? palette.ctaForeground : palette.textPrimary)
            .frame(width: width, height: keyHeight)
            .background(
                Group {
                    if isAccent {
                        Capsule().fill(palette.accent)
                    } else {
                        keyShape(isFunction: true, isCapsule: isCapsule)
                    }
                }
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func keyShape(isFunction: Bool, isCapsule: Bool) -> some View {
        let base = Color(hex: isFunction ? palette.keyFunctionHex : palette.keyBackgroundHex)
        let radius: CGFloat = (isCapsule && store.roundedKeysEnabled) ? (keyHeight / 2.0) : (store.roundedKeysEnabled ? (palette.isLiquidGlass ? 12 : 8) : 4.5)
        if palette.isLiquidGlass {
            let domeTop = Color(hex: palette.orbBodyTopHex).opacity(palette.isDark ? 0.55 : 0.72)
            let midColor = Color(hex: palette.orbBodyMidHex).opacity(palette.isDark ? 0.84 : 0.76)
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: isFunction ? [Color(hex: palette.keyFunctionHex), midColor, Color(hex: palette.keyFunctionHex)] : [base, midColor, domeTop],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: palette.isDark || palette.isAmoled
                                    ? [Color.white.opacity(0.42), Color.white.opacity(0.12), palette.accent.opacity(0.35)]
                                    : [Color.white, palette.surfaceStroke, Color.white.opacity(0.85)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.05
                        )
                )
                .shadow(color: palette.isAmoled ? .clear : Color.black.opacity(palette.isDark ? 0.24 : 0.08), radius: 1.5, x: 0, y: 1)
        } else {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(base)
                .overlay(
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .stroke(Color.black.opacity(palette.isDark ? 0.25 : 0.08), lineWidth: 0.8)
                )
                .shadow(color: palette.isAmoled ? .clear : Color.black.opacity(palette.isDark ? 0.22 : 0.09), radius: 1, x: 0, y: 1)
        }
    }
}
