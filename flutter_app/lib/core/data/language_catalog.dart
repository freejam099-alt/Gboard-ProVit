class KeyboardLanguageItem {
  final String code;
  final String displayName;
  final String layoutLabel;
  final List<List<String>> rows;

  const KeyboardLanguageItem({
    required this.code,
    required this.displayName,
    required this.layoutLabel,
    required this.rows,
  });
}

abstract final class LanguageCatalog {
  static const List<KeyboardLanguageItem> allLanguages = [
    KeyboardLanguageItem(
      code: 'en-US',
      displayName: 'English (US)',
      layoutLabel: 'English (US)',
      rows: [
        ['q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p'],
        ['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l'],
        ['z', 'x', 'c', 'v', 'b', 'n', 'm'],
      ],
    ),
    KeyboardLanguageItem(
      code: 'bn-BD',
      displayName: 'বাংলা (বাংলাদেশ)',
      layoutLabel: 'বাংলা (অভ্র)',
      rows: [
        ['দ', 'ূ', 'ী', 'র', 'ট', 'এ', 'ু', 'ি', 'ও', 'প'],
        ['আ', 'স', 'ড', 'ত', 'গ', 'হ', 'জ', 'ক', 'ল'],
        ['য', 'শ', 'চ', 'ভ', 'ব', 'ন', 'ম'],
      ],
    ),
    KeyboardLanguageItem(
      code: 'ko-KR',
      displayName: '한국어',
      layoutLabel: '한국어 (두벌식)',
      rows: [
        ['ㅂ', 'ㅈ', 'ㄷ', 'ㄱ', 'ㅅ', 'ㅛ', 'ㅕ', 'ㅑ', 'ㅐ', 'ㅔ'],
        ['ㅁ', 'ㄴ', 'ㅇ', 'ㄹ', 'ㅎ', 'ㅗ', 'ㅓ', 'ㅏ', 'ㅣ'],
        ['ㅋ', 'ㅌ', 'ㅊ', 'ㅍ', 'ㅠ', 'ㅜ', 'ㅡ'],
      ],
    ),
    KeyboardLanguageItem(
      code: 'ar',
      displayName: 'العربية',
      layoutLabel: 'العربية',
      rows: [
        ['ض', 'ص', 'ث', 'ق', 'ف', 'غ', 'ع', 'ه', 'خ', 'ح'],
        ['ش', 'س', 'ي', 'ب', 'ل', 'ا', 'ت', 'ن', 'م'],
        ['ئ', 'ء', 'ؤ', 'ر', 'ى', 'ة', 'و'],
      ],
    ),
    KeyboardLanguageItem(
      code: 'es-ES',
      displayName: 'Español',
      layoutLabel: 'Español',
      rows: [
        ['q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p'],
        ['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l', 'ñ'],
        ['z', 'x', 'c', 'v', 'b', 'n', 'm'],
      ],
    ),
    KeyboardLanguageItem(
      code: 'fr-FR',
      displayName: 'Français',
      layoutLabel: 'Français',
      rows: [
        ['a', 'z', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p'],
        ['q', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l', 'm'],
        ['w', 'x', 'c', 'v', 'b', 'n'],
      ],
    ),
    KeyboardLanguageItem(
      code: 'de-DE',
      displayName: 'Deutsch',
      layoutLabel: 'Deutsch',
      rows: [
        ['q', 'w', 'e', 'r', 't', 'z', 'u', 'i', 'o', 'p'],
        ['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l'],
        ['y', 'x', 'c', 'v', 'b', 'n', 'm'],
      ],
    ),
    KeyboardLanguageItem(
      code: 'ja-JP',
      displayName: '日本語 (Romaji)',
      layoutLabel: '日本語',
      rows: [
        ['q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p'],
        ['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l'],
        ['z', 'x', 'c', 'v', 'b', 'n', 'm'],
      ],
    ),
    KeyboardLanguageItem(
      code: 'hi-IN',
      displayName: 'हिन्दी (Hindi)',
      layoutLabel: 'हिन्दी',
      rows: [
        ['ौ', 'ै', 'ा', 'ी', 'ू', 'ब', 'ह', 'ग', 'द', 'ज'],
        ['ो', 'े', '्', 'ि', 'ु', 'प', 'र', 'क', 'त'],
        ['च', 'ट', 'म', 'न', 'व', 'ल', 'स'],
      ],
    ),
  ];

  static KeyboardLanguageItem itemFor(String code) {
    return allLanguages.firstWhere(
      (e) => e.code == code,
      orElse: () => allLanguages.first,
    );
  }

  static const List<String> numberRow = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'];

  static const List<List<String>> symbolRows = [
    ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'],
    ['@', '#', '\$', '_', '&', '-', '+', '(', ')', '/'],
    ['*', '"', "'", ':', ';', '!', '?'],
  ];

  static const List<String> emojiGrid = [
    '😀', '😂', '🥹', '😍', '🤩', '😎', '🥳', '😭',
    '👍', '❤️', '🔥', '✨', '🚀', '🎉', '🙏', '💯',
    '🤝', '👏', '🤯', '🤔', '🙌', '💡', '☕', '🌟',
    '📱', '⌨️', '💬', '🎧', '🧠', '💎', '🇧🇩', '🇺🇸',
  ];

  static const List<String> _words = [
    'the', 'this', 'that', 'thank', 'thanks', 'there', 'their', 'they',
    'hello', 'help', 'here', 'happy', 'have', 'good', 'great', 'gboard',
    'going', 'goodness', 'galaxy', 'iphone', 'ipad', 'ios', 'flutter',
    'liquid', 'glass', 'rambler', 'gemini', 'keyboard', 'amoled', 'black',
    'pro', 'please', 'perfect', 'pixel', 'theme', 'today', 'tomorrow',
    'thanksgiving', 'awesome', 'always', 'about', 'app', 'apple', 'and',
    'are', 'welcome', 'what', 'when', 'where', 'with', 'work', 'would',
    'you', 'your', 'yes', 'yesterday', 'cool', 'clean', 'clipboard',
    'bangladesh', 'bengali', 'korea', 'korean', 'love', 'like', 'live',
  ];

  static List<String> suggestionsFor(String prefix) {
    final lower = prefix.trim().toLowerCase();
    if (lower.isEmpty) {
      return const ['Gboard', 'I', 'Thanks'];
    }
    final matches = _words.where((w) => w.startsWith(lower)).take(3).toList();
    if (matches.isEmpty) return const ['I', 'The', 'Yes'];
    return matches;
  }

  static String? matchGlideWord(List<String> swipedKeys) {
    if (swipedKeys.length < 2) return null;
    final first = swipedKeys.first.toLowerCase();
    final last = swipedKeys.last.toLowerCase();
    final seq = swipedKeys.map((e) => e.toLowerCase()).join();
    for (final word in _words) {
      if (word.startsWith(first) && word.endsWith(last) && (word.length - seq.length).abs() <= 4) {
        return word;
      }
    }
    return _words.firstWhere((w) => w.startsWith(first), orElse: () => '');
  }
}
