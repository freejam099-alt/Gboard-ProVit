import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../core/services/native_bridge.dart';
import '../../core/services/release_service.dart';
import '../../core/services/settings_store.dart';
import '../../core/theme/gboard_palette.dart';
import '../../core/theme/liquid_glass_widgets.dart';

class AdditionalHubPage extends StatelessWidget {
  final GboardSettingsStore store;
  final ReleaseAndBetaService releaseService;
  final GboardPalette palette;

  const AdditionalHubPage({
    super.key,
    required this.store,
    required this.releaseService,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return GboardPageShell(
      title: 'Additional',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            title: 'ADDITIONAL',
            child: Column(
              children: [
                GboardNavRow(
                  title: 'Choose UI',
                  summary: store.uiStyleMode == UIStyleMode.liquidGlass
                      ? '3D Liquid Glass UI (Active)'
                      : 'Classic Material UI (Default) (Active)',
                  icon: Icons.palette_rounded,
                  palette: p,
                  onTap: () => _push(
                    context,
                    () => ChooseUiPage(
                      store: store,
                      palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                    ),
                  ),
                ),
                GboardCardDivider(palette: p),
                GboardNavRow(
                  title: 'Notification',
                  summary: 'App updates, beta APK & beta feature alert settings',
                  icon: Icons.notifications_rounded,
                  palette: p,
                  onTap: () => _push(
                    context,
                    () => NotificationSettingsPage(
                      store: store,
                      palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                    ),
                  ),
                ),
                GboardCardDivider(palette: p),
                GboardNavRow(
                  title: 'Permissions',
                  summary: 'Review keyboard Full Access & notification permissions',
                  icon: Icons.verified_user_rounded,
                  palette: p,
                  onTap: () => _push(
                    context,
                    () => PermissionsPage(
                      palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                    ),
                  ),
                ),
                GboardCardDivider(palette: p),
                GboardNavRow(
                  title: 'Reset',
                  summary: 'Reset Gboard Pro settings & caches',
                  icon: Icons.restart_alt_rounded,
                  palette: p,
                  onTap: () => _push(
                    context,
                    () => ResetPage(
                      store: store,
                      palette: store.paletteFor(MediaQuery.platformBrightnessOf(context)),
                    ),
                  ),
                ),
                GboardCardDivider(palette: p),
                GboardNavRow(
                  title: 'Beta Program',
                  summary: 'Beta version testing & experimental features',
                  icon: Icons.science_rounded,
                  palette: p,
                  onTap: () => _push(
                    context,
                    () => BetaProgramHubPage(
                      store: store,
                      releaseService: releaseService,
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
    );
  }

  void _push(BuildContext context, Widget Function() builder) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => AnimatedBuilder(
          animation: Listenable.merge([store, releaseService]),
          builder: (_, _) => builder(),
        ),
      ),
    );
  }
}

class ChooseUiPage extends StatelessWidget {
  final GboardSettingsStore store;
  final GboardPalette palette;
  const ChooseUiPage({super.key, required this.store, required this.palette});

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return GboardPageShell(
      title: 'Choose UI',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            title: 'CHOOSE UI STYLE',
            child: Column(
              children: [
                for (var i = 0; i < UIStyleMode.values.length; i++) ...[
                  if (i > 0) GboardCardDivider(palette: p),
                  InkWell(
                    key: Key('choose_ui_${UIStyleMode.values[i].rawValue}'),
                    onTap: () => store.uiStyleMode = UIStyleMode.values[i],
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                      child: Row(
                        children: [
                          WaterDropOrbIcon(
                            icon: UIStyleMode.values[i] == UIStyleMode.classic
                                ? Icons.layers_rounded
                                : Icons.water_drop_rounded,
                            palette: p,
                            size: 42,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  UIStyleMode.values[i].displayTitle,
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: p.textPrimary),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  UIStyleMode.values[i].displaySubtitle,
                                  style: TextStyle(fontSize: 13, color: p.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            store.uiStyleMode == UIStyleMode.values[i]
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: store.uiStyleMode == UIStyleMode.values[i] ? p.accent : p.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NotificationSettingsPage extends StatelessWidget {
  final GboardSettingsStore store;
  final GboardPalette palette;
  const NotificationSettingsPage({super.key, required this.store, required this.palette});

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return GboardPageShell(
      title: 'Notification',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            title: 'NOTIFICATION PREFERENCES',
            child: Column(
              children: [
                GboardToggleRow(
                  title: 'App Update Notifications',
                  summary: store.notifyAppUpdatesAlert
                      ? 'ON: Standard alert notification when a new app update releases'
                      : 'OFF: Silent notification arrives quietly without sound or popup',
                  icon: Icons.system_update_rounded,
                  palette: p,
                  value: store.notifyAppUpdatesAlert,
                  onChanged: (v) async {
                    store.notifyAppUpdatesAlert = v;
                    if (v) await NativeBridge.requestNotificationPermission();
                  },
                ),
                GboardCardDivider(palette: p),
                GboardToggleRow(
                  title: 'Beta Testing APK Notifications',
                  summary: store.notifyBetaApkAlert
                      ? 'ON: Standard alert notification when a new beta testing build releases'
                      : 'OFF: Silent notification arrives quietly for new beta testing builds',
                  icon: Icons.science_rounded,
                  palette: p,
                  value: store.notifyBetaApkAlert,
                  onChanged: (v) async {
                    store.notifyBetaApkAlert = v;
                    if (v) await NativeBridge.requestNotificationPermission();
                  },
                ),
                GboardCardDivider(palette: p),
                GboardToggleRow(
                  title: 'Beta Features Notifications',
                  summary: store.notifyBetaFeatures
                      ? 'ON: Notify when new features are added to New features (Beta)'
                      : 'OFF: Do not notify about new experimental beta features',
                  icon: Icons.auto_awesome_rounded,
                  palette: p,
                  value: store.notifyBetaFeatures,
                  onChanged: (v) async {
                    store.notifyBetaFeatures = v;
                    if (v) await NativeBridge.requestNotificationPermission();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PermissionsPage extends StatefulWidget {
  final GboardPalette palette;
  const PermissionsPage({super.key, required this.palette});

  @override
  State<PermissionsPage> createState() => _PermissionsPageState();
}

class _PermissionsPageState extends State<PermissionsPage> {
  String _notifStatus = 'Checking...';
  bool _keyboardEnabled = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final n = await NativeBridge.getNotificationStatus();
    final k = await NativeBridge.checkKeyboardEnabled();
    if (!mounted) return;
    setState(() {
      _notifStatus = n;
      _keyboardEnabled = k;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return GboardPageShell(
      title: 'Permissions',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            title: 'IOS / IPADOS KEYBOARD & PERMISSIONS',
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Enable Gboard Pro Keyboard on iPhone / iPad',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.textPrimary),
                ),
                const SizedBox(height: 8),
                Text(
                  'Open Settings -> General -> Keyboard -> Keyboards -> Add New Keyboard -> Gboard Pro -> Allow Full Access (required for Gemini Rambler mic handoff, Cloud AI, & clipboard sync).',
                  style: TextStyle(fontSize: 13.5, color: p.textSecondary),
                ),
                const SizedBox(height: 12),
                Text(
                  'Keyboard Added: ${_keyboardEnabled ? "Enabled ✓" : "Not Added Yet"}',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: p.accent),
                ),
                const SizedBox(height: 4),
                Text(
                  'Notification Permission: $_notifStatus',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: p.accent),
                ),
                const SizedBox(height: 14),
                GboardPillButton(
                  title: 'Open iOS App Settings',
                  icon: Icons.settings_rounded,
                  palette: p,
                  onPressed: () => NativeBridge.openAppSettings(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ResetPage extends StatelessWidget {
  final GboardSettingsStore store;
  final GboardPalette palette;
  const ResetPage({super.key, required this.store, required this.palette});

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return GboardPageShell(
      title: 'Reset',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            title: 'RESET SETTINGS',
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Restore Gboard Pro Defaults',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.textPrimary)),
                const SizedBox(height: 8),
                Text(
                  'Resets UI style back to Classic Material UI, clears custom theme overrides, and restores default keyboard & notification settings.',
                  style: TextStyle(fontSize: 13.5, color: p.textSecondary),
                ),
                const SizedBox(height: 14),
                GboardPillButton(
                  title: 'Reset All Preferences',
                  icon: Icons.restart_alt_rounded,
                  palette: p,
                  onPressed: () {
                    store.resetAllPreferences();
                    showDialog<void>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Preferences Reset'),
                        content: const Text(
                          'All Gboard Pro preferences have been restored to Classic Material UI defaults.',
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK')),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BetaProgramHubPage extends StatelessWidget {
  final GboardSettingsStore store;
  final ReleaseAndBetaService releaseService;
  final GboardPalette palette;

  const BetaProgramHubPage({
    super.key,
    required this.store,
    required this.releaseService,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return GboardPageShell(
      title: 'Beta Program',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            title: 'BETA PROGRAM',
            child: Column(
              children: [
                GboardNavRow(
                  title: 'Beta version testing',
                  summary: 'Pre-release beta builds, testing features & beta bug reports',
                  icon: Icons.bug_report_rounded,
                  palette: p,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (ctx) => AnimatedBuilder(
                        animation: releaseService,
                        builder: (_, _) => BetaVersionTestingPage(
                          service: releaseService,
                          palette: store.paletteFor(MediaQuery.platformBrightnessOf(ctx)),
                        ),
                      ),
                    ),
                  ),
                ),
                GboardCardDivider(palette: p),
                GboardNavRow(
                  title: 'New features (Beta)',
                  summary: store.betaNewFeaturesSliderEnabled
                      ? 'Experimental features slider is ON'
                      : 'Turn on to preview upcoming beta features',
                  icon: Icons.auto_awesome_rounded,
                  palette: p,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (ctx) => AnimatedBuilder(
                        animation: store,
                        builder: (_, _) => NewBetaFeaturesPage(
                          store: store,
                          palette: store.paletteFor(MediaQuery.platformBrightnessOf(ctx)),
                        ),
                      ),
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
}

class BetaVersionTestingPage extends StatefulWidget {
  final ReleaseAndBetaService service;
  final GboardPalette palette;
  const BetaVersionTestingPage({super.key, required this.service, required this.palette});

  @override
  State<BetaVersionTestingPage> createState() => _BetaVersionTestingPageState();
}

class _BetaVersionTestingPageState extends State<BetaVersionTestingPage> {
  final TextEditingController _bugController = TextEditingController();
  final List<String> _screenshots = [];

  @override
  void dispose() {
    _bugController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final svc = widget.service;
    return GboardPageShell(
      title: 'Beta version testing',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            title: 'BETA TESTING NOTICE',
            padding: const EdgeInsets.all(16),
            child: Text(
              'Beta versions are released here for testing before an upcoming stable version launches. '
              'Because these builds are pre-release test versions, app crashes, unexpected glitches, or features '
              'not working properly may happen and bugs can be present. If you would like to test new upcoming '
              'versions prior to the next stable release, you can check and test them from here.',
              style: TextStyle(fontSize: 13.5, height: 1.35, color: p.textSecondary),
            ),
          ),
          const SizedBox(height: 16),
          GboardCardGroup(
            palette: p,
            title: 'TESTING FEATURES IN THIS BETA',
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(svc.betaStatusMessage, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.accent)),
                const SizedBox(height: 10),
                for (final b in svc.betaFeatureBullets)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('• $b', style: TextStyle(fontSize: 13.5, color: p.textPrimary)),
                  ),
                if (svc.isDownloadingBeta || svc.betaDownloadProgress > 0) ...[
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: svc.betaDownloadProgress,
                    color: p.accent,
                    backgroundColor: p.surfaceAlt,
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: GboardPillButton(
                        title: svc.isCheckingBeta ? 'Checking...' : 'Check Beta Releases',
                        palette: p,
                        enabled: !svc.isCheckingBeta,
                        onPressed: () => svc.checkLatestBetaRelease(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GboardPillButton(
                        title: svc.isDownloadingBeta ? 'Fetching...' : 'Verify Beta Asset',
                        palette: p,
                        enabled: !svc.isDownloadingBeta,
                        onPressed: () => svc.simulateBetaPackageDownload(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GboardCardGroup(
            palette: p,
            title: 'BETA BUG REPORT (UP TO 5 SCREENSHOTS)',
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _bugController,
                  minLines: 3,
                  maxLines: 5,
                  style: TextStyle(color: p.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Describe the beta bug or reproduction steps...',
                    hintStyle: TextStyle(color: p.textSecondary.withValues(alpha: 0.7)),
                    filled: true,
                    fillColor: p.surfaceAlt,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    for (var i = 0; i < _screenshots.length; i++)
                      Chip(
                        label: Text(_screenshots[i]),
                        onDeleted: () => setState(() => _screenshots.removeAt(i)),
                      ),
                    if (_screenshots.length < 5)
                      ActionChip(
                        label: Text('+ Attach Slot (${_screenshots.length}/5)'),
                        onPressed: () => setState(() => _screenshots.add('Screenshot_${_screenshots.length + 1}.png')),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                GboardPillButton(
                  title: 'Submit Beta Bug on GitHub',
                  icon: Icons.open_in_new_rounded,
                  palette: p,
                  onPressed: () => NativeBridge.openUrl(AppConfig.githubIssuesNewUrl),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NewBetaFeaturesPage extends StatelessWidget {
  final GboardSettingsStore store;
  final GboardPalette palette;
  const NewBetaFeaturesPage({super.key, required this.store, required this.palette});

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return GboardPageShell(
      title: 'New features (Beta)',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            title: 'EXPERIMENTAL FEATURES',
            child: GboardToggleRow(
              title: 'Enable New features (Beta)',
              summary: 'Opt into experimental UI transitions, Liquid Glass polish & preview tools',
              icon: Icons.science_rounded,
              palette: p,
              value: store.betaNewFeaturesSliderEnabled,
              onChanged: (v) => store.betaNewFeaturesSliderEnabled = v,
            ),
          ),
          if (store.betaNewFeaturesSliderEnabled) ...[
            const SizedBox(height: 16),
            GboardCardGroup(
              palette: p,
              title: 'CURRENTLY TESTING BETA FEATURES',
              padding: const EdgeInsets.all(16),
              child: Text(
                '✓ Adaptive Dark Mode Water-Drop Orb Optics\n'
                '✓ Gemini Rambler Mid-Sentence Self-Correction\n'
                '✓ 60fps Hardware Palette Caching & Undo Chip',
                style: TextStyle(fontSize: 13.5, height: 1.5, color: p.textPrimary),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
