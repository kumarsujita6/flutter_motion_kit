import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_motion_kit/flutter_motion_kit.dart';

import '../theme.dart';
import 'widgets.dart';

/// Interactive Liquid Glass laboratory with a draggable lens over rich visuals.
class LiquidGlassLab extends StatefulWidget {
  const LiquidGlassLab({super.key});

  @override
  State<LiquidGlassLab> createState() => _LiquidGlassLabState();
}

class _LiquidGlassLabState extends State<LiquidGlassLab> {
  double _blurSigma = 22.0;
  double _tintOpacity = 0.18;
  double _radius = 28.0;
  bool _chromaticEdge = true;
  Offset? _lensOffset;

  String get _generatedCode {
    final sigmaStr = _blurSigma.toStringAsFixed(0);
    final tintStr = _tintOpacity.toStringAsFixed(2);
    final radiusStr = _radius.toStringAsFixed(0);
    return '''LiquidGlassSurface(
  blurSigma: $sigmaStr,
  tintOpacity: $tintStr,
  borderRadius: BorderRadius.circular($radiusStr),
  chromaticEdge: $_chromaticEdge,
  interactiveGlare: true,
  padding: const EdgeInsets.all(20),
  child: child,
)''';
  }

  @override
  Widget build(BuildContext context) {
    final p = ShowcasePalette.of(context);
    final defaultTint = p.isDark ? 0.18 : 0.28;

    return ShowcaseCard(
      title: 'Liquid Glass Lab',
      description:
          'Drag the translucent lens across the canvas to inspect real-time blur, edge refraction, and pointer glare.',
      code: _generatedCode,
      padding: const EdgeInsets.all(16),
      preview: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 340,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final stageW = constraints.maxWidth;
                  const stageH = 340.0;
                  final lensW = math.min(256.0, stageW - 28.0);
                  const lensH = 152.0;

                  final maxX = math.max(12.0, stageW - lensW - 12.0);
                  final maxY = math.max(12.0, stageH - lensH - 12.0);
                  final defaultOffset = Offset(
                    (stageW - lensW) * 0.5,
                    (stageH - lensH) * 0.5,
                  );
                  final raw = _lensOffset ?? defaultOffset;
                  final clamped = Offset(
                    raw.dx.clamp(12.0, maxX),
                    raw.dy.clamp(12.0, maxY),
                  );

                  return Stack(
                    children: [
                      // Rich high-contrast stage content sitting beneath the lens.
                      Positioned.fill(
                        child: _GlassBackdropStage(isDark: p.isDark),
                      ),
                      Positioned(
                        left: clamped.dx,
                        top: clamped.dy,
                        width: lensW,
                        height: lensH,
                        child: GestureDetector(
                          onPanUpdate: (details) {
                            setState(() {
                              _lensOffset = Offset(
                                (clamped.dx + details.delta.dx)
                                    .clamp(12.0, maxX),
                                (clamped.dy + details.delta.dy)
                                    .clamp(12.0, maxY),
                              );
                            });
                          },
                          child: MouseRegion(
                            cursor: SystemMouseCursors.grab,
                            child: LiquidGlassSurface(
                              blurSigma: _blurSigma,
                              tintOpacity: _tintOpacity,
                              borderRadius: BorderRadius.circular(_radius),
                              chromaticEdge: _chromaticEdge,
                              interactiveGlare: true,
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.open_with_rounded,
                                        size: 15,
                                        color: p.isDark
                                            ? Colors.white
                                                .withValues(alpha: 0.88)
                                            : const Color(0xFF0F1117),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          'Drag lens',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: p.isDark
                                                ? Colors.white
                                                : const Color(0xFF0F1117),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: _chromaticEdge
                                              ? const Color(0xFF34D399)
                                              : Colors.white
                                                  .withValues(alpha: 0.45),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  Text(
                                    'σ ${_blurSigma.toStringAsFixed(0)} · α ${_tintOpacity.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.6,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                      color: p.isDark
                                          ? Colors.white
                                          : const Color(0xFF0F1117),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Radius ${_radius.toStringAsFixed(0)}px · ${_chromaticEdge ? 'Chromatic rim on' : 'Neutral rim'}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                      color: p.isDark
                                          ? Colors.white.withValues(alpha: 0.78)
                                          : const Color(0xFF1F2430),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Compact live parameter controls bar.
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.elevated,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.border),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 680;
                final controls = [
                  _CompactSlider(
                    label: 'Blur',
                    valueLabel: '${_blurSigma.toStringAsFixed(0)} px',
                    value: _blurSigma,
                    min: 0,
                    max: 36,
                    onChanged: (v) => setState(() => _blurSigma = v),
                  ),
                  _CompactSlider(
                    label: 'Tint',
                    valueLabel: _tintOpacity.toStringAsFixed(2),
                    value: _tintOpacity,
                    min: 0.05,
                    max: 0.50,
                    onChanged: (v) => setState(() => _tintOpacity = v),
                  ),
                  _CompactSlider(
                    label: 'Radius',
                    valueLabel: '${_radius.toStringAsFixed(0)} px',
                    value: _radius,
                    min: 8,
                    max: 40,
                    onChanged: (v) => setState(() => _radius = v),
                  ),
                ];

                final actions = Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ActionPill(
                      label: _chromaticEdge
                          ? 'Chromatic rim: On'
                          : 'Chromatic rim: Off',
                      icon: _chromaticEdge
                          ? Icons.auto_awesome_rounded
                          : Icons.circle_outlined,
                      iconKey: _chromaticEdge,
                      foreground: _chromaticEdge ? p.emerald : p.textSecondary,
                      background: _chromaticEdge ? p.emeraldFill : p.surface,
                      borderColor: _chromaticEdge
                          ? p.emerald.withValues(alpha: 0.35)
                          : p.borderStrong,
                      onTap: () =>
                          setState(() => _chromaticEdge = !_chromaticEdge),
                    ),
                    ActionPill(
                      label: 'Reset position',
                      icon: Icons.center_focus_strong_rounded,
                      background: p.surface,
                      onTap: () => setState(() {
                        _lensOffset = null;
                        _blurSigma = 22.0;
                        _tintOpacity = defaultTint;
                        _radius = 28.0;
                        _chromaticEdge = true;
                      }),
                    ),
                  ],
                );

                if (wide) {
                  return Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: controls[0]),
                          const SizedBox(width: 16),
                          Expanded(child: controls[1]),
                          const SizedBox(width: 16),
                          Expanded(child: controls[2]),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: actions,
                      ),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    controls[0],
                    const SizedBox(height: 6),
                    controls[1],
                    const SizedBox(height: 6),
                    controls[2],
                    const SizedBox(height: 12),
                    actions,
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassBackdropStage extends StatelessWidget {
  const _GlassBackdropStage({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0xFF0A0B10) : const Color(0xFFE9ECF4);
    final gridColor = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : const Color(0xFF0F1117).withValues(alpha: 0.07);

    return ColoredBox(
      color: bg,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _StageMeshPainter(
                gridColor: gridColor,
                isDark: isDark,
              ),
            ),
          ),
          // Bold editorial display typography behind the lens.
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'LIQUID',
                      style: TextStyle(
                        fontSize: 78,
                        height: 0.9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -3.2,
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.92)
                            : const Color(0xFF0F1117).withValues(alpha: 0.88),
                      ),
                    ),
                    Text(
                      'GLASS',
                      style: TextStyle(
                        fontSize: 78,
                        height: 0.9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -3.2,
                        color: isDark
                            ? const Color(0xFFE8C97A).withValues(alpha: 0.90)
                            : const Color(0xFF1D4ED8).withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Floating color chips along the edges to show edge distortion cleanly.
          const Positioned(
            top: 20,
            left: 20,
            child: _StageBadge(
              label: 'Refraction',
              color: Color(0xFF2563EB),
            ),
          ),
          const Positioned(
            top: 22,
            right: 20,
            child: _StageBadge(
              label: 'Specular rim',
              color: Color(0xFFF59E0B),
            ),
          ),
          const Positioned(
            bottom: 20,
            left: 24,
            child: _StageBadge(
              label: 'Optical depth',
              color: Color(0xFF10B981),
            ),
          ),
          const Positioned(
            bottom: 22,
            right: 24,
            child: _StageBadge(
              label: 'Pointer glare',
              color: Color(0xFFF43F5E),
            ),
          ),
        ],
      ),
    );
  }
}

class _StageBadge extends StatelessWidget {
  const _StageBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _StageMeshPainter extends CustomPainter {
  const _StageMeshPainter({
    required this.gridColor,
    required this.isDark,
  });

  final Color gridColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final orbs = [
      (
        Offset(size.width * 0.16, size.height * 0.24),
        130.0,
        const Color(0xFF2563EB),
        0.72
      ),
      (
        Offset(size.width * 0.80, size.height * 0.22),
        125.0,
        const Color(0xFFF59E0B),
        0.68
      ),
      (
        Offset(size.width * 0.22, size.height * 0.82),
        135.0,
        const Color(0xFF10B981),
        0.66
      ),
      (
        Offset(size.width * 0.82, size.height * 0.80),
        140.0,
        const Color(0xFFF43F5E),
        0.70
      ),
      (
        Offset(size.width * 0.50, size.height * 0.52),
        105.0,
        const Color(0xFF8B5CF6),
        0.52
      ),
    ];

    for (final (center, radius, color, alpha) in orbs) {
      final adjustedAlpha = isDark ? alpha : alpha * 0.65;
      final rect = Rect.fromCircle(center: center, radius: radius);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: adjustedAlpha),
              color.withValues(alpha: 0.0),
            ],
          ).createShader(rect),
      );
    }

    final linePaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1.0;
    const step = 32.0;
    for (var x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (var y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _StageMeshPainter oldDelegate) {
    return oldDelegate.gridColor != gridColor || oldDelegate.isDark != isDark;
  }
}

class _CompactSlider extends StatelessWidget {
  const _CompactSlider({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = ShowcasePalette.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: p.textSecondary,
              ),
            ),
            const Spacer(),
            Text(
              valueLabel,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: p.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            activeTrackColor: p.amber,
            inactiveTrackColor: p.borderStrong,
            thumbColor: p.amber,
            overlayColor: p.amber.withValues(alpha: 0.16),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
