import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../core/data/language_catalog.dart';
import '../../core/services/release_service.dart';
import '../../core/services/settings_store.dart';
import '../../core/theme/gboard_palette.dart';
import '../../core/theme/liquid_glass_widgets.dart';
import '../additional/additional_pages.dart';
import '../info/about_updates_pages.dart';
import '../preferences/preferences_pages.dart';
import '../preview/live_keyboard_sandbox_page.dart';
import '../pro/pro_pages.dart';
import '../theme/theme_and_appearance_pages.dart';
import '../voice/rambler_dictation_sheet.dart';

class RootSettingsPage extends StatefulWidget {
  final GboardSettingsStore store;
  final ReleaseAndBetaService releaseService;

  const RootSettingsPage({
    super.key,
    required this.store,
    required this.releaseService,
  });

  @override
  State<RootSettingsPage> createState() => _RootSettingsPageState();
}

class _RootSettingsPageState extends State<RootSettingsPage> {
  @override
  void initState() {
    super.initState();
    widget.store.onDeepLink = _handleDeepLink;
  }

  void _handleDeepLink(String route) {
    if (!mounted) return;
    final p = widget.store.paletteFor(MediaQuery.platformBrightnessOf(context));
    if (route == 'rambler') {
      showRamblerDictationSheet(
        context: context,
        store: widget.store,
        palette: p,
        autoStart: true,
      );
    } else if (route == 'settings') {
      Navigator.of(context).popUntil((r) => r.isFirst);
    } else if (route == 'theme') {
      Navigator.of(context).popUntil((r) => r.isFirst);
      _open(context, () => ThemeSettingsPage(
            store: widget.store,
            palette: widget.store.paletteFor(MediaQuery.platformBrightnessOf(context)),
          ));
    }
  }

  void _open(BuildContext context, Widget Function() builder) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => AnimatedBuilder(
          animation: Listenable.merge([widget.store, widget.releaseService]),
          builder: (_, _) => builder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final p = store.paletteFor(MediaQuery.platformBrightnessOf(context));
    final enabledLangSummary = store.enabledLanguageCodes
        .map((c) => LanguageCatalog.itemFor(c).displayName)
        .join(', ');

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      color: p.windowBackground,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 16, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Gboard Pro Settings',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: p.textPrimary,
                            ),
                          ),
                        ),
                        _topPillButton(
                          key: const Key('btn_rambler_quick'),
                          icon: Icons.mic_rounded,
                          label: 'Rambler',
                          p: p,
                          onTap: () => showRamblerDictationSheet(
                            context: context,
                            store: store,
                            palette: p,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _topPillButton(
                          key: const Key('btn_preview_keyboard'),
                          icon: Icons.keyboard_rounded,
                          label: 'Preview',
                          p: p,
                          onTap: () => _open(
                            context,
                            () => LiveKeyboardSandboxPage(
                              store: store,
                              palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  GboardCardGroup(
                    palette: p,
                    child: Column(
                      children: [
                        GboardNavRow(
                          key: const Key('row_languages'),
                          title: 'Languages',
                          summary: enabledLangSummary,
                          icon: Icons.language_rounded,
                          palette: p,
                          onTap: () => _open(
                            context,
                            () => LanguagesPage(
                              store: store,
                              palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                            ),
                          ),
                        ),
                        GboardCardDivider(palette: p),
                        GboardNavRow(
                          key: const Key('row_preferences'),
                          title: 'Preferences',
                          summary: 'Number row, haptics, key popup & height',
                          icon: Icons.tune_rounded,
                          palette: p,
                          onTap: () => _open(
                            context,
                            () => PreferencesPage(
                              store: store,
                              palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                            ),
                          ),
                        ),
                        GboardCardDivider(palette: p),
                        GboardNavRow(
                          key: const Key('row_theme'),
                          title: 'Theme',
                          summary: '${store.selectedTheme.title} • ${store.uiStyleMode.displayTitle}',
                          icon: Icons.palette_rounded,
                          palette: p,
                          onTap: () => _open(
                            context,
                            () => ThemeSettingsPage(
                              store: store,
                              palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                            ),
                          ),
                        ),
                        GboardCardDivider(palette: p),
                        GboardNavRow(
                          key: const Key('row_appearance'),
                          title: 'Appearance',
                          summary: 'App launcher icons & Material You palettes',
                          icon: Icons.color_lens_rounded,
                          palette: p,
                          onTap: () => _open(
                            context,
                            () => AppearancePage(
                              store: store,
                              palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  GboardCardGroup(
                    palette: p,
                    child: Column(
                      children: [
                        GboardNavRow(
                          key: const Key('row_corrections'),
                          title: 'Corrections & suggestions',
                          summary: 'Auto-correction, strip & smart punctuation',
                          icon: Icons.spellcheck_rounded,
                          palette: p,
                          onTap: () => _open(
                            context,
                            () => CorrectionsPage(
                              store: store,
                              palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                            ),
                          ),
                        ),
                        GboardCardDivider(palette: p),
                        GboardNavRow(
                          key: const Key('row_glide_typing'),
                          title: 'Glide typing',
                          summary: store.glideTypingEnabled ? 'Enabled with gesture trail' : 'Disabled',
                          icon: Icons.gesture_rounded,
                          palette: p,
                          onTap: () => _open(
                            context,
                            () => GlideTypingPage(
                              store: store,
                              palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                            ),
                          ),
                        ),
                        GboardCardDivider(palette: p),
                        GboardNavRow(
                          key: const Key('row_voice_typing'),
                          title: 'Voice typing',
                          summary: 'Gemini Rambler voice dictation & AI Writing Tools',
                          icon: Icons.mic_rounded,
                          palette: p,
                          onTap: () => _open(
                            context,
                            () => VoiceTypingPage(
                              store: store,
                              palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                            ),
                          ),
                        ),
                        GboardCardDivider(palette: p),
                        GboardNavRow(
                          key: const Key('row_emoji_clipboard'),
                          title: 'Emojis, stickers & clipboard',
                          summary: 'Emoji grid, retention slider & 100-item clipboard manager',
                          icon: Icons.sentiment_satisfied_alt_rounded,
                          palette: p,
                          onTap: () => _open(
                            context,
                            () => EmojiAndClipboardPage(
                              store: store,
                              palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  GboardCardGroup(
                    palette: p,
                    child: Column(
                      children: [
                        GboardNavRow(
                          key: const Key('row_pro'),
                          title: 'Pro',
                          summary: 'Amoled, Advanced Settings & Board UI',
                          icon: Icons.auto_awesome_rounded,
                          palette: p,
                          onTap: () => _open(
                            context,
                            () => ProHubPage(
                              store: store,
                              palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                            ),
                          ),
                        ),
                        GboardCardDivider(palette: p),
                        GboardNavRow(
                          key: const Key('row_additional'),
                          title: 'Additional',
                          summary: 'Choose UI, Notification, Permissions, Reset & Beta Program',
                          icon: Icons.grid_view_rounded,
                          palette: p,
                          onTap: () => _open(
                            context,
                            () => AdditionalHubPage(
                              store: store,
                              releaseService: widget.releaseService,
                              palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  GboardCardGroup(
                    palette: p,
                    child: Column(
                      children: [
                        GboardNavRow(
                          key: const Key('row_updates'),
                          title: 'Gboard Pro Updates',
                          summary: 'Check GitHub releases & changelogs',
                          icon: Icons.arrow_circle_down_rounded,
                          palette: p,
                          onTap: () => _open(
                            context,
                            () => UpdatesPage(
                              service: widget.releaseService,
                              palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                            ),
                          ),
                        ),
                        GboardCardDivider(palette: p),
                        GboardNavRow(
                          key: const Key('row_about'),
                          title: 'About',
                          summary: 'Gboard Pro v${AppConfig.patchVersion}',
                          icon: Icons.info_outline_rounded,
                          palette: p,
                          onTap: () => _open(
                            context,
                            () => AboutPage(
                              palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                            ),
                          ),
                        ),
                        GboardCardDivider(palette: p),
                        GboardNavRow(
                          key: const Key('row_help'),
                          title: 'Help & feedback',
                          summary: 'Send bug reports or feature requests',
                          icon: Icons.help_outline_rounded,
                          palette: p,
                          onTap: () => _open(
                            context,
                            () => HelpFeedbackPage(
                              palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  GboardFooterWatermark(palette: p),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _topPillButton({
    Key? key,
    required IconData icon,
    required String label,
    required GboardPalette p,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: p.surfaceAlt,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: p.surfaceStroke),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: p.accent),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: p.accent),
            ),
          ],
        ),
      ),
    );
  }
}
