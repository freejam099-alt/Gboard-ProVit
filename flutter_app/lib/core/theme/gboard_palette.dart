import 'package:flutter/material.dart';
import '../config/app_config.dart';

/// Exact Dart port of Android GboardM3Helper.Palette + LiquidGlass runtime colors.
class GboardPalette {
  final Color windowBackground;
  final Color surface;
  final Color surfaceAlt;
  final Color surfaceStroke;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color accentContainer;
  final Color onAccentContainer;
  final Color ctaForeground;
  final bool isDark;
  final bool isAmoled;
  final bool isLiquidGlass;

  final Color orbBodyTop;
  final Color orbBodyMid;
  final Color orbBodyBot;
  final Color keyBackground;
  final Color keyFunction;
  final Color keyboardBackground;

  const GboardPalette({
    required this.windowBackground,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceStroke,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.accentContainer,
    required this.onAccentContainer,
    required this.ctaForeground,
    required this.isDark,
    required this.isAmoled,
    required this.isLiquidGlass,
    required this.orbBodyTop,
    required this.orbBodyMid,
    required this.orbBodyBot,
    required this.keyBackground,
    required this.keyFunction,
    required this.keyboardBackground,
  });

  static GboardPalette resolve({
    required UIStyleMode style,
    required KeyboardThemeOption theme,
    required bool isDark,
    required bool isAmoled,
  }) {
    final glass = style == UIStyleMode.liquidGlass;

    if (isAmoled) {
      final (Color accent, Color accentContainer, Color ctaDarkText) = switch (theme) {
        KeyboardThemeOption.blushLilac => (
            const Color(0xFFD0BCFF),
            const Color(0xFF2B1E4A),
            const Color(0xFF24152F),
          ),
        KeyboardThemeOption.cottonCandy => (
            const Color(0xFFFF80AB),
            const Color(0xFF4A1228),
            const Color(0xFF2D121B),
          ),
        KeyboardThemeOption.sunsetPeach => (
            const Color(0xFFFF8A65),
            const Color(0xFF461E14),
            const Color(0xFF2D1610),
          ),
        KeyboardThemeOption.freshMint => (
            const Color(0xFF80CBC4),
            const Color(0xFF0E352F),
            const Color(0xFF0E1F1E),
          ),
        KeyboardThemeOption.ocean || KeyboardThemeOption.systemDefault => (
            const Color(0xFFA8C7FA),
            const Color(0xFF142238),
            const Color(0xFF09162B),
          ),
      };

      if (!glass) {
        return GboardPalette(
          windowBackground: const Color(0xFF000000),
          surface: const Color(0xFF141518),
          surfaceAlt: const Color(0xFF1F2126),
          surfaceStroke: Colors.white.withValues(alpha: 0.14),
          textPrimary: const Color(0xFFE6E1E5),
          textSecondary: const Color(0xFFCAC4D0),
          accent: accent,
          accentContainer: accentContainer,
          onAccentContainer: const Color(0xFFD3E3FD),
          ctaForeground: ctaDarkText,
          isDark: true,
          isAmoled: true,
          isLiquidGlass: false,
          orbBodyTop: const Color(0xFF273046),
          orbBodyMid: const Color(0xFF06080E),
          orbBodyBot: const Color(0xFF1B2336),
          keyBackground: const Color(0xFF1C1E24),
          keyFunction: const Color(0xFF121418),
          keyboardBackground: const Color(0xFF000000),
        );
      }
      return GboardPalette(
        windowBackground: const Color(0xFF000000),
        surface: const Color(0xFF0A0C12),
        surfaceAlt: const Color(0xFF10131C),
        surfaceStroke: const Color(0x40A8C7FA),
        textPrimary: const Color(0xFFF5F7FF),
        textSecondary: const Color(0xFFB0B8D0),
        accent: accent,
        accentContainer: accentContainer,
        onAccentContainer: const Color(0xFFD8E8FF),
        ctaForeground: ctaDarkText,
        isDark: true,
        isAmoled: true,
        isLiquidGlass: true,
        orbBodyTop: const Color(0xFF273046),
        orbBodyMid: const Color(0xFF06080E),
        orbBodyBot: const Color(0xFF1B2336),
        keyBackground: const Color(0xFF131722),
        keyFunction: const Color(0xFF0C0F18),
        keyboardBackground: const Color(0xFF000000),
      );
    }

    final m3Stroke = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.black.withValues(alpha: 0.08);

    switch (theme) {
      case KeyboardThemeOption.blushLilac:
        return GboardPalette(
          windowBackground: Color(isDark ? 0xFF181122 : 0xFFF7EFFA),
          surface: Color(isDark ? 0xFF241C2E : (glass ? 0xFFFAF3FE : 0xFFFFFFFF)),
          surfaceAlt: Color(isDark ? 0xFF322840 : 0xFFEBD7FA),
          surfaceStroke: glass
              ? Color(isDark ? 0x44D0BCFF : 0x33542983)
              : m3Stroke,
          textPrimary: Color(isDark ? 0xFFF5EEFF : 0xFF24152F),
          textSecondary: Color(isDark ? 0xFFCCC2DC : 0xFF5F4B6E),
          accent: Color(isDark ? 0xFFD0BCFF : 0xFF542983),
          accentContainer: Color(isDark ? 0xFF4F378B : 0xFFEBD7FA),
          onAccentContainer: Color(isDark ? 0xFFEADDFF : 0xFF24152F),
          ctaForeground: Color(isDark ? 0xFF24152F : 0xFFFFFFFF),
          isDark: isDark,
          isAmoled: false,
          isLiquidGlass: glass,
          orbBodyTop: Color(isDark ? 0xFF453763 : 0xFFFFFFFF),
          orbBodyMid: Color(isDark ? 0xFF1B1429 : 0xFFE9D8FA),
          orbBodyBot: Color(isDark ? 0xFF352952 : 0xFFF7EFFD),
          keyBackground: Color(isDark ? 0xFF2D233D : (glass ? 0xFFFCF7FF : 0xFFFFFFFF)),
          keyFunction: Color(isDark ? 0xFF3F2F59 : 0xFFE5D0F7),
          keyboardBackground: Color(isDark ? 0xFF181122 : 0xFFF1E1FA),
        );

      case KeyboardThemeOption.cottonCandy:
        return GboardPalette(
          windowBackground: Color(isDark ? 0xFF1F1117 : 0xFFFDE7E9),
          surface: Color(isDark ? 0xFF2E1922 : (glass ? 0xFFFFF4F7 : 0xFFFFFFFF)),
          surfaceAlt: Color(isDark ? 0xFF402330 : 0xFFF6B0CA),
          surfaceStroke: glass
              ? Color(isDark ? 0x44FF80AB : 0x33B80058)
              : m3Stroke,
          textPrimary: Color(isDark ? 0xFFFCE4EC : 0xFF2D121B),
          textSecondary: Color(isDark ? 0xFFF8BBD0 : 0xFF6D4352),
          accent: Color(isDark ? 0xFFFF80AB : 0xFFB80058),
          accentContainer: Color(isDark ? 0xFF880E4F : 0xFFF6B0CA),
          onAccentContainer: Color(isDark ? 0xFFFCE4EC : 0xFF2D121B),
          ctaForeground: Color(isDark ? 0xFF2D121B : 0xFFFFFFFF),
          isDark: isDark,
          isAmoled: false,
          isLiquidGlass: glass,
          orbBodyTop: Color(isDark ? 0xFF572B3F : 0xFFFFFFFF),
          orbBodyMid: Color(isDark ? 0xFF22111A : 0xFFFAD7E4),
          orbBodyBot: Color(isDark ? 0xFF452132 : 0xFFFFF2F6),
          keyBackground: Color(isDark ? 0xFF361E29 : (glass ? 0xFFFFF5F8 : 0xFFFFFFFF)),
          keyFunction: Color(isDark ? 0xFF4E2638 : 0xFFF5C2D4),
          keyboardBackground: Color(isDark ? 0xFF1F1117 : 0xFFFADCE3),
        );

      case KeyboardThemeOption.sunsetPeach:
        return GboardPalette(
          windowBackground: Color(isDark ? 0xFF1C1310 : 0xFFFDE8E7),
          surface: Color(isDark ? 0xFF281C17 : (glass ? 0xFFFFF5F2 : 0xFFFFFFFF)),
          surfaceAlt: Color(isDark ? 0xFF372720 : 0xFFFD987C),
          surfaceStroke: glass
              ? Color(isDark ? 0x44FF8A65 : 0x33D35A2D)
              : m3Stroke,
          textPrimary: Color(isDark ? 0xFFFBE9E7 : 0xFF2D1610),
          textSecondary: Color(isDark ? 0xFFFFCCBC : 0xFF6E443A),
          accent: Color(isDark ? 0xFFFF7043 : 0xFFD35A2D),
          accentContainer: Color(isDark ? 0xFF5D2416 : 0xFFFD987C),
          onAccentContainer: Color(isDark ? 0xFFFFDBCF : 0xFF2D1610),
          ctaForeground: Color(isDark ? 0xFF2D1610 : 0xFFFFFFFF),
          isDark: isDark,
          isAmoled: false,
          isLiquidGlass: glass,
          orbBodyTop: Color(isDark ? 0xFF4F342A : 0xFFFFFFFF),
          orbBodyMid: Color(isDark ? 0xFF201511 : 0xFFFCDAD0),
          orbBodyBot: Color(isDark ? 0xFF3E2820 : 0xFFFFF4F0),
          keyBackground: Color(isDark ? 0xFF31221C : (glass ? 0xFFFFF7F4 : 0xFFFFFFFF)),
          keyFunction: Color(isDark ? 0xFF462E24 : 0xFFFBD2C6),
          keyboardBackground: Color(isDark ? 0xFF1C1310 : 0xFFF9DDD5),
        );

      case KeyboardThemeOption.freshMint:
        return GboardPalette(
          windowBackground: Color(isDark ? 0xFF0E1815 : 0xFFEFF5F5),
          surface: Color(isDark ? 0xFF162520 : (glass ? 0xFFF4FCFA : 0xFFFFFFFF)),
          surfaceAlt: Color(isDark ? 0xFF20342E : 0xFFD4FAEF),
          surfaceStroke: glass
              ? Color(isDark ? 0x4480CBC4 : 0x33046665)
              : m3Stroke,
          textPrimary: Color(isDark ? 0xFFE0F2F1 : 0xFF0E1F1E),
          textSecondary: Color(isDark ? 0xFFB2DFDB : 0xFF3F5C5A),
          accent: Color(isDark ? 0xFF4DB6AC : 0xFF046665),
          accentContainer: Color(isDark ? 0xFF0E3E37 : 0xFFD4FAEF),
          onAccentContainer: Color(isDark ? 0xFFB2DFDB : 0xFF0E1F1E),
          ctaForeground: Color(isDark ? 0xFF0E1F1E : 0xFFFFFFFF),
          isDark: isDark,
          isAmoled: false,
          isLiquidGlass: glass,
          orbBodyTop: Color(isDark ? 0xFF29463D : 0xFFFFFFFF),
          orbBodyMid: Color(isDark ? 0xFF101E19 : 0xFFD4F5EB),
          orbBodyBot: Color(isDark ? 0xFF1F3830 : 0xFFF1FCF9),
          keyBackground: Color(isDark ? 0xFF1D302A : (glass ? 0xFFF6FDFB : 0xFFFFFFFF)),
          keyFunction: Color(isDark ? 0xFF234239 : 0xFFCCEFE5),
          keyboardBackground: Color(isDark ? 0xFF0E1815 : 0xFFE2F2EE),
        );

      case KeyboardThemeOption.ocean:
        return GboardPalette(
          windowBackground: Color(isDark ? 0xFF101322 : 0xFFEFF3FD),
          surface: Color(isDark ? 0xFF191D32 : (glass ? 0xFFF4F7FE : 0xFFFFFFFF)),
          surfaceAlt: Color(isDark ? 0xFF232845 : 0xFFDCE5FA),
          surfaceStroke: glass
              ? Color(isDark ? 0x449FA8DA : 0x333949AB)
              : m3Stroke,
          textPrimary: Color(isDark ? 0xFFE8EAF6 : 0xFF12182E),
          textSecondary: Color(isDark ? 0xFFC5CAE9 : 0xFF3F4A6A),
          accent: Color(isDark ? 0xFF7986CB : 0xFF3949AB),
          accentContainer: Color(isDark ? 0xFF1E265C : 0xFFD1D9FA),
          onAccentContainer: Color(isDark ? 0xFFE8EAF6 : 0xFF101642),
          ctaForeground: Color(isDark ? 0xFF101642 : 0xFFFFFFFF),
          isDark: isDark,
          isAmoled: false,
          isLiquidGlass: glass,
          orbBodyTop: Color(isDark ? 0xFF313A63 : 0xFFFFFFFF),
          orbBodyMid: Color(isDark ? 0xFF13182E : 0xFFDDE5FA),
          orbBodyBot: Color(isDark ? 0xFF273054 : 0xFFF5F7FE),
          keyBackground: Color(isDark ? 0xFF212742 : (glass ? 0xFFF7F9FF : 0xFFFFFFFF)),
          keyFunction: Color(isDark ? 0xFF2B3359 : 0xFFDCE3F7),
          keyboardBackground: Color(isDark ? 0xFF101322 : 0xFFE7ECFA),
        );

      case KeyboardThemeOption.systemDefault:
        if (!glass) {
          return GboardPalette(
            windowBackground: Color(isDark ? 0xFF141519 : 0xFFF3F5F9),
            surface: Color(isDark ? 0xFF1E2026 : 0xFFFFFFFF),
            surfaceAlt: Color(isDark ? 0xFF282B33 : 0xFFE9EDF6),
            surfaceStroke: m3Stroke,
            textPrimary: Color(isDark ? 0xFFE4E2E6 : 0xFF1B1C1F),
            textSecondary: Color(isDark ? 0xFFC5C6D0 : 0xFF5E626C),
            accent: Color(isDark ? 0xFFA8C7FA : 0xFF1A73E8),
            accentContainer: Color(isDark ? 0xFF0842A0 : 0xFFD3E3FD),
            onAccentContainer: Color(isDark ? 0xFFD3E3FD : 0xFF041E49),
            ctaForeground: Color(isDark ? 0xFF041E49 : 0xFFFFFFFF),
            isDark: isDark,
            isAmoled: false,
            isLiquidGlass: false,
            orbBodyTop: Color(isDark ? 0xFF394466 : 0xFFFFFFFF),
            orbBodyMid: Color(isDark ? 0xFF111522 : 0xFFE5E8F6),
            orbBodyBot: Color(isDark ? 0xFF2D3754 : 0xFFF7F8FE),
            keyBackground: Color(isDark ? 0xFF2B2D33 : 0xFFFFFFFF),
            keyFunction: Color(isDark ? 0xFF202227 : 0xFFDFE4EF),
            keyboardBackground: Color(isDark ? 0xFF141519 : 0xFFECEFF6),
          );
        }
        return GboardPalette(
          windowBackground: Color(isDark ? 0xFF121318 : 0xFFEFEFF6),
          surface: Color(isDark ? 0xFF1A1D2A : 0xFFF7F8FD),
          surfaceAlt: Color(isDark ? 0xFF232738 : 0xFFE8EBF8),
          surfaceStroke: isDark
              ? const Color(0x3DA8C7FA)
              : Colors.white.withValues(alpha: 0.85),
          textPrimary: Color(isDark ? 0xFFF5F7FF : 0xFF0E1224),
          textSecondary: Color(isDark ? 0xFFB0B8D0 : 0xFF525A70),
          accent: Color(isDark ? 0xFFA8C7FA : 0xFF283CF5),
          accentContainer: Color(isDark ? 0xFF1B2B4B : 0xFFE3E7FC),
          onAccentContainer: Color(isDark ? 0xFFD8E8FF : 0xFF16227A),
          ctaForeground: Color(isDark ? 0xFF041E49 : 0xFFFFFFFF),
          isDark: isDark,
          isAmoled: false,
          isLiquidGlass: true,
          orbBodyTop: Color(isDark ? 0xFF394466 : 0xFFFFFFFF),
          orbBodyMid: Color(isDark ? 0xFF111522 : 0xFFE5E8F6),
          orbBodyBot: Color(isDark ? 0xFF2D3754 : 0xFFF7F8FE),
          keyBackground: Color(isDark ? 0xFF252A3C : 0xFFFFFFFF),
          keyFunction: Color(isDark ? 0xFF1C2236 : 0xFFE1E5F5),
          keyboardBackground: Color(isDark ? 0xFF121318 : 0xFFEAEBF4),
        );
    }
  }
}
