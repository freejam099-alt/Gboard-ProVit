import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/data/language_catalog.dart';
import '../../core/services/gemini_rambler_engine.dart';
import '../../core/services/settings_store.dart';
import '../../core/theme/gboard_palette.dart';
import '../../core/theme/liquid_glass_widgets.dart';

/// 100% Dart-rendered Interactive 3D Liquid Glass & Classic Material Keyboard Preview
/// mirroring Android Gboard Pro v2.2.1 (Beta 3) across iPhone and iPad proportions.
class FlutterKeyboardWidget extends StatefulWidget {
  final GboardPalette palette;
  final GboardSettingsStore store;
  final ValueChanged<String> onInsertText;
  final VoidCallback onBackspace;
  final bool canUndo;
  final VoidCallback? onUndo;
  final VoidCallback? onOpenRambler;
  final ValueChanged<WritingToolStyle>? onApplyWritingTool;

  const FlutterKeyboardWidget({
    super.key,
    required this.palette,
    required this.store,
    required this.onInsertText,
    required this.onBackspace,
    this.canUndo = false,
    this.onUndo,
    this.onOpenRambler,
    this.onApplyWritingTool,
  });

  @override
  State<FlutterKeyboardWidget> createState() => _FlutterKeyboardWidgetState();
}

enum _PreviewDrawer { letters, symbols, emoji, clipboard }

class _FlutterKeyboardWidgetState extends State<FlutterKeyboardWidget> {
  bool _shifted = false;
  bool _capsLock = false;
  _PreviewDrawer _drawer = _PreviewDrawer.letters;
  bool _showWritingTools = false;
  String _activeWord = '';
  final List<Offset> _glidePoints = [];

  void _haptic() {
    if (widget.store.hapticFeedbackEnabled) {
      HapticFeedback.lightImpact();
    }
  }

  void _tapChar(String ch) {
    _haptic();
    widget.onInsertText(ch);
    if (ch == ' ' || ch == '\n' || ch == '.' || ch == ',') {
      _activeWord = '';
    } else {
      _activeWord += ch;
    }
    if (_shifted && !_capsLock) {
      setState(() => _shifted = false);
    } else {
      setState(() {});
    }
  }

  void _handleBackspace() {
    _haptic();
    widget.onBackspace();
    if (_activeWord.isNotEmpty) {
      _activeWord = _activeWord.substring(0, _activeWord.length - 1);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final store = widget.store;
    final lang = LanguageCatalog.itemFor(store.activeLanguageCode);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWidePad = constraints.maxWidth >= 600;
        final keyHeight = (isWidePad ? 48.0 : 42.0) * store.keyboardHeightScale;
        final spacing = isWidePad ? 7.0 : 5.0;
        final borderRadius = p.isLiquidGlass ? 22.0 : 14.0;
        final fontFamily = store.googleSansEnabled ? 'SF Pro Rounded' : null;

        return Container(
          decoration: BoxDecoration(
            color: p.keyboardBackground,
            borderRadius: BorderRadius.circular(borderRadius),
            border: p.isLiquidGlass ? Border.all(color: p.surfaceStroke, width: 1) : null,
          ),
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (store.showSuggestionStrip) ...[
                _buildTopToolbar(p, store, isWidePad, fontFamily),
                const SizedBox(height: 6),
              ],
              if (_drawer == _PreviewDrawer.emoji)
                _buildEmojiDrawer(p, store, keyHeight)
              else if (_drawer == _PreviewDrawer.clipboard)
                _buildClipboardDrawer(p, store, keyHeight)
              else
                GestureDetector(
                  onPanStart: store.glideTypingEnabled
                      ? (d) => setState(() => _glidePoints
                        ..clear()
                        ..add(d.localPosition))
                      : null,
                  onPanUpdate: store.glideTypingEnabled
                      ? (d) => setState(() => _glidePoints.add(d.localPosition))
                      : null,
                  onPanEnd: store.glideTypingEnabled
                      ? (_) {
                          if (_glidePoints.length >= 6) {
                            final sample = LanguageCatalog.suggestionsFor(_activeWord).first;
                            widget.onInsertText('$sample ');
                          }
                          setState(() => _glidePoints.clear());
                        }
                      : null,
                  child: Stack(
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (store.numberRowEnabled && _drawer == _PreviewDrawer.letters) ...[
                            _buildCharRow(
                              LanguageCatalog.numberRow,
                              p,
                              store,
                              keyHeight,
                              spacing,
                              isFirstLetterRow: false,
                              langCode: lang.code,
                              fontFamily: fontFamily,
                            ),
                            SizedBox(height: spacing),
                          ],
                          ..._buildRows(lang, p, store, keyHeight, spacing, isWidePad, fontFamily),
                          _buildBottomRow(lang, p, store, keyHeight, spacing, isWidePad, fontFamily),
                        ],
                      ),
                      if (store.showGestureTrail && _glidePoints.length >= 2)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: _GlideTrailPainter(_glidePoints, p.accent),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopToolbar(
    GboardPalette p,
    GboardSettingsStore store,
    bool isWidePad,
    String? fontFamily,
  ) {
    final orbSize = isWidePad ? 36.0 : 32.0;
    final suggestions = LanguageCatalog.suggestionsFor(_activeWord);

    return Container(
      height: isWidePad ? 46 : 42,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: p.isLiquidGlass
          ? BoxDecoration(
              color: p.surface.withValues(alpha: p.isDark ? 0.60 : 0.80),
              borderRadius: BorderRadius.circular(23),
              border: Border.all(color: p.surfaceStroke, width: 0.9),
            )
          : null,
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: WaterDropOrbIcon(icon: Icons.g_mobiledata_rounded, palette: p, size: orbSize),
          ),
          const SizedBox(width: 5),
          if (store.aiWritingToolsEnabled)
            GestureDetector(
              onTap: () {
                _haptic();
                setState(() => _showWritingTools = !_showWritingTools);
              },
              child: WaterDropOrbIcon(
                icon: _showWritingTools ? Icons.keyboard_rounded : Icons.auto_awesome_rounded,
                palette: p,
                size: orbSize,
              ),
            ),
          const SizedBox(width: 6),
          Expanded(
            child: _showWritingTools && store.aiWritingToolsEnabled
                ? SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        if (widget.canUndo)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: _toolbarChip(p, '↶ Undo', filled: true, onTap: widget.onUndo),
                          ),
                        for (final style in WritingToolStyle.values)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: _toolbarChip(
                              p,
                              style.shortBadge,
                              onTap: () => widget.onApplyWritingTool?.call(style),
                            ),
                          ),
                      ],
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      if (widget.canUndo)
                        _toolbarChip(p, '↶ Undo', filled: true, onTap: widget.onUndo),
                      for (final word in suggestions.take(widget.canUndo ? 2 : 3))
                        InkWell(
                          onTap: () {
                            _haptic();
                            widget.onInsertText('$word ');
                            setState(() => _activeWord = '');
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            child: Text(
                              word,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                fontFamily: fontFamily,
                                color: p.textPrimary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () {
              _haptic();
              setState(() => _drawer =
                  _drawer == _PreviewDrawer.clipboard ? _PreviewDrawer.letters : _PreviewDrawer.clipboard);
            },
            child: WaterDropOrbIcon(
              icon: _drawer == _PreviewDrawer.clipboard ? Icons.keyboard_rounded : Icons.content_paste_rounded,
              palette: p,
              size: orbSize,
            ),
          ),
          const SizedBox(width: 5),
          GestureDetector(
            onTap: () {
              _haptic();
              setState(() =>
                  _drawer = _drawer == _PreviewDrawer.emoji ? _PreviewDrawer.letters : _PreviewDrawer.emoji);
            },
            child: WaterDropOrbIcon(
              icon: _drawer == _PreviewDrawer.emoji ? Icons.keyboard_rounded : Icons.sentiment_satisfied_alt_rounded,
              palette: p,
              size: orbSize,
            ),
          ),
          const SizedBox(width: 5),
          GestureDetector(
            key: const Key('btn_keyboard_rambler_mic'),
            onTap: () {
              _haptic();
              widget.onOpenRambler?.call();
            },
            child: Container(
              width: orbSize + 2,
              height: orbSize + 2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.accent,
                boxShadow: p.isAmoled
                    ? null
                    : [
                        BoxShadow(
                          color: p.accent.withValues(alpha: 0.35),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: Icon(Icons.mic_rounded, size: 17, color: p.ctaForeground),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toolbarChip(GboardPalette p, String label, {bool filled = false, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: filled ? p.accent : p.surfaceAlt,
          borderRadius: BorderRadius.circular(16),
          border: filled ? null : Border.all(color: p.surfaceStroke),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: filled ? p.ctaForeground : p.accent,
          ),
        ),
      ),
    );
  }

  List<Widget> _buildRows(
    KeyboardLanguageItem lang,
    GboardPalette p,
    GboardSettingsStore store,
    double keyHeight,
    double spacing,
    bool isWidePad,
    String? fontFamily,
  ) {
    final rows = _drawer == _PreviewDrawer.symbols ? LanguageCatalog.symbolRows : lang.rows;
    final out = <Widget>[];
    for (var i = 0; i < rows.length; i++) {
      final row = rows[i];
      final isMiddle = i == 1 && row.length == 9 && _drawer == _PreviewDrawer.letters;
      final isLast = i == rows.length - 1;
      out.add(
        Padding(
          padding: EdgeInsets.only(bottom: spacing),
          child: Row(
            children: [
              if (isMiddle) SizedBox(width: isWidePad ? 28 : 13),
              if (isLast) ...[
                _specialKey(
                  p: p,
                  store: store,
                  width: isWidePad ? 84 : 44,
                  height: keyHeight,
                  title: _drawer == _PreviewDrawer.symbols ? 'ABC' : null,
                  icon: _drawer == _PreviewDrawer.symbols
                      ? null
                      : (_capsLock ? Icons.keyboard_capslock_rounded : Icons.arrow_upward_rounded),
                  onTap: () {
                    _haptic();
                    setState(() {
                      if (_drawer == _PreviewDrawer.symbols) {
                        _drawer = _PreviewDrawer.letters;
                      } else if (!_shifted) {
                        _shifted = true;
                      } else if (!_capsLock) {
                        _capsLock = true;
                      } else {
                        _shifted = false;
                        _capsLock = false;
                      }
                    });
                  },
                ),
                SizedBox(width: spacing),
              ],
              Expanded(
                child: _buildCharRow(
                  row,
                  p,
                  store,
                  keyHeight,
                  spacing,
                  isFirstLetterRow: i == 0 && _drawer == _PreviewDrawer.letters,
                  langCode: lang.code,
                  fontFamily: fontFamily,
                ),
              ),
              if (isMiddle) SizedBox(width: isWidePad ? 28 : 13),
              if (isLast) ...[
                SizedBox(width: spacing),
                _specialKey(
                  p: p,
                  store: store,
                  width: isWidePad ? 84 : 44,
                  height: keyHeight,
                  icon: Icons.backspace_outlined,
                  onTap: _handleBackspace,
                ),
              ],
            ],
          ),
        ),
      );
    }
    return out;
  }

  Widget _buildCharRow(
    List<String> keys,
    GboardPalette p,
    GboardSettingsStore store,
    double keyHeight,
    double spacing, {
    required bool isFirstLetterRow,
    required String langCode,
    required String? fontFamily,
  }) {
    final showHints = isFirstLetterRow && !store.numberRowEnabled && langCode == 'en-US' && keys.length == 10;
    return Row(
      children: [
        for (var i = 0; i < keys.length; i++) ...[
          if (i > 0) SizedBox(width: spacing),
          Expanded(
            child: _KeycapTile(
              palette: p,
              roundedKeys: store.roundedKeysEnabled,
              height: keyHeight,
              onTap: () => _tapChar((_shifted && _drawer == _PreviewDrawer.letters) ? keys[i].toUpperCase() : keys[i]),
              child: Stack(
                children: [
                  Center(
                    child: Text(
                      (_shifted && _drawer == _PreviewDrawer.letters) ? keys[i].toUpperCase() : keys[i],
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w400,
                        fontFamily: fontFamily,
                        color: p.textPrimary,
                      ),
                    ),
                  ),
                  if (showHints)
                    Positioned(
                      top: 2,
                      right: 4,
                      child: Text(
                        LanguageCatalog.numberRow[i],
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: p.textSecondary.withValues(alpha: 0.78),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBottomRow(
    KeyboardLanguageItem lang,
    GboardPalette p,
    GboardSettingsStore store,
    double keyHeight,
    double spacing,
    bool isWidePad,
    String? fontFamily,
  ) {
    return Row(
      children: [
        _specialKey(
          p: p,
          store: store,
          width: isWidePad ? 86 : 48,
          height: keyHeight,
          isCapsule: true,
          title: _drawer == _PreviewDrawer.symbols ? 'ABC' : '?123',
          onTap: () {
            _haptic();
            setState(() => _drawer = _drawer == _PreviewDrawer.symbols ? _PreviewDrawer.letters : _PreviewDrawer.symbols);
          },
        ),
        SizedBox(width: spacing),
        _specialKey(
          p: p,
          store: store,
          width: isWidePad ? 54 : 32,
          height: keyHeight,
          title: ',',
          onTap: () => _tapChar(','),
        ),
        SizedBox(width: spacing),
        _specialKey(
          p: p,
          store: store,
          width: isWidePad ? 54 : 36,
          height: keyHeight,
          icon: Icons.language_rounded,
          onTap: () {
            _haptic();
            store.cycleActiveLanguage();
          },
        ),
        SizedBox(width: spacing),
        Expanded(
          child: _KeycapTile(
            palette: p,
            roundedKeys: store.roundedKeysEnabled,
            isCapsule: true,
            height: keyHeight,
            onTap: () => _tapChar(' '),
            onLongPress: () {
              _haptic();
              store.cycleActiveLanguage();
            },
            child: Center(
              child: Text(
                lang.layoutLabel,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isWidePad ? 14.5 : 13.5,
                  fontWeight: FontWeight.w500,
                  fontFamily: fontFamily,
                  color: p.textSecondary,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: spacing),
        _specialKey(
          p: p,
          store: store,
          width: isWidePad ? 54 : 32,
          height: keyHeight,
          title: '.',
          onTap: () => _tapChar('.'),
        ),
        SizedBox(width: spacing),
        _specialKey(
          p: p,
          store: store,
          width: isWidePad ? 98 : 56,
          height: keyHeight,
          isAccent: true,
          isCapsule: true,
          icon: Icons.keyboard_return_rounded,
          onTap: () => _tapChar('\n'),
        ),
      ],
    );
  }

  Widget _specialKey({
    required GboardPalette p,
    required GboardSettingsStore store,
    required double width,
    required double height,
    String? title,
    IconData? icon,
    bool isAccent = false,
    bool isCapsule = false,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: width,
      child: _KeycapTile(
        palette: p,
        roundedKeys: store.roundedKeysEnabled,
        isFunction: true,
        isAccent: isAccent,
        isCapsule: isCapsule,
        height: height,
        onTap: onTap,
        child: Center(
          child: icon != null
              ? Icon(icon, size: 17, color: isAccent ? p.ctaForeground : p.textPrimary)
              : Text(
                  title ?? '',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: isAccent ? p.ctaForeground : p.textPrimary,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildEmojiDrawer(GboardPalette p, GboardSettingsStore store, double keyHeight) {
    final ordered = store.frequentEmojisEnabled && store.recentEmojis.isNotEmpty
        ? [...store.recentEmojis, ...LanguageCatalog.emojiGrid.where((e) => !store.recentEmojis.contains(e))]
        : LanguageCatalog.emojiGrid;
    return SizedBox(
      height: keyHeight * 4 + 18,
      child: GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 46,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
        ),
        itemCount: ordered.length,
        itemBuilder: (context, idx) {
          final emoji = ordered[idx];
          return InkWell(
            onTap: () {
              store.recordEmojiUse(emoji);
              _tapChar(emoji);
            },
            borderRadius: BorderRadius.circular(10),
            child: Center(child: Text(emoji, style: const TextStyle(fontSize: 24))),
          );
        },
      ),
    );
  }

  Widget _buildClipboardDrawer(GboardPalette p, GboardSettingsStore store, double keyHeight) {
    return SizedBox(
      height: keyHeight * 4 + 18,
      child: ListView.separated(
        padding: const EdgeInsets.all(8),
        itemCount: store.clipboardItems.length,
        separatorBuilder: (_, _) => const SizedBox(height: 6),
        itemBuilder: (context, idx) {
          final item = store.clipboardItems[idx];
          return InkWell(
            onTap: () {
              _tapChar(item);
              setState(() => _drawer = _PreviewDrawer.letters);
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.surfaceStroke),
              ),
              child: Text(item, style: TextStyle(fontSize: 13.5, color: p.textPrimary)),
            ),
          );
        },
      ),
    );
  }
}

class _KeycapTile extends StatefulWidget {
  final GboardPalette palette;
  final bool roundedKeys;
  final bool isFunction;
  final bool isAccent;
  final bool isCapsule;
  final double height;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Widget child;

  const _KeycapTile({
    required this.palette,
    required this.roundedKeys,
    this.isFunction = false,
    this.isAccent = false,
    this.isCapsule = false,
    required this.height,
    required this.onTap,
    this.onLongPress,
    required this.child,
  });

  @override
  State<_KeycapTile> createState() => _KeycapTileState();
}

class _KeycapTileState extends State<_KeycapTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final radius = (widget.isCapsule && widget.roundedKeys)
        ? widget.height / 2
        : (widget.roundedKeys ? (p.isLiquidGlass ? 11.5 : 7.5) : 4.5);

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: _pressed ? 0.93 : 1.0,
        duration: Duration(milliseconds: _pressed ? 55 : 140),
        child: Container(
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            color: widget.isAccent
                ? p.accent
                : (p.isLiquidGlass ? null : (widget.isFunction ? p.keyFunction : p.keyBackground)),
            gradient: (p.isLiquidGlass && !widget.isAccent)
                ? LinearGradient(
                    colors: widget.isFunction
                        ? [
                            p.keyFunction.withValues(alpha: 0.92),
                            p.orbBodyMid.withValues(alpha: 0.86),
                            p.keyFunction.withValues(alpha: 0.94),
                          ]
                        : [
                            p.keyBackground.withValues(alpha: 0.94),
                            p.orbBodyMid.withValues(alpha: 0.82),
                            p.orbBodyTop.withValues(alpha: p.isDark ? 0.56 : 0.78),
                          ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            border: Border.all(
              color: p.isLiquidGlass
                  ? (p.isDark
                      ? Colors.white.withValues(alpha: 0.28)
                      : Colors.white.withValues(alpha: 0.90))
                  : Colors.black.withValues(alpha: p.isDark ? 0.25 : 0.08),
              width: p.isLiquidGlass ? 1.05 : 0.75,
            ),
            boxShadow: p.isAmoled
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: p.isDark ? 0.24 : 0.09),
                      blurRadius: 1.5,
                      offset: const Offset(0, 1),
                    ),
                  ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

class _GlideTrailPainter extends CustomPainter {
  final List<Offset> points;
  final Color color;
  _GlideTrailPainter(this.points, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    final paint = Paint()
      ..color = color.withValues(alpha: 0.78)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _GlideTrailPainter oldDelegate) => true;
}
