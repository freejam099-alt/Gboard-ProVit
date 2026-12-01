import SwiftUI

struct EmojiAndClipboardSettingsView: View {
    @EnvironmentObject private var store: GboardSettingsStore
    let palette: GboardPalette
    @State private var copiedNotice = ""

    private let retentionOptions: [(hours: Int, label: String)] = [
        (1, "1 hour"),
        (24, "24 hours (Default)"),
        (168, "7 days"),
        (720, "30 days"),
        (0, "Never (Unlimited)")
    ]

    var body: some View {
        ZStack {
            palette.windowBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    SettingsCardGroup(palette: palette, title: "CLIPBOARD HISTORY & EMOJI") {
                        SettingsToggleRow(
                            title: "Clipboard history",
                            summary: "Store up to 100 recent copied snippets synced between host app & keyboard",
                            icon: "doc.on.clipboard",
                            palette: palette,
                            isOn: $store.clipboardHistoryEnabled
                        )
                        CardDivider(palette: palette)
                        SettingsToggleRow(
                            title: "Frequently used emojis",
                            summary: "Pin your recently & frequently tapped emojis in the Emoji drawer",
                            icon: "face.smiling",
                            palette: palette,
                            isOn: $store.frequentEmojisEnabled
                        )
                    }

                    SettingsCardGroup(palette: palette, title: "UNPINNED CLIPBOARD RETENTION") {
                        ForEach(Array(retentionOptions.enumerated()), id: \.element.hours) { idx, opt in
                            if idx > 0 { CardDivider(palette: palette) }
                            let selected = store.clipboardRetentionHours == opt.hours
                            Button {
                                store.clipboardRetentionHours = opt.hours
                            } label: {
                                HStack {
                                    Text(opt.label)
                                        .font(.system(size: 15.5, weight: selected ? .semibold : .regular))
                                        .foregroundColor(palette.textPrimary)
                                    Spacer()
                                    if selected {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(palette.accent)
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    SettingsCardGroup(palette: palette, title: "SAVED SNIPPETS (\(store.clipboardItems.count)/100)") {
                        if store.clipboardItems.isEmpty {
                            Text("No saved snippets yet. Copy text or use Gemini Rambler to save clips.")
                                .font(.system(size: 13.5))
                                .foregroundColor(palette.textSecondary)
                                .padding(16)
                        } else {
                            ForEach(Array(store.clipboardItems.enumerated()), id: \.offset) { idx, item in
                                if idx > 0 { CardDivider(palette: palette) }
                                Button {
                                    UIPasteboard.general.string = item
                                    copiedNotice = "Copied snippet #\(idx + 1) to clipboard ✓"
                                } label: {
                                    HStack {
                                        Text(item)
                                            .font(.system(size: 14.5))
                                            .foregroundColor(palette.textPrimary)
                                            .multilineTextAlignment(.leading)
                                        Spacer()
                                        Image(systemName: "doc.on.doc")
                                            .font(.system(size: 13))
                                            .foregroundColor(palette.textSecondary)
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    if !copiedNotice.isEmpty {
                        Text(copiedNotice)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(palette.accent)
                    }

                    if !store.clipboardItems.isEmpty {
                        GboardPillButton(title: "Clear Clipboard History", systemImage: "trash", palette: palette) {
                            store.clipboardItems = []
                            copiedNotice = "Clipboard history cleared."
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .frame(maxWidth: 680)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
            }
        }
        .navigationTitle("Emoji & Clipboard")
    }
}
