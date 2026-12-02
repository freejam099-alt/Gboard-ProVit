import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../config/app_config.dart';
import 'gboard_palette.dart';

/// 3D Water-Drop Liquid Glass Orb matching Android LiquidGlassOrbDrawable:
/// Light mode: pearlescent water droplet.
/// Dark/AMOLED mode: deep smoked lens + upper-left dome specular + -36 deg angled wet glint + caustic bounce + Fresnel rim.
class WaterDropOrbIcon extends StatelessWidget {
  final IconData icon;
  final GboardPalette palette;
  final double size;

  const WaterDropOrbIcon({
    super.key,
    required this.icon,
    required this.palette,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    if (!palette.isLiquidGlass) {
      return SizedBox(
        width: 30,
        height: 30,
        child: Icon(icon, size: 22, color: palette.textSecondary),
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _WaterDropOrbPainter(palette: palette),
        child: Center(
          child: Icon(
            icon,
            size: size * 0.43,
            color: palette.isDark ? const Color(0xFFF2F5FF) : palette.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _WaterDropOrbPainter extends CustomPainter {
  final GboardPalette palette;
  const _WaterDropOrbPainter({required this.palette});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 1;
    final rect = Rect.fromCircle(center: center, radius: radius);

    if (!palette.isAmoled) {
      final shadowPaint = Paint()
        ..color = Colors.black.withValues(alpha: palette.isDark ? 0.34 : 0.08)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, palette.isDark ? 3.5 : 2.5);
      canvas.drawCircle(center.translate(0, 1.5), radius, shadowPaint);
    }

    final bodyPaint = Paint()
      ..shader = LinearGradient(
        colors: [palette.orbBodyTop, palette.orbBodyMid, palette.orbBodyBot],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);
    canvas.drawCircle(center, radius, bodyPaint);

    canvas.save();
    canvas.clipPath(Path()..addOval(rect));

    // Upper-left specular dome
    final domeAlpha = palette.isDark ? (palette.isAmoled ? 0.42 : 0.48) : 0.85;
    final domeRect = Rect.fromCircle(
      center: Offset(size.width * 0.32, size.height * 0.31),
      radius: size.width * 0.44,
    );
    final domePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: domeAlpha),
          Colors.white.withValues(alpha: palette.isDark ? 0.14 : 0.0),
          Colors.transparent,
        ],
      ).createShader(domeRect);
    canvas.drawRect(rect, domePaint);

    if (palette.isDark || palette.isAmoled) {
      // Crisp -36 degree angled wet pinpoint glint
      canvas.save();
      canvas.translate(size.width * 0.33, size.height * 0.32);
      canvas.rotate(-36 * math.pi / 180);
      final glintRect = Rect.fromCenter(
        center: Offset.zero,
        width: size.width * 0.30,
        height: size.height * 0.15,
      );
      final glintPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.72),
            Colors.white.withValues(alpha: 0.22),
            Colors.transparent,
          ],
        ).createShader(glintRect);
      canvas.drawOval(glintRect, glintPaint);
      canvas.restore();

      // Bottom-right caustic accent bounce
      final causticRect = Rect.fromCircle(
        center: Offset(size.width * 0.62, size.height * 0.77),
        radius: size.width * 0.34,
      );
      final causticPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            palette.accent.withValues(alpha: palette.isAmoled ? 0.36 : 0.42),
            Colors.white.withValues(alpha: 0.12),
            Colors.transparent,
          ],
        ).createShader(causticRect);
      canvas.drawRect(rect, causticPaint);
    } else {
      final causticRect = Rect.fromCircle(
        center: Offset(size.width * 0.60, size.height * 0.77),
        radius: size.width * 0.34,
      );
      final causticPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.65),
            palette.accent.withValues(alpha: 0.18),
            Colors.transparent,
          ],
        ).createShader(causticRect);
      canvas.drawRect(rect, causticPaint);
    }

    canvas.restore();

    // 3D Fresnel Rim
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..shader = LinearGradient(
        colors: palette.isDark || palette.isAmoled
            ? [
                Colors.white.withValues(alpha: palette.isAmoled ? 0.76 : 0.82),
                Colors.white.withValues(alpha: 0.14),
                palette.accent.withValues(alpha: 0.68),
              ]
            : [
                Colors.white,
                palette.surfaceStroke,
                Colors.white.withValues(alpha: 0.95),
              ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);
    canvas.drawCircle(center, radius - 0.6, rimPaint);
  }

  @override
  bool shouldRepaint(covariant _WaterDropOrbPainter oldDelegate) =>
      oldDelegate.palette != palette;
}

class GboardCardGroup extends StatelessWidget {
  final GboardPalette palette;
  final String? title;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const GboardCardGroup({
    super.key,
    required this.palette,
    this.title,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final radius = palette.isLiquidGlass ? 22.0 : 16.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 2, 22, 6),
            child: Text(
              title!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: palette.accent,
              ),
            ),
          ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            color: palette.isLiquidGlass ? null : palette.surface,
            gradient: palette.isLiquidGlass
                ? LinearGradient(
                    colors: palette.isDark
                        ? [
                            palette.surface.withValues(alpha: 0.96),
                            palette.surfaceAlt.withValues(alpha: 0.92),
                          ]
                        : [
                            palette.surface.withValues(alpha: 0.96),
                            palette.surfaceAlt.withValues(alpha: 0.58),
                          ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            border: Border.all(
              color: palette.surfaceStroke,
              width: palette.isLiquidGlass ? 1.15 : 0.75,
            ),
            boxShadow: (palette.isLiquidGlass && !palette.isAmoled)
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: palette.isDark ? 0.26 : 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      ],
    );
  }
}

class GboardCardDivider extends StatelessWidget {
  final GboardPalette palette;
  const GboardCardDivider({super.key, required this.palette});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 0.7,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      color: palette.textSecondary.withValues(alpha: 0.14),
    );
  }
}

class GboardNavRow extends StatelessWidget {
  final String title;
  final String summary;
  final IconData icon;
  final GboardPalette palette;
  final VoidCallback onTap;

  const GboardNavRow({
    super.key,
    required this.title,
    required this.summary,
    required this.icon,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            WaterDropOrbIcon(icon: icon, palette: palette, size: 42),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: palette.textPrimary,
                    ),
                  ),
                  if (summary.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: palette.textSecondary.withValues(alpha: 0.65),
            ),
          ],
        ),
      ),
    );
  }
}

class GboardToggleRow extends StatelessWidget {
  final String title;
  final String summary;
  final IconData icon;
  final GboardPalette palette;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  const GboardToggleRow({
    super.key,
    required this.title,
    required this.summary,
    required this.icon,
    required this.palette,
    required this.value,
    this.enabled = true,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.48,
      child: InkWell(
        onTap: enabled ? () => onChanged(!value) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              WaterDropOrbIcon(icon: icon, palette: palette, size: 42),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: palette.textPrimary,
                      ),
                    ),
                    if (summary.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        summary,
                        style: TextStyle(
                          fontSize: 13,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Switch.adaptive(
                value: value,
                activeThumbColor: palette.ctaForeground,
                activeTrackColor: palette.accent,
                onChanged: enabled ? onChanged : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GboardPillButton extends StatelessWidget {
  final String title;
  final IconData? icon;
  final GboardPalette palette;
  final bool enabled;
  final VoidCallback onPressed;

  const GboardPillButton({
    super.key,
    required this.title,
    this.icon,
    required this.palette,
    this.enabled = true,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.48,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(28),
          child: Ink(
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              color: palette.isLiquidGlass ? null : palette.accent,
              gradient: palette.isLiquidGlass
                  ? LinearGradient(
                      colors: palette.isDark
                          ? [palette.surfaceAlt, palette.surface]
                          : [Colors.white, palette.surfaceAlt],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              border: palette.isLiquidGlass
                  ? Border.all(color: palette.surfaceStroke, width: 1.2)
                  : null,
              boxShadow: (palette.isLiquidGlass && !palette.isAmoled)
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: palette.isDark ? 0.30 : 0.08),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      size: 18,
                      color: palette.isLiquidGlass ? palette.accent : palette.ctaForeground,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: palette.isLiquidGlass ? palette.accent : palette.ctaForeground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GboardFooterWatermark extends StatelessWidget {
  final GboardPalette palette;
  const GboardFooterWatermark({super.key, required this.palette});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 14, 28, 28),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              color: palette.textSecondary.withValues(alpha: 0.25),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'Gboard_Pro ${AppConfig.patchVersion}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: palette.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 1,
              color: palette.textSecondary.withValues(alpha: 0.25),
            ),
          ),
        ],
      ),
    );
  }
}

class GboardPageShell extends StatelessWidget {
  final String title;
  final GboardPalette palette;
  final List<Widget>? actions;
  final Widget child;
  final double maxWidth;

  const GboardPageShell({
    super.key,
    required this.title,
    required this.palette,
    this.actions,
    required this.child,
    this.maxWidth = 680,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: palette.windowBackground,
      appBar: AppBar(
        backgroundColor: palette.windowBackground,
        foregroundColor: palette.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          title,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
          ),
        ),
        actions: actions,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: child,
          ),
        ),
      ),
    );
  }
}
