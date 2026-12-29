// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Non-blocking radial touch/hover spotlight glow inspired by `react-bits`.
///
/// Uses a translucent [Listener] so scrolling and horizontal swipe gestures
/// continue uninterrupted.
class SpotlightCard extends StatefulWidget {
  const SpotlightCard({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.spotlightColor = const Color(0xFFE8C97A),
    this.radius = 140.0,
    this.maxAlpha = 0.14,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final Color spotlightColor;
  final double radius;
  final double maxAlpha;

  @override
  State<SpotlightCard> createState() => _SpotlightCardState();
}

class _SpotlightCardState extends State<SpotlightCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intensity;
  Offset? _pointer;

  @override
  void initState() {
    super.initState();
    _intensity = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
  }

  @override
  void dispose() {
    _intensity.dispose();
    super.dispose();
  }

  void _updatePointer(Offset localPos) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    setState(() => _pointer = localPos);
    if (_intensity.value < 1.0) {
      _intensity.forward();
    }
  }

  void _clearPointer() {
    _intensity.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: (e) => _updatePointer(e.localPosition),
      onExit: (_) => _clearPointer(),
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (e) => _updatePointer(e.localPosition),
        onPointerMove: (e) => _updatePointer(e.localPosition),
        onPointerUp: (_) => _clearPointer(),
        onPointerCancel: (_) => _clearPointer(),
        child: ClipRRect(
          borderRadius: widget.borderRadius,
          child: AnimatedBuilder(
            animation: _intensity,
            builder: (context, child) {
              return CustomPaint(
                foregroundPainter:
                    (_pointer == null || _intensity.value <= 0.01)
                        ? null
                        : _SpotlightPainter(
                            center: _pointer!,
                            radius: widget.radius,
                            color: widget.spotlightColor.withValues(
                              alpha: widget.maxAlpha * _intensity.value,
                            ),
                          ),
                child: child,
              );
            },
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  const _SpotlightPainter({
    required this.center,
    required this.radius,
    required this.color,
  });

  final Offset center;
  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0.0)],
      ).createShader(rect);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter oldDelegate) {
    return oldDelegate.center != center ||
        oldDelegate.radius != radius ||
        oldDelegate.color != color;
  }
}
