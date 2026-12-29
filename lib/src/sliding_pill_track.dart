// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import 'curves.dart';
import 'springs.dart';

/// Velocity-continuous spring segmented control inspired by `animate-ui`.
class SlidingPillTrack extends StatefulWidget {
  const SlidingPillTrack({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.height = 40.0,
    this.trackColor,
    this.pillColor,
    this.activeTextColor,
    this.inactiveTextColor,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final double height;
  final Color? trackColor;
  final Color? pillColor;
  final Color? activeTextColor;
  final Color? inactiveTextColor;

  @override
  State<SlidingPillTrack> createState() => _SlidingPillTrackState();
}

class _SlidingPillTrackState extends State<SlidingPillTrack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _position;

  @override
  void initState() {
    super.initState();
    _position = AnimationController.unbounded(
      vsync: this,
      value: widget.selectedIndex.toDouble(),
    );
  }

  @override
  void didUpdateWidget(covariant SlidingPillTrack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      final target = widget.selectedIndex.toDouble();
      if (MediaQuery.disableAnimationsOf(context)) {
        _position.value = target;
      } else {
        _position.animateWith(
          SpringSimulation(
            MotionSprings.bubble,
            _position.value,
            target,
            _position.velocity,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.labels.isEmpty) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackFill = widget.trackColor ??
        (isDark
            ? const Color(0xFF14141A)
            : Colors.black.withValues(alpha: 0.05));
    final pillFill = widget.pillColor ??
        (isDark ? const Color(0xFF23232E) : Colors.white);
    final activeText = widget.activeTextColor ??
        (isDark ? const Color(0xFFF5F5F7) : const Color(0xFF111115));
    final inactiveText = widget.inactiveTextColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.58)
            : Colors.black.withValues(alpha: 0.55));
    final border = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

    const inset = 3.0;

    return Container(
      height: widget.height,
      padding: const EdgeInsets.all(inset),
      decoration: BoxDecoration(
        color: trackFill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border, width: 1.0),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final count = widget.labels.length;
          final slotWidth = constraints.maxWidth / count;

          return Stack(
            children: [
              AnimatedBuilder(
                animation: _position,
                builder: (context, _) {
                  final clamped =
                      _position.value.clamp(-0.08, count - 1 + 0.08);
                  return Positioned(
                    left: clamped * slotWidth,
                    top: 0,
                    bottom: 0,
                    width: slotWidth,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: pillFill,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.12)
                              : Colors.black.withValues(alpha: 0.06),
                          width: 1.0,
                        ),
                        boxShadow: isDark
                            ? null
                            : [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.06),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                      ),
                    ),
                  );
                },
              ),
              Row(
                children: List<Widget>.generate(count, (index) {
                  final isSelected = index == widget.selectedIndex;
                  return Expanded(
                    child: Semantics(
                      button: true,
                      selected: isSelected,
                      label: widget.labels[index],
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (!isSelected) {
                            HapticFeedback.selectionClick();
                            widget.onChanged(index);
                          }
                        },
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 180),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: isSelected ? activeText : inactiveText,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                              child: Text(
                                widget.labels[index],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Crisp icon swap with subtle scale and rotation morph.
class MorphIcon extends StatelessWidget {
  const MorphIcon({
    super.key,
    required this.icon,
    required this.stateKey,
    this.size = 18.0,
    this.color,
    this.duration = const Duration(milliseconds: 240),
  });

  final IconData icon;
  final Object stateKey;
  final double size;
  final Color? color;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final child = Icon(
      icon,
      key: ValueKey<Object>(stateKey),
      size: size,
      color: color,
    );
    if (MediaQuery.disableAnimationsOf(context)) return child;

    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: MotionCurves.easeOutExpo,
      switchOutCurve: MotionCurves.fastExit,
      transitionBuilder: (widget, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.72, end: 1.0).animate(animation),
            child: RotationTransition(
              turns: Tween<double>(begin: -0.06, end: 0.0).animate(animation),
              child: widget,
            ),
          ),
        );
      },
      child: child,
    );
  }
}
