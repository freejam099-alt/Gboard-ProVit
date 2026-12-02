import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../config/app_config.dart';
import '../theme/gboard_palette.dart';
import 'native_bridge.dart';

/// Shared state store synced seamlessly with GboardProKeyboard.appex via iOS Keychain + Darwin notifications.
class GboardSettingsStore extends ChangeNotifier {
  UIStyleMode _uiStyleMode = UIStyleMode.classic;
  KeyboardThemeOption _selectedTheme = KeyboardThemeOption.systemDefault;
  bool _amoledBlackEnabled = false;
  String _selectedIconId = 'default';

  List<String> _enabledLanguageCodes = ['en-US', 'bn-BD', 'ko-KR'];
  String _activeLanguageCode = 'en-US';

  // Keyboard Preferences
  bool _numberRowEnabled = true;
  bool _keyPressPopupEnabled = true;
  bool _hapticFeedbackEnabled = true;
  double _hapticStrength = 0.65;
  bool _keySoundEnabled = false;
  bool _oneHandedMode = false;
  double _keyboardHeightScale = 1.0;

  // Corrections & Suggestions
  bool _showSuggestionStrip = true;
  bool _autoCorrectionEnabled = true;
  bool _autoCapitalizationEnabled = true;
  bool _doubleSpacePeriodEnabled = true;

  // Glide Typing
  bool _glideTypingEnabled = true;
  bool _showGestureTrail = true;

  // Clipboard & Emoji
  bool _clipboardHistoryEnabled = true;
  List<String> _clipboardItems = [
    'Gboard Pro v2.2.1 (Beta 3)',
    'Hello from Gboard Pro!',
  ];
  int _clipboardRetentionHours = 24;

  // Pro AI & Board UI (Android Feature Parity)
  bool _aiWritingToolsEnabled = true;
  bool _aiAllKeyboardsEnabled = true;
  bool _advancedVoiceEnabled = true;
  bool _roundedKeysEnabled = true;
  bool _googleSansEnabled = true;
  bool _undoButtonEnabled = true;
  bool _frequentEmojisEnabled = false;
  List<String> _recentEmojis = [];
  String _writingToolsBackend = 'cloud';

  // Notifications & Beta Program
  bool _notifyAppUpdatesAlert = true;
  bool _notifyBetaApkAlert = true;
  bool _notifyBetaFeatures = true;
  bool _betaNewFeaturesSliderEnabled = false;

  // Rambler handoff
  String _pendingRamblerText = '';
  double _pendingRamblerTimestamp = 0;

  // Navigation deep link callback
  void Function(String route)? onDeepLink;
  StreamSubscription<Map<dynamic, dynamic>>? _eventSub;

  UIStyleMode get uiStyleMode => _uiStyleMode;
  KeyboardThemeOption get selectedTheme => _selectedTheme;
  bool get amoledBlackEnabled => _amoledBlackEnabled;
  String get selectedIconId => _selectedIconId;
  List<String> get enabledLanguageCodes => List.unmodifiable(_enabledLanguageCodes);
  String get activeLanguageCode => _activeLanguageCode;

  bool get numberRowEnabled => _numberRowEnabled;
  bool get keyPressPopupEnabled => _keyPressPopupEnabled;
  bool get hapticFeedbackEnabled => _hapticFeedbackEnabled;
  double get hapticStrength => _hapticStrength;
  bool get keySoundEnabled => _keySoundEnabled;
  bool get oneHandedMode => _oneHandedMode;
  double get keyboardHeightScale => _keyboardHeightScale;

  bool get showSuggestionStrip => _showSuggestionStrip;
  bool get autoCorrectionEnabled => _autoCorrectionEnabled;
  bool get autoCapitalizationEnabled => _autoCapitalizationEnabled;
  bool get doubleSpacePeriodEnabled => _doubleSpacePeriodEnabled;

  bool get glideTypingEnabled => _glideTypingEnabled;
  bool get showGestureTrail => _showGestureTrail;

  bool get clipboardHistoryEnabled => _clipboardHistoryEnabled;
  List<String> get clipboardItems => List.unmodifiable(_clipboardItems);
  int get clipboardRetentionHours => _clipboardRetentionHours;

  bool get aiWritingToolsEnabled => _aiWritingToolsEnabled;
  bool get aiAllKeyboardsEnabled => _aiAllKeyboardsEnabled;
  bool get advancedVoiceEnabled => _advancedVoiceEnabled;
  bool get roundedKeysEnabled => _roundedKeysEnabled;
  bool get googleSansEnabled => _googleSansEnabled;
  bool get undoButtonEnabled => _undoButtonEnabled;
  bool get frequentEmojisEnabled => _frequentEmojisEnabled;
  List<String> get recentEmojis => List.unmodifiable(_recentEmojis);
  String get writingToolsBackend => _writingToolsBackend;

  bool get notifyAppUpdatesAlert => _notifyAppUpdatesAlert;
  bool get notifyBetaApkAlert => _notifyBetaApkAlert;
  bool get notifyBetaFeatures => _notifyBetaFeatures;
  bool get betaNewFeaturesSliderEnabled => _betaNewFeaturesSliderEnabled;

  String get pendingRamblerText => _pendingRamblerText;

  GboardPalette paletteFor(Brightness platformBrightness) {
    final isDark = platformBrightness == Brightness.dark || _amoledBlackEnabled;
    return GboardPalette.resolve(
      style: _uiStyleMode,
      theme: _selectedTheme,
      isDark: isDark,
      isAmoled: _amoledBlackEnabled,
    );
  }

  Future<void> init() async {
    await reloadFromNative();
    _eventSub?.cancel();
    _eventSub = NativeBridge.events.listen((event) {
      final type = event['type'];
      if (type == 'prefs_changed') {
        reloadFromNative();
      } else if (type == 'deep_link') {
        final route = event['route'] as String? ?? 'settings';
        onDeepLink?.call(route);
      }
    });
    final pendingRoute = await NativeBridge.getPendingDeepLink();
    if (pendingRoute != null && pendingRoute.isNotEmpty) {
      onDeepLink?.call(pendingRoute);
    }
  }

  Future<void> reloadFromNative() async {
    final raw = await NativeBridge.loadStateJson();
    if (raw == null || raw.isEmpty) return;
    try {
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) return;
      _applyMap(map);
      notifyListeners();
    } catch (_) {}
  }

  void _applyMap(Map<String, dynamic> map) {
    _uiStyleMode = UIStyleMode.fromRaw(map['uiStyleModeRaw'] as String?);
    _selectedTheme = KeyboardThemeOption.fromRaw(map['selectedThemeRaw'] as String?);
    _amoledBlackEnabled = map['amoledBlackEnabled'] as bool? ?? _amoledBlackEnabled;
    final langs = (map['enabledLanguageCodes'] as List?)?.whereType<String>().toList();
    if (langs != null && langs.isNotEmpty) _enabledLanguageCodes = langs;
    final active = map['activeLanguageCode'] as String?;
    if (active != null && active.isNotEmpty) _activeLanguageCode = active;

    _numberRowEnabled = map['numberRowEnabled'] as bool? ?? _numberRowEnabled;
    _keyPressPopupEnabled = map['keyPressPopupEnabled'] as bool? ?? _keyPressPopupEnabled;
    _hapticFeedbackEnabled = map['hapticFeedbackEnabled'] as bool? ?? _hapticFeedbackEnabled;
    _hapticStrength = (map['hapticStrength'] as num?)?.toDouble() ?? _hapticStrength;
    _keySoundEnabled = map['keySoundEnabled'] as bool? ?? _keySoundEnabled;
    _oneHandedMode = map['oneHandedMode'] as bool? ?? _oneHandedMode;
    _keyboardHeightScale = (map['keyboardHeightScale'] as num?)?.toDouble() ?? _keyboardHeightScale;

    _showSuggestionStrip = map['showSuggestionStrip'] as bool? ?? _showSuggestionStrip;
    _autoCorrectionEnabled = map['autoCorrectionEnabled'] as bool? ?? _autoCorrectionEnabled;
    _autoCapitalizationEnabled = map['autoCapitalizationEnabled'] as bool? ?? _autoCapitalizationEnabled;
    _doubleSpacePeriodEnabled = map['doubleSpacePeriodEnabled'] as bool? ?? _doubleSpacePeriodEnabled;
    _glideTypingEnabled = map['glideTypingEnabled'] as bool? ?? _glideTypingEnabled;
    _showGestureTrail = map['showGestureTrail'] as bool? ?? _showGestureTrail;

    _clipboardHistoryEnabled = map['clipboardHistoryEnabled'] as bool? ?? _clipboardHistoryEnabled;
    final clips = (map['clipboardItems'] as List?)?.whereType<String>().toList();
    if (clips != null) _clipboardItems = clips;
    _clipboardRetentionHours = (map['clipboardRetentionHours'] as num?)?.toInt() ?? _clipboardRetentionHours;

    _pendingRamblerText = map['pendingRamblerText'] as String? ?? _pendingRamblerText;
    _pendingRamblerTimestamp = (map['pendingRamblerTimestamp'] as num?)?.toDouble() ?? _pendingRamblerTimestamp;

    _aiWritingToolsEnabled = map['aiWritingToolsEnabled'] as bool? ?? _aiWritingToolsEnabled;
    _aiAllKeyboardsEnabled = map['aiAllKeyboardsEnabled'] as bool? ?? _aiAllKeyboardsEnabled;
    _advancedVoiceEnabled = map['advancedVoiceEnabled'] as bool? ?? _advancedVoiceEnabled;
    _roundedKeysEnabled = map['roundedKeysEnabled'] as bool? ?? _roundedKeysEnabled;
    _googleSansEnabled = map['googleSansEnabled'] as bool? ?? _googleSansEnabled;
    _undoButtonEnabled = map['undoButtonEnabled'] as bool? ?? _undoButtonEnabled;
    _frequentEmojisEnabled = map['frequentEmojisEnabled'] as bool? ?? _frequentEmojisEnabled;
    final rec = (map['recentEmojis'] as List?)?.whereType<String>().toList();
    if (rec != null) _recentEmojis = rec;
    _writingToolsBackend = map['writingToolsBackend'] as String? ?? _writingToolsBackend;
  }

  /// Exact JSON schema matching Swift SharedSettingsPayload in KeychainSharedBridge.swift.
  Map<String, dynamic> toSharedPayloadJson() => {
        'updatedAt': DateTime.now().millisecondsSinceEpoch / 1000.0,
        'uiStyleModeRaw': _uiStyleMode.rawValue,
        'selectedThemeRaw': _selectedTheme.rawValue,
        'amoledBlackEnabled': _amoledBlackEnabled,
        'enabledLanguageCodes': _enabledLanguageCodes,
        'activeLanguageCode': _activeLanguageCode,
        'numberRowEnabled': _numberRowEnabled,
        'keyPressPopupEnabled': _keyPressPopupEnabled,
        'hapticFeedbackEnabled': _hapticFeedbackEnabled,
        'hapticStrength': _hapticStrength,
        'keySoundEnabled': _keySoundEnabled,
        'oneHandedMode': _oneHandedMode,
        'keyboardHeightScale': _keyboardHeightScale,
        'showSuggestionStrip': _showSuggestionStrip,
        'autoCorrectionEnabled': _autoCorrectionEnabled,
        'autoCapitalizationEnabled': _autoCapitalizationEnabled,
        'doubleSpacePeriodEnabled': _doubleSpacePeriodEnabled,
        'glideTypingEnabled': _glideTypingEnabled,
        'showGestureTrail': _showGestureTrail,
        'clipboardHistoryEnabled': _clipboardHistoryEnabled,
        'clipboardItems': _clipboardItems,
        'clipboardRetentionHours': _clipboardRetentionHours,
        'pendingRamblerText': _pendingRamblerText,
        'pendingRamblerTimestamp': _pendingRamblerTimestamp,
        'aiWritingToolsEnabled': _aiWritingToolsEnabled,
        'aiAllKeyboardsEnabled': _aiAllKeyboardsEnabled,
        'advancedVoiceEnabled': _advancedVoiceEnabled,
        'roundedKeysEnabled': _roundedKeysEnabled,
        'googleSansEnabled': _googleSansEnabled,
        'undoButtonEnabled': _undoButtonEnabled,
        'frequentEmojisEnabled': _frequentEmojisEnabled,
        'recentEmojis': _recentEmojis,
        'writingToolsBackend': _writingToolsBackend,
      };

  void _commit([VoidCallback? mutate]) {
    mutate?.call();
    notifyListeners();
    unawaited(NativeBridge.saveStateJson(jsonEncode(toSharedPayloadJson())));
  }

  set uiStyleMode(UIStyleMode v) => _commit(() => _uiStyleMode = v);
  set selectedTheme(KeyboardThemeOption v) => _commit(() => _selectedTheme = v);
  set amoledBlackEnabled(bool v) => _commit(() => _amoledBlackEnabled = v);
  set selectedIconId(String v) => _commit(() => _selectedIconId = v);
  set activeLanguageCode(String v) => _commit(() => _activeLanguageCode = v);

  set numberRowEnabled(bool v) => _commit(() => _numberRowEnabled = v);
  set keyPressPopupEnabled(bool v) => _commit(() => _keyPressPopupEnabled = v);
  set hapticFeedbackEnabled(bool v) => _commit(() => _hapticFeedbackEnabled = v);
  set hapticStrength(double v) => _commit(() => _hapticStrength = v);
  set keySoundEnabled(bool v) => _commit(() => _keySoundEnabled = v);
  set oneHandedMode(bool v) => _commit(() => _oneHandedMode = v);
  set keyboardHeightScale(double v) => _commit(() => _keyboardHeightScale = v);

  set showSuggestionStrip(bool v) => _commit(() => _showSuggestionStrip = v);
  set autoCorrectionEnabled(bool v) => _commit(() => _autoCorrectionEnabled = v);
  set autoCapitalizationEnabled(bool v) => _commit(() => _autoCapitalizationEnabled = v);
  set doubleSpacePeriodEnabled(bool v) => _commit(() => _doubleSpacePeriodEnabled = v);
  set glideTypingEnabled(bool v) => _commit(() => _glideTypingEnabled = v);
  set showGestureTrail(bool v) => _commit(() => _showGestureTrail = v);

  set clipboardHistoryEnabled(bool v) => _commit(() => _clipboardHistoryEnabled = v);
  set clipboardRetentionHours(int v) => _commit(() => _clipboardRetentionHours = v);

  set aiWritingToolsEnabled(bool v) => _commit(() => _aiWritingToolsEnabled = v);
  set aiAllKeyboardsEnabled(bool v) => _commit(() => _aiAllKeyboardsEnabled = v);
  set advancedVoiceEnabled(bool v) => _commit(() => _advancedVoiceEnabled = v);
  set roundedKeysEnabled(bool v) => _commit(() => _roundedKeysEnabled = v);
  set googleSansEnabled(bool v) => _commit(() => _googleSansEnabled = v);
  set undoButtonEnabled(bool v) => _commit(() => _undoButtonEnabled = v);
  set frequentEmojisEnabled(bool v) => _commit(() => _frequentEmojisEnabled = v);
  set writingToolsBackend(String v) => _commit(() => _writingToolsBackend = v);

  set notifyAppUpdatesAlert(bool v) => _commit(() => _notifyAppUpdatesAlert = v);
  set notifyBetaApkAlert(bool v) => _commit(() => _notifyBetaApkAlert = v);
  set notifyBetaFeatures(bool v) => _commit(() => _notifyBetaFeatures = v);
  set betaNewFeaturesSliderEnabled(bool v) => _commit(() => _betaNewFeaturesSliderEnabled = v);

  void addLanguage(String code) {
    if (_enabledLanguageCodes.contains(code)) return;
    _commit(() => _enabledLanguageCodes = [..._enabledLanguageCodes, code]);
  }

  void removeLanguage(String code) {
    if (_enabledLanguageCodes.length <= 1) return;
    _commit(() {
      _enabledLanguageCodes = _enabledLanguageCodes.where((e) => e != code).toList();
      if (_activeLanguageCode == code) {
        _activeLanguageCode = _enabledLanguageCodes.first;
      }
    });
  }

  void cycleActiveLanguage() {
    if (_enabledLanguageCodes.length <= 1) return;
    final idx = _enabledLanguageCodes.indexOf(_activeLanguageCode);
    final nextIdx = idx < 0 ? 0 : (idx + 1) % _enabledLanguageCodes.length;
    _commit(() => _activeLanguageCode = _enabledLanguageCodes[nextIdx]);
  }

  void saveClipboardEntry(String text) {
    final trimmed = text.trim();
    if (!_clipboardHistoryEnabled || trimmed.isEmpty) return;
    final updated = [trimmed, ..._clipboardItems.where((e) => e != trimmed)];
    final capped = updated.length > 100 ? updated.sublist(0, 100) : updated;
    if (listEquals(capped, _clipboardItems)) return;
    _commit(() => _clipboardItems = capped);
  }

  void clearClipboardHistory() => _commit(() => _clipboardItems = []);

  void recordEmojiUse(String emoji) {
    if (emoji.isEmpty) return;
    final updated = [emoji, ..._recentEmojis.where((e) => e != emoji)];
    final capped = updated.length > 24 ? updated.sublist(0, 24) : updated;
    if (listEquals(capped, _recentEmojis)) return;
    _commit(() => _recentEmojis = capped);
  }

  void savePendingRamblerText(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _commit(() {
      _pendingRamblerText = trimmed;
      _pendingRamblerTimestamp = DateTime.now().millisecondsSinceEpoch / 1000.0;
      if (_clipboardHistoryEnabled) {
        final updated = [trimmed, ..._clipboardItems.where((e) => e != trimmed)];
        _clipboardItems = updated.length > 100 ? updated.sublist(0, 100) : updated;
      }
    });
    unawaited(NativeBridge.copyToClipboard(trimmed));
  }

  String? consumePendingRamblerText() {
    final trimmed = _pendingRamblerText.trim();
    if (trimmed.isEmpty) return null;
    _commit(() => _pendingRamblerText = '');
    return trimmed;
  }

  void resetAllPreferences() {
    _commit(() {
      _uiStyleMode = UIStyleMode.classic;
      _selectedTheme = KeyboardThemeOption.systemDefault;
      _amoledBlackEnabled = false;
      _selectedIconId = 'default';
      _enabledLanguageCodes = ['en-US', 'bn-BD', 'ko-KR'];
      _activeLanguageCode = 'en-US';
      _numberRowEnabled = true;
      _keyPressPopupEnabled = true;
      _hapticFeedbackEnabled = true;
      _hapticStrength = 0.65;
      _keySoundEnabled = false;
      _oneHandedMode = false;
      _keyboardHeightScale = 1.0;
      _showSuggestionStrip = true;
      _autoCorrectionEnabled = true;
      _autoCapitalizationEnabled = true;
      _doubleSpacePeriodEnabled = true;
      _glideTypingEnabled = true;
      _showGestureTrail = true;
      _clipboardHistoryEnabled = true;
      _clipboardRetentionHours = 24;
      _aiWritingToolsEnabled = true;
      _aiAllKeyboardsEnabled = true;
      _advancedVoiceEnabled = true;
      _roundedKeysEnabled = true;
      _googleSansEnabled = true;
      _undoButtonEnabled = true;
      _frequentEmojisEnabled = false;
      _writingToolsBackend = 'cloud';
      _notifyAppUpdatesAlert = true;
      _notifyBetaApkAlert = true;
      _notifyBetaFeatures = true;
      _betaNewFeaturesSliderEnabled = false;
    });
  }

  @override
  void dispose() {
    _eventSub?.cancel();
    super.dispose();
  }
}
