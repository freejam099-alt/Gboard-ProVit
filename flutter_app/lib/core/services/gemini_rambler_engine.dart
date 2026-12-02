import 'dart:convert';
import 'dart:io';

enum WritingToolStyle {
  tidyUp('tidy_up', 'Tidy Up', '✨ Tidy'),
  proofread('proofread', 'Proofread', '✓ Proofread'),
  friendly('friendly', 'Friendly', '😊 Friendly'),
  casual('casual', 'Casual', '💬 Casual'),
  professional('professional', 'Professional', '💼 Pro'),
  concise('concise', 'Shorten', '✂️ Short'),
  rephrase('rephrase', 'Rewrite', '🪄 Rewrite');

  final String id;
  final String title;
  final String shortBadge;
  const WritingToolStyle(this.id, this.title, this.shortBadge);

  String get geminiInstruction => switch (this) {
        WritingToolStyle.tidyUp =>
          'Clean up spoken filler words, fix punctuation and capitalization, and preserve exact meaning. Return ONLY the rewritten text.',
        WritingToolStyle.proofread =>
          'Fix all spelling, grammar, and punctuation errors while keeping original meaning. Return ONLY the corrected text.',
        WritingToolStyle.friendly =>
          'Rewrite in a warm, friendly, natural tone. Return ONLY the rewritten text.',
        WritingToolStyle.casual =>
          'Rewrite in a relaxed, casual everyday tone. Return ONLY the rewritten text.',
        WritingToolStyle.professional =>
          'Rewrite in a clear, polite, professional tone suitable for work. Return ONLY the rewritten text.',
        WritingToolStyle.concise =>
          'Make this concise and direct without losing key facts. Return ONLY the shortened text.',
        WritingToolStyle.rephrase =>
          'Rephrase cleanly so it reads smoothly while preserving original meaning. Return ONLY the rephrased text.',
      };
}

enum RamblerActionType { insert, replaceDocument, clearLastSentence, clearAll, undoLast }

class RamblerCommandResult {
  final RamblerActionType type;
  final String text;
  const RamblerCommandResult(this.type, [this.text = '']);

  @override
  bool operator ==(Object other) =>
      other is RamblerCommandResult && other.type == type && other.text == text;

  @override
  int get hashCode => Object.hash(type, text);
}

class AiTransformResult {
  final String text;
  final bool usedCloudAi;
  const AiTransformResult(this.text, this.usedCloudAi);
}

/// Exact Dart implementation of Android Gboard Pro v2.2.1 (Beta 3)
/// Gemini Rambler conversational voice cleanup + AI Writing Tools engine.
abstract final class GeminiRamblerEngine {
  static final List<RegExp> _fillerPatterns = [
    RegExp(r'\b(?:um+|uh+|ah+|er+|erm+|hmm+|uh-huh)\b[,\.]*', caseSensitive: false),
    RegExp(r'\byou know\b[,\.]*', caseSensitive: false),
    RegExp(r'\bi mean\b[,\.]*(?=\s+(?:we|i|it|they|you|that|the|this|my)\b)', caseSensitive: false),
    RegExp(r'\b(?:sort of|kind of)\b', caseSensitive: false),
  ];

  static final List<(RegExp, String)> _quickFixes = [
    (RegExp(r'\bi\b'), 'I'),
    (RegExp(r'\bim\b', caseSensitive: false), "I'm"),
    (RegExp(r"\bi'm\b", caseSensitive: false), "I'm"),
    (RegExp(r'\bive\b', caseSensitive: false), "I've"),
    (RegExp(r'\bid\b', caseSensitive: false), "I'd"),
    (RegExp(r'\bill\b', caseSensitive: false), "I'll"),
    (RegExp(r'\bdont\b', caseSensitive: false), "don't"),
    (RegExp(r'\bcant\b', caseSensitive: false), "can't"),
    (RegExp(r'\bwont\b', caseSensitive: false), "won't"),
    (RegExp(r'\bdidnt\b', caseSensitive: false), "didn't"),
    (RegExp(r'\bdoesnt\b', caseSensitive: false), "doesn't"),
    (RegExp(r'\bisnt\b', caseSensitive: false), "isn't"),
    (RegExp(r'\barent\b', caseSensitive: false), "aren't"),
    (RegExp(r'\byoure\b', caseSensitive: false), "you're"),
    (RegExp(r'\bthats\b', caseSensitive: false), "that's"),
    (RegExp(r'\btheres\b', caseSensitive: false), "there's"),
    (RegExp(r'\bteh\b', caseSensitive: false), 'the'),
    (RegExp(r'\brecieve\b', caseSensitive: false), 'receive'),
    (RegExp(r'\bseperate\b', caseSensitive: false), 'separate'),
    (RegExp(r'\bdefinately\b', caseSensitive: false), 'definitely'),
    (RegExp(r'\boccured\b', caseSensitive: false), 'occurred'),
    (RegExp(r'\buntill\b', caseSensitive: false), 'until'),
    (RegExp(r'\btommorow\b', caseSensitive: false), 'tomorrow'),
    (RegExp(r'\bbeacuse\b', caseSensitive: false), 'because'),
    (RegExp(r'\bwich\b', caseSensitive: false), 'which'),
  ];

  static RamblerCommandResult resolveVoiceAction(String raw, {String existingContext = ''}) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return const RamblerCommandResult(RamblerActionType.insert, '');
    final lower = trimmed.toLowerCase();

    if (lower == 'undo' || lower == 'undo that' || lower == 'revert') {
      return const RamblerCommandResult(RamblerActionType.undoLast);
    }
    if (lower == 'clear' || lower == 'clear all' || lower == 'erase all') {
      return const RamblerCommandResult(RamblerActionType.clearAll);
    }
    if (lower == 'delete that' || lower == 'scratch that' || lower == 'erase that' || lower == 'remove that') {
      return const RamblerCommandResult(RamblerActionType.clearLastSentence);
    }

    if (existingContext.trim().isNotEmpty) {
      final edited = _applyContextVoiceEdit(trimmed, existingContext);
      if (edited != null) {
        return RamblerCommandResult(RamblerActionType.replaceDocument, edited);
      }
    }
    return RamblerCommandResult(RamblerActionType.insert, processVoiceTranscript(trimmed));
  }

  static String? _applyContextVoiceEdit(String command, String existingContext) {
    final lower = command.trim().toLowerCase();
    final replaceRegex = RegExp(r'^(?:replace|change)\s+(.+?)\s+(?:with|to)\s+(.+)$', caseSensitive: false);
    final match = replaceRegex.firstMatch(command);
    if (match != null) {
      final target = match.group(1)?.trim() ?? '';
      final rep = match.group(2)?.trim() ?? '';
      if (target.isNotEmpty) {
        final edited = existingContext.replaceAll(RegExp(RegExp.escape(target), caseSensitive: false), rep);
        if (edited != existingContext) return edited;
      }
    }

    if (lower.startsWith('make it all caps') || lower.startsWith('uppercase') || lower == 'all caps') {
      return existingContext.toUpperCase();
    }
    if (lower.startsWith('make it lowercase') || lower.startsWith('lowercase')) {
      return existingContext.toLowerCase();
    }
    if (lower.contains('make it sound friendly') || lower == 'make it friendly') {
      return transform(existingContext, WritingToolStyle.friendly);
    }
    if (lower.contains('make it casual') || lower == 'make it sound casual') {
      return transform(existingContext, WritingToolStyle.casual);
    }
    if (lower.contains('make it professional') || lower == 'make it sound professional') {
      return transform(existingContext, WritingToolStyle.professional);
    }
    if (lower.contains('make it shorter') || lower == 'make it concise' || lower == 'shorten it') {
      return transform(existingContext, WritingToolStyle.concise);
    }
    if (lower.startsWith('fix grammar') || lower.startsWith('proofread') || lower.startsWith('fix spelling')) {
      return transform(existingContext, WritingToolStyle.proofread);
    }
    if (lower.startsWith('rewrite') || lower.startsWith('rephrase')) {
      return transform(existingContext, WritingToolStyle.rephrase);
    }
    return null;
  }

  static String processVoiceTranscript(String raw) {
    var text = raw.trim();
    if (text.isEmpty) return '';

    text = _resolveMidSentenceCorrections(text);

    var applyFriendly = false;
    var applyCasual = false;
    var applyProfessional = false;
    var applyEmoji = false;
    var applyConcise = false;
    var applyAllCaps = false;

    final directives = <(String, void Function())>[
      ('make it sound friendly', () => applyFriendly = true),
      ('make it friendly', () => applyFriendly = true),
      ('make it sound casual', () => applyCasual = true),
      ('make it casual', () => applyCasual = true),
      ('make it sound professional', () => applyProfessional = true),
      ('make it professional', () => applyProfessional = true),
      ('add some happy emoji', () => applyEmoji = true),
      ('add happy emoji', () => applyEmoji = true),
      ('add a happy emoji', () => applyEmoji = true),
      ('make it shorter', () => applyConcise = true),
      ('make it short', () => applyConcise = true),
      ('make it all caps', () => applyAllCaps = true),
    ];

    for (final (phrase, action) in directives) {
      final reg = RegExp(RegExp.escape(phrase), caseSensitive: false);
      if (reg.hasMatch(text)) {
        action();
        text = text.replaceAll(reg, '');
      }
    }

    text = transform(text, WritingToolStyle.tidyUp);
    if (applyConcise) text = transform(text, WritingToolStyle.concise);
    if (applyProfessional) {
      text = transform(text, WritingToolStyle.professional);
    } else if (applyFriendly) {
      text = transform(text, WritingToolStyle.friendly);
    } else if (applyCasual) {
      text = transform(text, WritingToolStyle.casual);
    }
    if (applyAllCaps) text = text.toUpperCase();
    if (applyEmoji && !text.contains('😊')) {
      text = '$text 😊';
    }
    return text;
  }

  static String _resolveMidSentenceCorrections(String input) {
    final correctionRegex = RegExp(
      r'\b(\w+(?:\s+\w+)?)[,\s]+(?:actually\s+make\s+it|make\s+that|wait\s+no|i\s+mean)\s+(\w+(?:\s+\w+)?)',
      caseSensitive: false,
    );
    return input.replaceAllMapped(correctionRegex, (m) => m.group(2) ?? '');
  }

  static String transform(String input, WritingToolStyle style) {
    var text = input.trim();
    if (text.isEmpty) return '';

    switch (style) {
      case WritingToolStyle.tidyUp:
        for (final pat in _fillerPatterns) {
          text = text.replaceAll(pat, '');
        }
        text = _collapseDuplicateWords(text);
        text = _normalizeSpacingAndCaps(text);
        return _ensureTerminalPunctuation(text);

      case WritingToolStyle.proofread:
        for (final pat in _fillerPatterns) {
          text = text.replaceAll(pat, '');
        }
        text = _collapseDuplicateWords(text);
        for (final (pat, rep) in _quickFixes) {
          text = text.replaceAll(pat, rep);
        }
        text = _normalizeSpacingAndCaps(text);
        return _ensureTerminalPunctuation(text);

      case WritingToolStyle.friendly:
        var base = transform(text, WritingToolStyle.proofread);
        base = base.replaceAll(RegExp(r'\bHello\b'), 'Hey');
        if (base.endsWith('.')) {
          base = '${base.substring(0, base.length - 1)}!';
        }
        if (!base.contains('😊') && !base.contains('✨')) {
          base = '$base 😊';
        }
        return base;

      case WritingToolStyle.casual:
        var base = transform(text, WritingToolStyle.proofread);
        final pairs = <(RegExp, String)>[
          (RegExp(r'\bHello\b', caseSensitive: false), 'Hey'),
          (RegExp(r'\bThank you\b', caseSensitive: false), 'Thanks'),
          (RegExp(r'\bgoing to\b', caseSensitive: false), 'gonna'),
          (RegExp(r'\bwant to\b', caseSensitive: false), 'wanna'),
          (RegExp(r'\bPlease\b', caseSensitive: false), 'pls'),
        ];
        for (final (pat, rep) in pairs) {
          base = base.replaceAll(pat, rep);
        }
        return _ensureTerminalPunctuation(_normalizeSpacingAndCaps(base));

      case WritingToolStyle.professional:
        var base = transform(text, WritingToolStyle.proofread);
        final formal = <(RegExp, String)>[
          (RegExp(r'\bhey\b', caseSensitive: false), 'Hello'),
          (RegExp(r'\bhi\b', caseSensitive: false), 'Hello'),
          (RegExp(r'\byo\b', caseSensitive: false), 'Hello'),
          (RegExp(r'\bthanks\b', caseSensitive: false), 'Thank you'),
          (RegExp(r'\bthx\b', caseSensitive: false), 'Thank you'),
          (RegExp(r'\bgonna\b', caseSensitive: false), 'going to'),
          (RegExp(r'\bwanna\b', caseSensitive: false), 'want to'),
          (RegExp(r'\bgotta\b', caseSensitive: false), 'have to'),
          (RegExp(r'\bpls\b', caseSensitive: false), 'please'),
          (RegExp(r'\bbro\b', caseSensitive: false), 'colleague'),
          (RegExp(r'\bASAP\b', caseSensitive: false), 'as soon as possible'),
        ];
        for (final (pat, rep) in formal) {
          base = base.replaceAll(pat, rep);
        }
        base = base.replaceAll('😊', '').replaceAll('!', '.');
        return _ensureTerminalPunctuation(_normalizeSpacingAndCaps(base));

      case WritingToolStyle.concise:
        var base = transform(text, WritingToolStyle.tidyUp);
        final fluff = <(RegExp, String)>[
          (RegExp(r'\bi just wanted to say that\b', caseSensitive: false), ''),
          (RegExp(r'\bi just wanted to\b', caseSensitive: false), ''),
          (RegExp(r'\bjust wanted to check in and\b', caseSensitive: false), ''),
          (RegExp(r'\bbasically\b[,\s]*', caseSensitive: false), ''),
          (RegExp(r'\bactually\b[,\s]*', caseSensitive: false), ''),
          (RegExp(r'\breally\b\s+', caseSensitive: false), ''),
          (RegExp(r'\bvery\b\s+', caseSensitive: false), ''),
          (RegExp(r'\bin order to\b', caseSensitive: false), 'to'),
          (RegExp(r'\bat this point in time\b', caseSensitive: false), 'now'),
          (RegExp(r'\bdue to the fact that\b', caseSensitive: false), 'because'),
        ];
        for (final (pat, rep) in fluff) {
          base = base.replaceAll(pat, rep);
        }
        return _ensureTerminalPunctuation(_normalizeSpacingAndCaps(base));

      case WritingToolStyle.rephrase:
        var base = transform(text, WritingToolStyle.proofread);
        base = base
            .replaceAll(RegExp(r'\bI think that\b', caseSensitive: false), 'In my view,')
            .replaceAll(RegExp(r'\bCan you please\b', caseSensitive: false), 'Could you kindly');
        return _ensureTerminalPunctuation(_normalizeSpacingAndCaps(base));
    }
  }

  static Future<AiTransformResult> transformAsync(
    String input,
    WritingToolStyle style, {
    required String apiKey,
    required String backend,
  }) async {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return const AiTransformResult('', false);
    final key = apiKey.trim();
    if (backend != 'cloud' || key.isEmpty) {
      return AiTransformResult(transform(trimmed, style), false);
    }

    final prompt = '${style.geminiInstruction}\n\nInput text:\n$trimmed';
    final cloud = await _callGemini(prompt, key);
    if (cloud != null) return AiTransformResult(cloud, true);
    return AiTransformResult(transform(trimmed, style), false);
  }

  static Future<AiTransformResult> processVoiceWithAI(
    String transcript, {
    String existingContext = '',
    required String apiKey,
    required String backend,
  }) async {
    final local = processVoiceTranscript(transcript);
    final key = apiKey.trim();
    if (backend != 'cloud' || key.isEmpty || transcript.trim().isEmpty) {
      return AiTransformResult(local, false);
    }
    final prompt = '''
You are Gemini Rambler voice dictation cleaner.
Clean up speech fillers (um, uh, ah), resolve mid-sentence self-corrections (e.g. "at 4, actually make it 5" -> "at 5"), fix punctuation and spelling, and execute any trailing style instruction (like "make it friendly" or "make it shorter"). Return ONLY the final text with no quotes or explanation.

Context before cursor: $existingContext
Spoken transcript: $transcript
''';
    final cloud = await _callGemini(prompt, key);
    if (cloud != null) return AiTransformResult(cloud, true);
    return AiTransformResult(local, false);
  }

  static Future<String?> _callGemini(String prompt, String apiKey) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${Uri.encodeQueryComponent(apiKey)}',
      );
      final req = await client.postUrl(uri);
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt}
            ]
          }
        ],
        'generationConfig': {'temperature': 0.25, 'maxOutputTokens': 512},
      }));
      final resp = await req.close().timeout(const Duration(seconds: 10));
      if (resp.statusCode < 200 || resp.statusCode >= 300) return null;
      final body = await resp.transform(utf8.decoder).join();
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) return null;
      final candidates = decoded['candidates'];
      if (candidates is! List || candidates.isEmpty) return null;
      final content = (candidates.first as Map)['content'] as Map?;
      final parts = content?['parts'] as List?;
      final text = (parts?.firstOrNull as Map?)?['text'] as String?;
      final cleaned = text?.trim() ?? '';
      return cleaned.isEmpty ? null : cleaned;
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  static String _collapseDuplicateWords(String text) {
    return text.replaceAllMapped(
      RegExp(r'\b([A-Za-z]+)\s+\1\b', caseSensitive: false),
      (m) => m.group(1) ?? '',
    );
  }

  static String _normalizeSpacingAndCaps(String text) {
    var cleaned = text
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(' ,', ',')
        .replaceAll(' .', '.')
        .replaceAll(' !', '!')
        .replaceAll(' ?', '?')
        .trim();
    while (cleaned.startsWith(',') || cleaned.startsWith(' ')) {
      cleaned = cleaned.substring(1).trimLeft();
    }
    if (cleaned.isEmpty) return '';
    return cleaned[0].toUpperCase() + cleaned.substring(1);
  }

  static String _ensureTerminalPunctuation(String text) {
    final t = text.trim();
    if (t.isEmpty) return '';
    const okEndings = ['.', '!', '?', '😊', '✨'];
    if (okEndings.any(t.endsWith)) return t;
    return '$t.';
  }
}
