import 'package:flutter/material.dart';
import '../../core/services/gemini_rambler_engine.dart';
import '../../core/services/native_bridge.dart';
import '../../core/services/settings_store.dart';
import '../../core/theme/gboard_palette.dart';
import '../../core/theme/liquid_glass_widgets.dart';
import '../voice/rambler_dictation_sheet.dart';
import 'flutter_keyboard_widget.dart';

class LiveKeyboardSandboxPage extends StatefulWidget {
  final GboardSettingsStore store;
  final GboardPalette palette;

  const LiveKeyboardSandboxPage({
    super.key,
    required this.store,
    required this.palette,
  });

  @override
  State<LiveKeyboardSandboxPage> createState() => _LiveKeyboardSandboxPageState();
}

class _LiveKeyboardSandboxPageState extends State<LiveKeyboardSandboxPage> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _undoHistory = [];
  String _statusBanner = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _insertText(String text) {
    setState(() {
      _controller.text = '${_controller.text}$text';
      _statusBanner = '';
    });
  }

  void _backspace() {
    final t = _controller.text;
    if (t.isEmpty) return;
    setState(() {
      _controller.text = t.substring(0, t.length - 1);
    });
  }

  Future<void> _applyWritingTool(WritingToolStyle style) async {
    if (!widget.store.aiWritingToolsEnabled) {
      setState(() => _statusBanner = 'Enable AI Writing Tools in Pro > Advanced Settings.');
      return;
    }
    final cur = _controller.text.trim();
    if (cur.isEmpty) {
      setState(() => _statusBanner = 'Type a sentence above first, or tap the Mic orb to speak!');
      return;
    }
    _undoHistory.add(_controller.text);
    final key = await NativeBridge.loadGeminiApiKey();
    final backend = widget.store.writingToolsBackend;
    if (backend == 'cloud' && key.trim().isNotEmpty) {
      setState(() => _statusBanner = 'Applying ${style.title} with Gemini AI...');
      final res = await GeminiRamblerEngine.transformAsync(cur, style, apiKey: key, backend: backend);
      if (!mounted) return;
      setState(() {
        _controller.text = res.text;
        _statusBanner = res.usedCloudAi ? '✓ ${style.title} (Gemini Cloud)' : '✓ ${style.title} (On-Device)';
      });
    } else {
      setState(() {
        _controller.text = GeminiRamblerEngine.transform(cur, style);
        _statusBanner = '✓ Applied ${style.title}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return GboardPageShell(
      title: 'Live Keyboard',
      palette: p,
      maxWidth: 760,
      child: Column(
        children: [
          const SizedBox(height: 10),
          GboardCardGroup(
            palette: p,
            title: 'LIVE IPHONE / IPAD KEYBOARD SANDBOX',
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _controller,
                  minLines: 3,
                  maxLines: 6,
                  style: TextStyle(fontSize: 16, color: p.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Tap here or use the interactive keyboard below...',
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
                if (_statusBanner.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    _statusBanner,
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: p.accent),
                  ),
                ],
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
            child: FlutterKeyboardWidget(
              palette: p,
              store: widget.store,
              onInsertText: _insertText,
              onBackspace: _backspace,
              canUndo: widget.store.undoButtonEnabled && _undoHistory.isNotEmpty,
              onUndo: () {
                if (_undoHistory.isEmpty) return;
                setState(() {
                  _controller.text = _undoHistory.removeLast();
                  _statusBanner = 'Undid last AI rewrite.';
                });
              },
              onOpenRambler: () {
                showRamblerDictationSheet(
                  context: context,
                  store: widget.store,
                  palette: p,
                  onInsert: (dictated) {
                    setState(() {
                      if (_controller.text.isNotEmpty && !_controller.text.endsWith(' ')) {
                        _controller.text = '${_controller.text} $dictated';
                      } else {
                        _controller.text = '${_controller.text}$dictated';
                      }
                    });
                  },
                );
              },
              onApplyWritingTool: _applyWritingTool,
            ),
          ),
        ],
      ),
    );
  }
}
