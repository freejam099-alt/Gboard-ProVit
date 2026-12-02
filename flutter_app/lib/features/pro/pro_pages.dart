import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../core/services/gemini_rambler_engine.dart';
import '../../core/services/native_bridge.dart';
import '../../core/services/settings_store.dart';
import '../../core/theme/gboard_palette.dart';
import '../../core/theme/liquid_glass_widgets.dart';

class ProHubPage extends StatelessWidget {
  final GboardSettingsStore store;
  final GboardPalette palette;

  const ProHubPage({super.key, required this.store, required this.palette});

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return GboardPageShell(
      title: 'Pro',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            title: 'GBOARD PRO CUSTOMIZATIONS',
            child: Column(
              children: [
                GboardNavRow(
                  title: 'Amoled',
                  summary: 'AMOLED Pure Black app & keyboard styling',
                  icon: Icons.nightlight_round,
                  palette: p,
                  onTap: () => _push(
                    context,
                    () => AmoledSettingsPage(
                      store: store,
                      palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                    ),
                  ),
                ),
                GboardCardDivider(palette: p),
                GboardNavRow(
                  title: 'Advanced Settings',
                  summary: 'Gemini voice typing, writing tools & modular patches',
                  icon: Icons.tune_rounded,
                  palette: p,
                  onTap: () => _push(
                    context,
                    () => AdvancedSettingsPage(
                      store: store,
                      palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                    ),
                  ),
                ),
                GboardCardDivider(palette: p),
                GboardNavRow(
                  title: 'Board UI',
                  summary: 'Keycap geometry, typography & upcoming Material 3 shapes',
                  icon: Icons.grid_view_rounded,
                  palette: p,
                  onTap: () => _push(
                    context,
                    () => BoardUiPage(
                      palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _push(BuildContext context, Widget Function() builder) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => AnimatedBuilder(
          animation: store,
          builder: (_, _) => builder(),
        ),
      ),
    );
  }
}

class AmoledSettingsPage extends StatelessWidget {
  final GboardSettingsStore store;
  final GboardPalette palette;

  const AmoledSettingsPage({super.key, required this.store, required this.palette});

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return GboardPageShell(
      title: 'Amoled',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            title: 'DISPLAY & THEMES',
            child: GboardToggleRow(
              title: 'AMOLED Pure Black Mode',
              summary: 'True #000000 black background across the entire app UI and keyboard',
              icon: Icons.contrast_rounded,
              palette: p,
              value: store.amoledBlackEnabled,
              onChanged: (v) => store.amoledBlackEnabled = v,
            ),
          ),
          const SizedBox(height: 16),
          GboardCardGroup(
            palette: p,
            title: 'AMOLED PURE BLACK',
            padding: const EdgeInsets.all(16),
            child: Text(
              'When enabled, the entire Gboard Pro app UI and keyboard surfaces switch immediately to true #000000 pure black for OLED displays.',
              style: TextStyle(fontSize: 13.5, color: p.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class AdvancedSettingsPage extends StatefulWidget {
  final GboardSettingsStore store;
  final GboardPalette palette;

  const AdvancedSettingsPage({super.key, required this.store, required this.palette});

  @override
  State<AdvancedSettingsPage> createState() => _AdvancedSettingsPageState();
}

class _AdvancedSettingsPageState extends State<AdvancedSettingsPage> {
  final TextEditingController _apiKeyController = TextEditingController();
  String? _keySavedBanner;
  String _testStatus = '';
  bool _isTesting = false;

  @override
  void initState() {
    super.initState();
    _loadKey();
  }

  Future<void> _loadKey() async {
    final key = await NativeBridge.loadGeminiApiKey();
    if (!mounted) return;
    _apiKeyController.text = key;
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final store = widget.store;

    return GboardPageShell(
      title: 'Advanced Settings',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            title: 'AI & VOICE FEATURES (ANDROID PARITY)',
            child: Column(
              children: [
                GboardToggleRow(
                  title: 'Enable AI Writing Tools',
                  summary: 'Proofread, tone rewrite (Friendly, Casual, Pro, Short) & smart toolbar strip',
                  icon: Icons.auto_awesome_rounded,
                  palette: p,
                  value: store.aiWritingToolsEnabled,
                  onChanged: (v) => store.aiWritingToolsEnabled = v,
                ),
                GboardCardDivider(palette: p),
                GboardToggleRow(
                  title: 'Support all keyboards',
                  summary: 'Enable AI Writing Tools across all enabled languages & layouts',
                  icon: Icons.language_rounded,
                  palette: p,
                  value: store.aiAllKeyboardsEnabled,
                  onChanged: (v) => store.aiAllKeyboardsEnabled = v,
                ),
                GboardCardDivider(palette: p),
                GboardToggleRow(
                  title: 'Enable Advanced Voice Typing',
                  summary: 'Gemini Rambler conversational dictation, filler removal & spoken commands',
                  icon: Icons.mic_rounded,
                  palette: p,
                  value: store.advancedVoiceEnabled,
                  onChanged: (v) => store.advancedVoiceEnabled = v,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GboardCardGroup(
            palette: p,
            title: 'BOARD UI & TYPOGRAPHY PATCHES',
            child: Column(
              children: [
                GboardToggleRow(
                  title: 'Rounded keys',
                  summary: 'Material 3 Expressive rounded (Belka) & pill keycap geometry',
                  icon: Icons.rounded_corner_rounded,
                  palette: p,
                  value: store.roundedKeysEnabled,
                  onChanged: (v) => store.roundedKeysEnabled = v,
                ),
                GboardCardDivider(palette: p),
                GboardToggleRow(
                  title: 'Google Sans Flex typography',
                  summary: 'Rounded geometric keycap font across keyboard & previews',
                  icon: Icons.font_download_rounded,
                  palette: p,
                  value: store.googleSansEnabled,
                  onChanged: (v) => store.googleSansEnabled = v,
                ),
                GboardCardDivider(palette: p),
                GboardToggleRow(
                  title: 'Undo button',
                  summary: 'Show proactive 1-tap Undo chip after AI rewrites or autocorrection',
                  icon: Icons.undo_rounded,
                  palette: p,
                  value: store.undoButtonEnabled,
                  onChanged: (v) => store.undoButtonEnabled = v,
                ),
                GboardCardDivider(palette: p),
                GboardToggleRow(
                  title: 'Frequently used emojis',
                  summary: 'Show frequently used emojis instead of default order in the emoji drawer',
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
            title: 'AI PROCESSING BACKEND',
            child: Column(
              children: [
                _backendOption(
                  id: 'cloud',
                  title: 'Google Cloud (Server + Hybrid Fallback)',
                  summary: 'Uses your personal Gemini API key via HTTPS when provided, with instant on-device fallback',
                  p: p,
                ),
                GboardCardDivider(palette: p),
                _backendOption(
                  id: 'on_device',
                  title: 'Private Inference (On-Device Engine)',
                  summary: '100% offline processing with filler cleanup, mid-sentence correction & tone rules',
                  p: p,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GboardCardGroup(
            palette: p,
            title: 'GEMINI API KEY (OPTIONAL CLOUD AI)',
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Stored securely in your device Keychain and shared with the Gboard Pro Keyboard. Leave blank to use the free offline Rambler engine.',
                  style: TextStyle(fontSize: 12.5, color: p.textSecondary),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _apiKeyController,
                  obscureText: true,
                  autocorrect: false,
                  style: TextStyle(color: p.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Paste Gemini API key (AIza...) or leave empty',
                    hintStyle: TextStyle(color: p.textSecondary.withValues(alpha: 0.7)),
                    filled: true,
                    fillColor: p.surfaceAlt,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: p.accent,
                        foregroundColor: p.ctaForeground,
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () async {
                        await NativeBridge.saveGeminiApiKey(_apiKeyController.text);
                        if (!mounted) return;
                        setState(() {
                          _keySavedBanner = _apiKeyController.text.trim().isEmpty
                              ? 'API key cleared (using Offline Engine).'
                              : 'API key saved securely in Keychain ✓';
                        });
                      },
                      child: const Text('Save Key', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.accent,
                        side: BorderSide(color: p.surfaceStroke),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: _isTesting
                          ? null
                          : () async {
                              setState(() {
                                _isTesting = true;
                                _testStatus = 'Testing...';
                              });
                              const sample = 'um hey i think uh we should meet at 4 actually make it 5 make it friendly';
                              final key = _apiKeyController.text.trim().isNotEmpty
                                  ? _apiKeyController.text.trim()
                                  : await NativeBridge.loadGeminiApiKey();
                              final res = await GeminiRamblerEngine.processVoiceWithAI(
                                sample,
                                apiKey: key,
                                backend: store.writingToolsBackend,
                              );
                              if (!mounted) return;
                              setState(() {
                                _isTesting = false;
                                _testStatus = '${res.usedCloudAi ? "[Gemini Cloud]" : "[On-Device]"} -> ${res.text}';
                              });
                            },
                      child: Text(_isTesting ? 'Testing...' : 'Test Rambler'),
                    ),
                  ],
                ),
                if (_keySavedBanner != null) ...[
                  const SizedBox(height: 8),
                  Text(_keySavedBanner!, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: p.accent)),
                ],
                if (_testStatus.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(_testStatus, style: TextStyle(fontSize: 12.5, color: p.textSecondary)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _backendOption({
    required String id,
    required String title,
    required String summary,
    required GboardPalette p,
  }) {
    final selected = widget.store.writingToolsBackend == id;
    return InkWell(
      onTap: () => widget.store.writingToolsBackend = id,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
              color: selected ? p.accent : p.textSecondary,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w500, color: p.textPrimary)),
                  const SizedBox(height: 3),
                  Text(summary, style: TextStyle(fontSize: 12.5, color: p.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BoardUiPage extends StatelessWidget {
  final GboardPalette palette;
  const BoardUiPage({super.key, required this.palette});

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return GboardPageShell(
      title: 'Board UI',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: p.accentContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'IN ACTIVE DEVELOPMENT',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: p.onAccentContainer),
                  ),
                ),
                const SizedBox(height: 12),
                Text('Board UI Personalization',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.textPrimary)),
                const SizedBox(height: 8),
                Text(
                  'We are actively engineering advanced visual personalization controls for Gboard Pro. These upcoming settings will give you complete control over keyboard geometry, border accents, typographic styling, and expressive material surfaces.',
                  style: TextStyle(fontSize: 13.5, height: 1.35, color: p.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GboardCardGroup(
            palette: p,
            title: 'PLANNED BOARD UI CAPABILITIES',
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                _capTile('Dynamic Keycap Borders',
                    'Customizable stroke thickness and high-contrast outlines for individual alphabet and symbol keys.', p),
                GboardCardDivider(palette: p),
                _capTile('Typography & Font Selector',
                    'Seamlessly choose between Google Sans, Roboto, Product Sans, and custom monospaced fonts.', p),
                GboardCardDivider(palette: p),
                _capTile('Accent Contrast & Tone Tuning',
                    'Fine-tune surface luminance, spacebar tinting, and keycap highlight saturation independently.', p),
                GboardCardDivider(palette: p),
                _capTile('Material 3 Expressive Shapes',
                    'Interactive scalloped flower, squircle, and capsule keycap geometry presets.', p),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GboardPillButton(
              title: 'Track Roadmap on GitHub',
              icon: Icons.open_in_new_rounded,
              palette: p,
              onPressed: () => NativeBridge.openUrl(AppConfig.githubRepoWebUrl),
            ),
          ),
        ],
      ),
    );
  }

  Widget _capTile(String title, String desc, GboardPalette p) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.textPrimary)),
          const SizedBox(height: 4),
          Text(desc, style: TextStyle(fontSize: 13, color: p.textSecondary)),
        ],
      ),
    );
  }
}
