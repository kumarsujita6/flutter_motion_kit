import 'dart:ui' show ImageFilter;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// High-FPS frosted glass surface with cached [ImageFilter] blur and a
/// directional specular rim highlight, inspired by `liquid-glass-react`.
class LiquidGlassSurface extends StatefulWidget {
  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.blurSigma = 18.0,
    this.grouped = false,
    this.padding,
    this.tintColor,
    this.borderColor,
    this.borderWidth = 1.0,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final double blurSigma;

  /// Set true when placed inside a [BackdropGroup] to share a single blur pass.
  final bool grouped;
  final EdgeInsetsGeometry? padding;
  final Color? tintColor;
  final Color? borderColor;
  final double borderWidth;

  @override
  State<LiquidGlassSurface> createState() => _LiquidGlassSurfaceState();
}

class _LiquidGlassSurfaceState extends State<LiquidGlassSurface> {
  late ImageFilter _filter;

  @override
  void initState() {
    super.initState();
    _filter = ImageFilter.blur(
      sigmaX: widget.blurSigma,
      sigmaY: widget.blurSigma,
    );
  }

  @override
  void didUpdateWidget(covariant LiquidGlassSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.blurSigma != widget.blurSigma) {
      _filter = ImageFilter.blur(
        sigmaX: widget.blurSigma,
        sigmaY: widget.blurSigma,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = widget.tintColor ??
        (isDark
            ? const Color(0xFF14141A).withValues(alpha: 0.78)
            : Colors.white.withValues(alpha: 0.82));
    final rimHighlight = widget.borderColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.18)
            : Colors.black.withValues(alpha: 0.08));
    final rimShadow = isDark
        ? Colors.white.withValues(alpha: 0.04)
        : Colors.black.withValues(alpha: 0.03);

    final innerContent = Container(
      padding: widget.padding,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: widget.borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  Colors.white.withValues(alpha: 0.07),
                  Colors.white.withValues(alpha: 0.01),
                  Colors.transparent,
                ]
              : [
                  Colors.white.withValues(alpha: 0.55),
                  Colors.white.withValues(alpha: 0.15),
                  Colors.transparent,
                ],
        ),
      ),
      child: widget.child,
    );

    final blurred = widget.grouped
        ? BackdropFilter.grouped(filter: _filter, child: innerContent)
        : BackdropFilter(filter: _filter, child: innerContent);

    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: CustomPaint(
        foregroundPainter: _SpecularRimPainter(
          borderRadius: widget.borderRadius,
          strokeWidth: widget.borderWidth,
          topColor: rimHighlight,
          bottomColor: rimShadow,
        ),
        child: blurred,
      ),
    );
  }
}

class _SpecularRimPainter extends CustomPainter {
  const _SpecularRimPainter({
    required this.borderRadius,
    required this.strokeWidth,
    required this.topColor,
    required this.bottomColor,
  });

  final BorderRadius borderRadius;
  final double strokeWidth;
  final Color topColor;
  final Color bottomColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect).deflate(strokeWidth / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [topColor, bottomColor],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _SpecularRimPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.topColor != topColor ||
        oldDelegate.bottomColor != bottomColor;
  }
}
