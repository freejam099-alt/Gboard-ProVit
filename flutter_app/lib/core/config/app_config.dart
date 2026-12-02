enum UIStyleMode {
  classic('classic', 'Classic Material UI (Default)', 'Clean Material You / Material 3 UI across app settings & keyboard'),
  liquidGlass('liquid_glass', '3D Liquid Glass UI', '3D water-drop Liquid Glass cards, orbs, pills, switches & keyboard');

  final String rawValue;
  final String displayTitle;
  final String displaySubtitle;
  const UIStyleMode(this.rawValue, this.displayTitle, this.displaySubtitle);

  static UIStyleMode fromRaw(String? raw) {
    return UIStyleMode.values.firstWhere(
      (e) => e.rawValue == raw,
      orElse: () => UIStyleMode.classic,
    );
  }
}

enum KeyboardThemeOption {
  systemDefault('default', 'Dynamic System', 'Adaptive Material You dynamic tones matching your device wallpaper', 0xFF283CF5),
  blushLilac('blush_lilac', 'Blush Lilac', 'Signature light pastel lilac & royal purple expressive styling', 0xFF7C4DFF),
  cottonCandy('cotton_candy', 'Cotton Candy', 'Powder pink & vibrant magenta highlights with high legibility', 0xFFD81B60),
  sunsetPeach('sunset_peach', 'Sunset Peach', 'Expressive coral, golden amber & warm sunset tones', 0xFFFF7043),
  freshMint('fresh_mint', 'Fresh Mint', 'Fresh botanical sage, emerald mint & eucalyptus clover tones', 0xFF00897B),
  ocean('ocean', 'Ocean Sapphire', 'Cobalt & twilight sapphire glass styling with crisp keycaps', 0xFF3949AB);

  final String rawValue;
  final String title;
  final String description;
  final int swatchHex;
  const KeyboardThemeOption(this.rawValue, this.title, this.description, this.swatchHex);

  static KeyboardThemeOption fromRaw(String? raw) {
    if (raw == 'rainbow') return KeyboardThemeOption.sunsetPeach;
    if (raw == 'botanical') return KeyboardThemeOption.freshMint;
    return KeyboardThemeOption.values.firstWhere(
      (e) => e.rawValue == raw,
      orElse: () => KeyboardThemeOption.systemDefault,
    );
  }
}

class LauncherIconOption {
  final String id;
  final String name;
  final String description;
  final String assetPath;
  const LauncherIconOption({
    required this.id,
    required this.name,
    required this.description,
    required this.assetPath,
  });
}

abstract final class AppConfig {
  static const String appName = 'Gboard Pro';
  static const String bundleId = 'com.smartworldarafath.gboardpro';
  static const String keyboardBundleId = 'com.smartworldarafath.gboardpro.keyboard';
  static const String patchVersion = '2.2.1 (Beta 3)';
  static const String fullVersionName = '18.6.3-v2.2.1-beta3';
  static const String buildNumber = '176071777';

  static const String githubLatestReleaseApi =
      'https://api.github.com/repos/smartworldarafath/Gboard_Pro/releases/latest';
  static const String githubReleasesListApi =
      'https://api.github.com/repos/smartworldarafath/Gboard_Pro/releases?per_page=15';
  static const String githubIssuesNewUrl =
      'https://github.com/smartworldarafath/Gboard_Pro/issues/new';
  static const String githubRepoWebUrl =
      'https://github.com/smartworldarafath/Gboard_Pro';
  static const String telegramCommunityUrl = 'https://t.me/Gboard_Pro';

  static const List<LauncherIconOption> launcherIcons = [
    LauncherIconOption(
      id: 'default',
      name: 'Classic Gboard Pro',
      description: 'Official Material You adaptive icon with dynamic monochrome theme',
      assetPath: 'assets/images/icon_default.png',
    ),
    LauncherIconOption(
      id: 'purple',
      name: 'Expressive Purple',
      description: 'Vibrant violet-purple gradient with high contrast keycap glow',
      assetPath: 'assets/images/icon_purple.png',
    ),
    LauncherIconOption(
      id: 'slate',
      name: 'Slate Charcoal',
      description: 'Minimalist graphite matte aesthetic with clean neutral tones',
      assetPath: 'assets/images/icon_slate.png',
    ),
    LauncherIconOption(
      id: 'forest_green',
      name: 'Forest Emerald',
      description: 'Nature-inspired emerald green with deep sage keycaps',
      assetPath: 'assets/images/icon_forest_green.png',
    ),
    LauncherIconOption(
      id: 'navy_blue',
      name: 'Midnight Navy',
      description: 'Deep indigo and cobalt blue with luminous typing accent',
      assetPath: 'assets/images/icon_navy_blue.png',
    ),
  ];
}
