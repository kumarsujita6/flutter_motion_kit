import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

/// Physics spring presets inspired by `motion`.
abstract final class MotionSprings {
  /// Lively, slightly bouncy rebound for tabs, toggles, and tap release.
  static const SpringDescription bubble = SpringDescription(
    mass: 1.0,
    stiffness: 420.0,
    damping: 24.0,
  );

  /// Critically damped settle for card swaps, sheets, and dialogs.
  static const SpringDescription crisp = SpringDescription(
    mass: 1.0,
    stiffness: 380.0,
    damping: 32.0,
  );

  /// Soft settle for staggered dashboard cards and charts.
  static const SpringDescription gentle = SpringDescription(
    mass: 1.0,
    stiffness: 260.0,
    damping: 28.0,
  );
}

/// Tactile spring press-down and rebound wrapper (`whileTap`-style).
class SpringPress extends StatefulWidget {
  const SpringPress({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.95,
    this.enableHaptics = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double pressedScale;
  final bool enableHaptics;

  @override
  State<SpringPress> createState() => _SpringPressState();
}

class _SpringPressState extends State<SpringPress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this, value: 1.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _pressDown() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _controller.animateTo(
      widget.pressedScale,
      duration: const Duration(milliseconds: 85),
      curve: Curves.easeOutCubic,
    );
  }

  void _release() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
      return;
    }
    _controller.animateWith(
      SpringSimulation(MotionSprings.bubble, _controller.value, 1.0, 0.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _pressDown() : null,
      onTapUp: enabled ? (_) => _release() : null,
      onTapCancel: enabled ? _release : null,
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.enableHaptics) {
                HapticFeedback.selectionClick();
              }
              widget.onTap!();
            },
      onLongPress: widget.onLongPress == null
          ? null
          : () {
              if (widget.enableHaptics) {
                HapticFeedback.mediumImpact();
              }
              widget.onLongPress!();
            },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _controller.value.clamp(0.85, 1.08),
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// Staggered spring entrance wrapper (`initial -> animate`-style).
class MotionEnter extends StatefulWidget {
  const MotionEnter({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offsetY = 16.0,
    this.scaleFrom = 0.97,
  });

  final Widget child;
  final Duration delay;
  final double offsetY;
  final double scaleFrom;

  @override
  State<MotionEnter> createState() => _MotionEnterState();
}

class _MotionEnterState extends State<MotionEnter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _delayTimer;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this, value: 0.0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
      return;
    }

    if (widget.delay == Duration.zero) {
      _runSpring();
    } else {
      _delayTimer = Timer(widget.delay, () {
        if (mounted) _runSpring();
      });
    }
  }

  void _runSpring() {
    _controller.animateWith(
      SpringSimulation(MotionSprings.gentle, 0.0, 1.0, 0.0),
    );
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        final clamped = t.clamp(0.0, 1.0);
        final dy = (1.0 - t) * widget.offsetY;
        final scale = widget.scaleFrom + (1.0 - widget.scaleFrom) * t;
        return Opacity(
          opacity: clamped,
          child: Transform.translate(
            offset: Offset(0, dy),
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
      child: widget.child,
    );
  }
}
