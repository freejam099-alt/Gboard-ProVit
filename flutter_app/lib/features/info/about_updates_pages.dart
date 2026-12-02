import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../core/services/native_bridge.dart';
import '../../core/services/release_service.dart';
import '../../core/theme/gboard_palette.dart';
import '../../core/theme/liquid_glass_widgets.dart';

class UpdatesPage extends StatefulWidget {
  final ReleaseAndBetaService service;
  final GboardPalette palette;
  const UpdatesPage({super.key, required this.service, required this.palette});

  @override
  State<UpdatesPage> createState() => _UpdatesPageState();
}

class _UpdatesPageState extends State<UpdatesPage> {
  @override
  void initState() {
    super.initState();
    if (widget.service.latestStableRelease == null && !widget.service.isCheckingUpdate) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.service.checkLatestStableRelease());
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final svc = widget.service;
    final rel = svc.latestStableRelease;

    return GboardPageShell(
      title: 'Gboard Pro Updates',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('INSTALLED VERSION',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: p.accent)),
                      const SizedBox(height: 3),
                      Text('Gboard Pro v${AppConfig.patchVersion}',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: p.textPrimary)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: p.accentContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('Latest',
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: p.onAccentContainer)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GboardCardGroup(
            palette: p,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  svc.isCheckingUpdate ? 'Checking for updates...' : 'Release Channel Status',
                  style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: p.textPrimary),
                ),
                const SizedBox(height: 6),
                Text(svc.updateStatusMessage, style: TextStyle(fontSize: 13.5, color: p.textSecondary)),
              ],
            ),
          ),
          if (rel != null && rel.body.isNotEmpty) ...[
            const SizedBox(height: 14),
            GboardCardGroup(
              palette: p,
              title: "WHAT'S NEW IN ${rel.tagName}",
              padding: const EdgeInsets.all(16),
              child: Text(rel.body, style: TextStyle(fontSize: 13, height: 1.4, color: p.textPrimary)),
            ),
          ],
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GboardPillButton(
              title: svc.isCheckingUpdate ? 'Checking...' : 'Check for Updates',
              icon: Icons.refresh_rounded,
              palette: p,
              enabled: !svc.isCheckingUpdate,
              onPressed: () => svc.checkLatestStableRelease(),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GboardPillButton(
              title: 'All Releases on GitHub',
              icon: Icons.open_in_new_rounded,
              palette: p,
              onPressed: () => NativeBridge.openUrl('${AppConfig.githubRepoWebUrl}/releases'),
            ),
          ),
          GboardFooterWatermark(palette: p),
        ],
      ),
    );
  }
}

class AboutPage extends StatelessWidget {
  final GboardPalette palette;
  const AboutPage({super.key, required this.palette});

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return GboardPageShell(
      title: 'About',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Image.asset(
                    'assets/images/icon_default.png',
                    width: 82,
                    height: 82,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        WaterDropOrbIcon(icon: Icons.keyboard_rounded, palette: p, size: 82),
                  ),
                ),
                const SizedBox(height: 14),
                Text('Gboard Pro', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700, color: p.textPrimary)),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    color: p.accentContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('v${AppConfig.patchVersion}',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: p.onAccentContainer)),
                ),
                const SizedBox(height: 10),
                Text(
                  'Advanced On-Device AI Writing & Gemini Voice Dictation Keyboard (Flutter + Dart Edition)',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13.5, color: p.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GboardCardGroup(
            palette: p,
            title: 'LEGAL & LICENSES',
            child: Column(
              children: [
                GboardNavRow(
                  title: 'Terms of Service',
                  summary: 'Terms governing usage and services',
                  icon: Icons.description_outlined,
                  palette: p,
                  onTap: () => NativeBridge.openUrl('${AppConfig.githubRepoWebUrl}#readme'),
                ),
                GboardCardDivider(palette: p),
                GboardNavRow(
                  title: 'Privacy Policy',
                  summary: 'Strict zero-telemetry and on-device privacy guarantee',
                  icon: Icons.privacy_tip_outlined,
                  palette: p,
                  onTap: () => NativeBridge.openUrl('${AppConfig.githubRepoWebUrl}#privacy--terms'),
                ),
                GboardCardDivider(palette: p),
                GboardNavRow(
                  title: 'Open source licenses',
                  summary: 'GNU General Public License v3.0 (GPLv3)',
                  icon: Icons.code_rounded,
                  palette: p,
                  onTap: () => NativeBridge.openUrl('${AppConfig.githubRepoWebUrl}/blob/main/LICENSE'),
                ),
                GboardCardDivider(palette: p),
                GboardNavRow(
                  title: 'Current version',
                  summary: AppConfig.fullVersionName,
                  icon: Icons.inventory_2_outlined,
                  palette: p,
                  onTap: () => NativeBridge.openUrl('${AppConfig.githubRepoWebUrl}/releases'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GboardCardGroup(
            palette: p,
            title: 'DEVELOPER & COMMUNITY',
            child: Column(
              children: [
                GboardNavRow(
                  title: 'Developer',
                  summary: 'Arafath Rahman (@smartworldarafath)',
                  icon: Icons.person_rounded,
                  palette: p,
                  onTap: () => NativeBridge.openUrl('https://github.com/smartworldarafath'),
                ),
                GboardCardDivider(palette: p),
                GboardNavRow(
                  title: 'Community',
                  summary: 'Telegram Community & Support',
                  icon: Icons.send_rounded,
                  palette: p,
                  onTap: () => NativeBridge.openUrl(AppConfig.telegramCommunityUrl),
                ),
              ],
            ),
          ),
          GboardFooterWatermark(palette: p),
        ],
      ),
    );
  }
}

class HelpFeedbackPage extends StatelessWidget {
  final GboardPalette palette;
  const HelpFeedbackPage({super.key, required this.palette});

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return GboardPageShell(
      title: 'Help & feedback',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            title: 'SUPPORT & FEEDBACK',
            child: Column(
              children: [
                GboardNavRow(
                  title: 'Report a bug or request a feature',
                  summary: 'Open an issue on GitHub Issues',
                  icon: Icons.bug_report_outlined,
                  palette: p,
                  onTap: () => NativeBridge.openUrl(AppConfig.githubIssuesNewUrl),
                ),
                GboardCardDivider(palette: p),
                GboardNavRow(
                  title: 'Join Telegram Community',
                  summary: 'Get beta builds and community tips',
                  icon: Icons.forum_outlined,
                  palette: p,
                  onTap: () => NativeBridge.openUrl(AppConfig.telegramCommunityUrl),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
