import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../core/services/settings_store.dart';
import '../../core/theme/gboard_palette.dart';
import '../../core/theme/liquid_glass_widgets.dart';
import '../preview/live_keyboard_sandbox_page.dart';

class ThemeSettingsPage extends StatelessWidget {
  final GboardSettingsStore store;
  final GboardPalette palette;

  const ThemeSettingsPage({super.key, required this.store, required this.palette});

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return GboardPageShell(
      title: 'Theme',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            title: 'UI STYLE & AMOLED',
            child: Column(
              children: [
                GboardNavRow(
                  title: 'Style',
                  summary: store.uiStyleMode.displayTitle,
                  icon: Icons.water_drop_rounded,
                  palette: p,
                  onTap: () {
                    store.uiStyleMode =
                        store.uiStyleMode == UIStyleMode.classic ? UIStyleMode.liquidGlass : UIStyleMode.classic;
                  },
                ),
                GboardCardDivider(palette: p),
                GboardToggleRow(
                  title: 'AMOLED Pure Black',
                  summary: 'True #000000 OLED backdrop for app & keyboard',
                  icon: Icons.nightlight_round,
                  palette: p,
                  value: store.amoledBlackEnabled,
                  onChanged: (v) => store.amoledBlackEnabled = v,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GboardCardGroup(
            palette: p,
            title: 'COLOR PALETTES',
            padding: const EdgeInsets.all(14),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: KeyboardThemeOption.values.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.45,
              ),
              itemBuilder: (context, idx) {
                final option = KeyboardThemeOption.values[idx];
                final selected = store.selectedTheme == option;
                return InkWell(
                  key: Key('theme_option_${option.rawValue}'),
                  onTap: () => store.selectedTheme = option,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                    decoration: BoxDecoration(
                      color: selected ? p.accent.withValues(alpha: 0.14) : p.surfaceAlt,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected ? p.accent : p.surfaceStroke,
                        width: selected ? 1.8 : 0.8,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(option.swatchHex),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1.5),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          option.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                            color: p.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GboardPillButton(
              title: 'Open Live Keyboard Preview',
              icon: Icons.keyboard_rounded,
              palette: p,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AnimatedBuilder(
                      animation: store,
                      builder: (ctx, _) => LiveKeyboardSandboxPage(
                        store: store,
                        palette: store.paletteFor(MediaQuery.platformBrightnessOf(ctx)),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class AppearancePage extends StatelessWidget {
  final GboardSettingsStore store;
  final GboardPalette palette;

  const AppearancePage({super.key, required this.store, required this.palette});

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return GboardPageShell(
      title: 'Appearance',
      palette: p,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          GboardCardGroup(
            palette: p,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Customize Icon & Keyboard Look',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: p.textPrimary),
                ),
                const SizedBox(height: 6),
                Text(
                  'Preview the official Gboard Pro launcher badges and select your Material 3 Expressive or 3D Liquid Glass surface palette.',
                  style: TextStyle(fontSize: 13.5, color: p.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GboardCardGroup(
            palette: p,
            title: 'APP LAUNCHER ICONS',
            child: Column(
              children: [
                for (var i = 0; i < AppConfig.launcherIcons.length; i++) ...[
                  if (i > 0) GboardCardDivider(palette: p),
                  _iconRow(AppConfig.launcherIcons[i], p),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
            child: Row(
              children: [
                Text(
                  'GBOARD UI',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: p.accent,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: p.accentContainer,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'beta',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: p.onAccentContainer),
                  ),
                ),
              ],
            ),
          ),
          GboardCardGroup(
            palette: p,
            child: Column(
              children: [
                for (var i = 0; i < KeyboardThemeOption.values.length; i++) ...[
                  if (i > 0) GboardCardDivider(palette: p),
                  _themeChoiceRow(KeyboardThemeOption.values[i], p),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconRow(LauncherIconOption opt, GboardPalette p) {
    final selected = store.selectedIconId == opt.id;
    return InkWell(
      onTap: () => store.selectedIconId = opt.id,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                opt.assetPath,
                width: 48,
                height: 48,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 48,
                  height: 48,
                  color: p.surfaceAlt,
                  child: Icon(Icons.keyboard_rounded, color: p.accent),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(opt.name, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: p.textPrimary)),
                  const SizedBox(height: 2),
                  Text(opt.description, style: TextStyle(fontSize: 12.5, color: p.textSecondary)),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
              color: selected ? p.accent : p.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _themeChoiceRow(KeyboardThemeOption option, GboardPalette p) {
    final selected = store.selectedTheme == option;
    return InkWell(
      onTap: () => store.selectedTheme = option,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color(option.swatchHex),
                border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1.5),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(option.title, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: p.textPrimary)),
                  const SizedBox(height: 2),
                  Text(option.description, style: TextStyle(fontSize: 12.5, color: p.textSecondary)),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
              color: selected ? p.accent : p.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
