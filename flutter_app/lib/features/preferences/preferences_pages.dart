import 'package:flutter/material.dart';
import '../../core/data/language_catalog.dart';
import '../../core/services/native_bridge.dart';
import '../../core/services/settings_store.dart';
import '../../core/theme/gboard_palette.dart';
import '../../core/theme/liquid_glass_widgets.dart';
import '../voice/rambler_dictation_sheet.dart';

class LanguagesPage extends StatelessWidget {
  final GboardSettingsStore store;
  final GboardPalette palette;
  const LanguagesPage({super.key, required this.store, required this.palette});

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return GboardPageShell(
      title: 'Languages',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            title: 'ENABLED KEYBOARD LANGUAGES',
            child: Column(
              children: [
                for (var i = 0; i < store.enabledLanguageCodes.length; i++) ...[
                  if (i > 0) GboardCardDivider(palette: p),
                  _langRow(context, store.enabledLanguageCodes[i]),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GboardPillButton(
              title: '+ Add keyboard',
              icon: Icons.add_rounded,
              palette: p,
              onPressed: () => _showAddLanguageSheet(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _langRow(BuildContext context, String code) {
    final item = LanguageCatalog.itemFor(code);
    final active = store.activeLanguageCode == code;
    return InkWell(
      onTap: () => store.activeLanguageCode = code,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            WaterDropOrbIcon(icon: Icons.language_rounded, palette: palette, size: 40),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.displayName, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: palette.textPrimary)),
                  Text(active ? 'Active layout' : item.layoutLabel,
                      style: TextStyle(fontSize: 13, color: active ? palette.accent : palette.textSecondary)),
                ],
              ),
            ),
            if (store.enabledLanguageCodes.length > 1)
              IconButton(
                onPressed: () => store.removeLanguage(code),
                icon: Icon(Icons.delete_outline_rounded, color: palette.textSecondary),
              ),
          ],
        ),
      ),
    );
  }

  void _showAddLanguageSheet(BuildContext context) {
    final p = palette;
    final available = LanguageCatalog.allLanguages
        .where((l) => !store.enabledLanguageCodes.contains(l.code))
        .toList();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Add Keyboard Language',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.textPrimary),
              ),
            ),
            if (available.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text('All supported layouts are already added.', style: TextStyle(color: p.textSecondary)),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: available.length,
                  separatorBuilder: (_, _) => GboardCardDivider(palette: p),
                  itemBuilder: (_, idx) {
                    final lang = available[idx];
                    return ListTile(
                      title: Text(lang.displayName, style: TextStyle(color: p.textPrimary)),
                      subtitle: Text(lang.layoutLabel, style: TextStyle(color: p.textSecondary)),
                      trailing: Icon(Icons.add_circle_outline_rounded, color: p.accent),
                      onTap: () {
                        store.addLanguage(lang.code);
                        Navigator.of(ctx).pop();
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class PreferencesPage extends StatelessWidget {
  final GboardSettingsStore store;
  final GboardPalette palette;
  const PreferencesPage({super.key, required this.store, required this.palette});

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return GboardPageShell(
      title: 'Preferences',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            title: 'KEYS',
            child: Column(
              children: [
                GboardToggleRow(
                  title: 'Number row',
                  summary: 'Show dedicated 1-0 number keys above letters',
                  icon: Icons.tag_rounded,
                  palette: p,
                  value: store.numberRowEnabled,
                  onChanged: (v) => store.numberRowEnabled = v,
                ),
                GboardCardDivider(palette: p),
                GboardToggleRow(
                  title: 'Pop-up on keypress',
                  summary: 'Show floating magnification badge when tapping keys on iPhone',
                  icon: Icons.open_in_new_rounded,
                  palette: p,
                  value: store.keyPressPopupEnabled,
                  onChanged: (v) => store.keyPressPopupEnabled = v,
                ),
                GboardCardDivider(palette: p),
                GboardToggleRow(
                  title: 'One-handed mode',
                  summary: 'Compact keyboard towards one thumb on large screens',
                  icon: Icons.view_sidebar_rounded,
                  palette: p,
                  value: store.oneHandedMode,
                  onChanged: (v) => store.oneHandedMode = v,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GboardCardGroup(
            palette: p,
            title: 'KEY PRESS',
            child: Column(
              children: [
                GboardToggleRow(
                  title: 'Haptic feedback on keypress',
                  summary: 'Subtle Taptic Engine pulse on every tap',
                  icon: Icons.vibration_rounded,
                  palette: p,
                  value: store.hapticFeedbackEnabled,
                  onChanged: (v) => store.hapticFeedbackEnabled = v,
                ),
                GboardCardDivider(palette: p),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('Keyboard height scale',
                              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w500, color: p.textPrimary)),
                          const Spacer(),
                          Text('${(store.keyboardHeightScale * 100).round()}%',
                              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: p.accent)),
                        ],
                      ),
                      Slider(
                        value: store.keyboardHeightScale,
                        min: 0.85,
                        max: 1.20,
                        divisions: 7,
                        activeColor: p.accent,
                        onChanged: (v) => store.keyboardHeightScale = v,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CorrectionsPage extends StatelessWidget {
  final GboardSettingsStore store;
  final GboardPalette palette;
  const CorrectionsPage({super.key, required this.store, required this.palette});

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return GboardPageShell(
      title: 'Corrections',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            title: 'SUGGESTIONS & CORRECTIONS',
            child: Column(
              children: [
                GboardToggleRow(
                  title: 'Show suggestion strip',
                  summary: 'Display word predictions above keyboard',
                  icon: Icons.chat_bubble_outline_rounded,
                  palette: p,
                  value: store.showSuggestionStrip,
                  onChanged: (v) => store.showSuggestionStrip = v,
                ),
                GboardCardDivider(palette: p),
                GboardToggleRow(
                  title: 'Auto-correction',
                  summary: 'Correct spelling as you type',
                  icon: Icons.verified_rounded,
                  palette: p,
                  value: store.autoCorrectionEnabled,
                  onChanged: (v) => store.autoCorrectionEnabled = v,
                ),
                GboardCardDivider(palette: p),
                GboardToggleRow(
                  title: 'Auto-capitalization',
                  summary: 'Capitalize first letter of each sentence',
                  icon: Icons.text_fields_rounded,
                  palette: p,
                  value: store.autoCapitalizationEnabled,
                  onChanged: (v) => store.autoCapitalizationEnabled = v,
                ),
                GboardCardDivider(palette: p),
                GboardToggleRow(
                  title: 'Double-space period',
                  summary: 'Double tap spacebar inserts a period followed by space',
                  icon: Icons.space_bar_rounded,
                  palette: p,
                  value: store.doubleSpacePeriodEnabled,
                  onChanged: (v) => store.doubleSpacePeriodEnabled = v,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class GlideTypingPage extends StatelessWidget {
  final GboardSettingsStore store;
  final GboardPalette palette;
  const GlideTypingPage({super.key, required this.store, required this.palette});

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return GboardPageShell(
      title: 'Glide typing',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            title: 'GESTURE TYPING',
            child: Column(
              children: [
                GboardToggleRow(
                  title: 'Enable glide typing',
                  summary: 'Type words by sliding across letters',
                  icon: Icons.gesture_rounded,
                  palette: p,
                  value: store.glideTypingEnabled,
                  onChanged: (v) => store.glideTypingEnabled = v,
                ),
                GboardCardDivider(palette: p),
                GboardToggleRow(
                  title: 'Show gesture trail',
                  summary: 'Draw glowing ribbon while gliding across keys',
                  icon: Icons.timeline_rounded,
                  palette: p,
                  value: store.showGestureTrail,
                  onChanged: (v) => store.showGestureTrail = v,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class VoiceTypingPage extends StatelessWidget {
  final GboardSettingsStore store;
  final GboardPalette palette;
  const VoiceTypingPage({super.key, required this.store, required this.palette});

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return GboardPageShell(
      title: 'Voice typing',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            title: 'GEMINI RAMBLER VOICE TYPING',
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Conversational Voice Dictation',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.textPrimary)),
                const SizedBox(height: 6),
                Text(
                  "Speak naturally — Gemini Rambler automatically strips 'ums' and pauses, handles mid-sentence corrections ('actually make it 5'), applies smart punctuation, and lets you switch tones.",
                  style: TextStyle(fontSize: 13.5, color: p.textSecondary),
                ),
                const SizedBox(height: 14),
                GboardPillButton(
                  title: 'Test Gemini Rambler Mic',
                  icon: Icons.mic_rounded,
                  palette: p,
                  onPressed: () => showRamblerDictationSheet(
                    context: context,
                    store: store,
                    palette: p,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GboardCardGroup(
            palette: p,
            title: 'IOS / IPADOS KEYBOARD SANDBOX',
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('How Mic Dictation Works in System Keyboard',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.textPrimary)),
                const SizedBox(height: 6),
                Text(
                  "Apple's iOS sandbox blocks direct microphone capture inside third-party keyboard extensions. Tap the glowing Mic Orb on the Gboard Pro keyboard to use AI Writing Tools inline or launch Gemini Rambler Mic and paste back in 1 tap.",
                  style: TextStyle(fontSize: 13, color: p.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EmojiAndClipboardPage extends StatefulWidget {
  final GboardSettingsStore store;
  final GboardPalette palette;
  const EmojiAndClipboardPage({super.key, required this.store, required this.palette});

  @override
  State<EmojiAndClipboardPage> createState() => _EmojiAndClipboardPageState();
}

class _EmojiAndClipboardPageState extends State<EmojiAndClipboardPage> {
  String _notice = '';

  static const _retentions = <(int, String)>[
    (1, '1 hour'),
    (24, '24 hours (Default)'),
    (168, '7 days'),
    (720, '30 days'),
    (0, 'Never (Unlimited)'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final store = widget.store;
    return GboardPageShell(
      title: 'Emoji & Clipboard',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            title: 'CLIPBOARD HISTORY & EMOJI',
            child: Column(
              children: [
                GboardToggleRow(
                  title: 'Clipboard history',
                  summary: 'Store up to 100 recent copied snippets synced between host app & keyboard',
                  icon: Icons.content_paste_rounded,
                  palette: p,
                  value: store.clipboardHistoryEnabled,
                  onChanged: (v) => store.clipboardHistoryEnabled = v,
                ),
                GboardCardDivider(palette: p),
                GboardToggleRow(
                  title: 'Frequently used emojis',
                  summary: 'Pin your recently & frequently tapped emojis in the Emoji drawer',
                  icon: Icons.sentiment_satisfied_alt_rounded,
                  palette: p,
                  value: store.frequentEmojisEnabled,
                  onChanged: (v) => store.frequentEmojisEnabled = v,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GboardCardGroup(
            palette: p,
            title: 'UNPINNED CLIPBOARD RETENTION',
            child: Column(
              children: [
                for (var i = 0; i < _retentions.length; i++) ...[
                  if (i > 0) GboardCardDivider(palette: p),
                  InkWell(
                    onTap: () => store.clipboardRetentionHours = _retentions[i].$1,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                      child: Row(
                        children: [
                          Text(
                            _retentions[i].$2,
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: store.clipboardRetentionHours == _retentions[i].$1
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: p.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          if (store.clipboardRetentionHours == _retentions[i].$1)
                            Icon(Icons.check_circle_rounded, color: p.accent, size: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          GboardCardGroup(
            palette: p,
            title: 'SAVED SNIPPETS (${store.clipboardItems.length}/100)',
            child: store.clipboardItems.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'No saved snippets yet. Copy text or use Gemini Rambler to save clips.',
                      style: TextStyle(fontSize: 13.5, color: p.textSecondary),
                    ),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < store.clipboardItems.length; i++) ...[
                        if (i > 0) GboardCardDivider(palette: p),
                        InkWell(
                          onTap: () async {
                            await NativeBridge.copyToClipboard(store.clipboardItems[i]);
                            if (!mounted) return;
                            setState(() => _notice = 'Copied snippet #${i + 1} to clipboard ✓');
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(store.clipboardItems[i],
                                      style: TextStyle(fontSize: 14.5, color: p.textPrimary)),
                                ),
                                Icon(Icons.copy_rounded, size: 16, color: p.textSecondary),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
          if (_notice.isNotEmpty) ...[
            const SizedBox(height: 10),
            Center(
              child: Text(_notice, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.accent)),
            ),
          ],
          if (store.clipboardItems.isNotEmpty) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GboardPillButton(
                title: 'Clear Clipboard History',
                icon: Icons.delete_outline_rounded,
                palette: p,
                onPressed: () {
                  store.clearClipboardHistory();
                  setState(() => _notice = 'Clipboard history cleared.');
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
