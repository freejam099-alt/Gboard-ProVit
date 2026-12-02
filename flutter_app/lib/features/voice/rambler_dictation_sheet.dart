import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/data/language_catalog.dart';
import '../../core/services/gemini_rambler_engine.dart';
import '../../core/services/native_bridge.dart';
import '../../core/services/settings_store.dart';
import '../../core/theme/gboard_palette.dart';
import '../../core/theme/liquid_glass_widgets.dart';

Future<void> showRamblerDictationSheet({
  required BuildContext context,
  required GboardSettingsStore store,
  required GboardPalette palette,
  bool autoStart = true,
  ValueChanged<String>? onInsert,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => FractionallySizedBox(
      heightFactor: 0.90,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        child: RamblerDictationSheet(
          store: store,
          palette: palette,
          autoStart: autoStart,
          onInsert: onInsert,
        ),
      ),
    ),
  );
}

class RamblerDictationSheet extends StatefulWidget {
  final GboardSettingsStore store;
  final GboardPalette palette;
  final bool autoStart;
  final ValueChanged<String>? onInsert;

  const RamblerDictationSheet({
    super.key,
    required this.store,
    required this.palette,
    this.autoStart = true,
    this.onInsert,
  });

  @override
  State<RamblerDictationSheet> createState() => _RamblerDictationSheetState();
}

class _RamblerDictationSheetState extends State<RamblerDictationSheet> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _undoHistory = [];
  StreamSubscription<Map<dynamic, dynamic>>? _sub;

  bool _isListening = false;
  bool _isProcessingAi = false;
  bool _hasCloudKey = false;
  double _audioLevel = 0;
  String _rawTranscript = '';
  String _statusMessage = 'Tap the mic and just speak naturally...';

  @override
  void initState() {
    super.initState();
    _checkCloudKey();
    _sub = NativeBridge.events.listen(_handleNativeEvent);
    if (widget.autoStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _startListening());
    }
  }

  Future<void> _checkCloudKey() async {
    final key = await NativeBridge.loadGeminiApiKey();
    if (!mounted) return;
    setState(() {
      _hasCloudKey = key.trim().isNotEmpty && widget.store.writingToolsBackend == 'cloud';
    });
  }

  void _handleNativeEvent(Map<dynamic, dynamic> event) {
    if (!mounted) return;
    switch (event['type']) {
      case 'speech_state':
        final active = event['listening'] as bool? ?? false;
        setState(() {
          _isListening = active;
          if (!active && _controller.text.trim().isNotEmpty && !_isProcessingAi) {
            _statusMessage = 'Tap ✓ to save and paste directly from Gboard Pro.';
          }
          if (!active) _audioLevel = 0;
        });
      case 'speech_audio':
        final lvl = (event['level'] as num?)?.toDouble() ?? 0;
        setState(() => _audioLevel = lvl);
      case 'speech_partial':
        final spoken = event['text'] as String? ?? '';
        _rawTranscript = spoken;
        final action = GeminiRamblerEngine.resolveVoiceAction(spoken);
        setState(() {
          switch (action.type) {
            case RamblerActionType.undoLast:
              _undo();
            case RamblerActionType.clearAll:
            case RamblerActionType.clearLastSentence:
              _pushUndo();
              _controller.text = '';
            case RamblerActionType.replaceDocument:
            case RamblerActionType.insert:
              _controller.text = action.text;
          }
        });
      case 'speech_error':
        final msg = event['message'] as String? ?? 'Speech error';
        setState(() {
          _isListening = false;
          _audioLevel = 0;
          if (_controller.text.trim().isEmpty) {
            _statusMessage = msg;
          }
        });
    }
  }

  Future<void> _startListening() async {
    setState(() {
      _isListening = true;
      _statusMessage = 'Listening via Gemini Rambler (${widget.store.activeLanguageCode})...';
    });
    await NativeBridge.startSpeechRecognition(widget.store.activeLanguageCode);
  }

  Future<void> _stopListening() async {
    await NativeBridge.stopSpeechRecognition();
    if (!mounted) return;
    setState(() {
      _isListening = false;
      _audioLevel = 0;
      if (_controller.text.trim().isNotEmpty) {
        _statusMessage = 'Tap ✓ to save and paste directly from Gboard Pro.';
      }
    });
  }

  void _pushUndo() {
    final cur = _controller.text;
    if (cur.isNotEmpty && (_undoHistory.isEmpty || _undoHistory.last != cur)) {
      _undoHistory.add(cur);
    }
  }

  void _undo() {
    if (_undoHistory.isEmpty) return;
    setState(() {
      _controller.text = _undoHistory.removeLast();
      _statusMessage = 'Reverted previous edit.';
    });
  }

  Future<void> _applyStyle(WritingToolStyle style) async {
    final source = _controller.text.trim().isEmpty ? _rawTranscript : _controller.text.trim();
    if (source.isEmpty) {
      setState(() => _statusMessage = 'Speak or type some text first, then tap an AI Writing Tool.');
      return;
    }
    _pushUndo();
    final key = await NativeBridge.loadGeminiApiKey();
    final backend = widget.store.writingToolsBackend;
    if (backend == 'cloud' && key.trim().isNotEmpty) {
      setState(() {
        _isProcessingAi = true;
        _statusMessage = 'Refining with Gemini AI (${style.title})...';
      });
      final res = await GeminiRamblerEngine.transformAsync(source, style, apiKey: key, backend: backend);
      if (!mounted) return;
      setState(() {
        _controller.text = res.text;
        _isProcessingAi = false;
        _statusMessage = res.usedCloudAi
            ? 'Refined with Gemini Cloud AI (${style.title}).'
            : 'Refined cleanly offline (${style.title}).';
      });
    } else {
      setState(() {
        _controller.text = GeminiRamblerEngine.transform(source, style);
        _statusMessage = 'Applied ${style.title}!';
      });
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    unawaited(NativeBridge.stopSpeechRecognition());
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final langName = LanguageCatalog.itemFor(widget.store.activeLanguageCode).displayName;

    return Scaffold(
      backgroundColor: p.windowBackground,
      appBar: AppBar(
        backgroundColor: p.windowBackground,
        foregroundColor: p.textPrimary,
        elevation: 0,
        leading: TextButton(
          onPressed: () {
            unawaited(_stopListening());
            Navigator.of(context).pop();
          },
          child: Text('Close', style: TextStyle(color: p.accent, fontWeight: FontWeight.w600)),
        ),
        leadingWidth: 74,
        title: Text(
          'Gemini Rambler',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.textPrimary),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              children: [
                const SizedBox(height: 10),
                SizedBox(
                  height: 124,
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      width: _isListening ? 94 + _audioLevel * 28 : 94,
                      height: _isListening ? 94 + _audioLevel * 28 : 94,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: p.accent.withValues(alpha: _isListening ? 0.18 + _audioLevel * 0.24 : 0.12),
                      ),
                      child: Center(
                        child: GestureDetector(
                          onTap: _isListening ? _stopListening : _startListening,
                          child: Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: p.accent,
                              boxShadow: [
                                BoxShadow(
                                  color: p.accent.withValues(alpha: 0.42),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Icon(
                              _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                              size: 30,
                              color: p.ctaForeground,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  'Just speak naturally',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: p.textPrimary),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: p.accentContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _hasCloudKey ? 'Gemini Cloud AI Active' : 'On-Device Rambler Engine',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: p.onAccentContainer),
                      ),
                    ),
                    if (_isProcessingAi) ...[
                      const SizedBox(width: 8),
                      const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    _statusMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13.5, color: p.textSecondary),
                  ),
                ),
                const SizedBox(height: 18),
                GboardCardGroup(
                  palette: p,
                  title: 'GEMINI RAMBLER OUTPUT',
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _controller,
                        minLines: 3,
                        maxLines: 7,
                        style: TextStyle(fontSize: 16, color: p.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Spoken text appears here (or type to test AI Writing Tools)...',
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
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            if (_undoHistory.isNotEmpty && widget.store.undoButtonEnabled)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ActionChip(
                                  label: Text('↶ Undo', style: TextStyle(color: p.ctaForeground, fontWeight: FontWeight.w700)),
                                  backgroundColor: p.accent,
                                  side: BorderSide.none,
                                  onPressed: _undo,
                                ),
                              ),
                            for (final style in WritingToolStyle.values)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ActionChip(
                                  label: Text(
                                    style.shortBadge,
                                    style: TextStyle(color: p.accent, fontWeight: FontWeight.w600),
                                  ),
                                  backgroundColor: p.surfaceAlt,
                                  side: BorderSide(color: p.surfaceStroke),
                                  onPressed: () => _applyStyle(style),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GboardCardGroup(
                  palette: p,
                  title: 'RAMBLER CAPABILITIES',
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      _capRow(p, Icons.auto_awesome_rounded, 'Tidy up automatically',
                          "Removes pauses, 'ums', 'ahs', and stutters"),
                      Divider(color: p.textSecondary.withValues(alpha: 0.2), height: 18),
                      _capRow(p, Icons.sync_rounded, 'Mid-sentence correction',
                          "Say 'meet at 4, actually make it 5' and Rambler updates it"),
                      Divider(color: p.textSecondary.withValues(alpha: 0.2), height: 18),
                      _capRow(p, Icons.edit_note_rounded, 'Edit in your own words',
                          "Say 'make it sound friendly' or 'add happy emoji'"),
                      Divider(color: p.textSecondary.withValues(alpha: 0.2), height: 18),
                      _capRow(p, Icons.language_rounded, 'Multilingual support',
                          'Matches your active keyboard language ($langName)'),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GboardPillButton(
                    title: widget.onInsert != null ? 'Insert Text ✓' : 'Save for Keyboard & Copy ✓',
                    palette: p,
                    onPressed: () async {
                      await _stopListening();
                      final text = _controller.text.trim();
                      if (text.isNotEmpty) {
                        if (widget.onInsert != null) {
                          widget.onInsert!(text);
                        } else {
                          widget.store.savePendingRamblerText(text);
                        }
                      }
                      if (context.mounted) Navigator.of(context).pop();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _capRow(GboardPalette p, IconData icon, String title, String subtitle) {
    return Row(
      children: [
        WaterDropOrbIcon(icon: icon, palette: p, size: 36),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: p.textPrimary)),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(fontSize: 12.5, color: p.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }
}
