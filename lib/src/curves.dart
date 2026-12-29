import 'package:flutter/animation.dart';

/// Curated cubic-bezier easing presets inspired by `bezier-easing`.
abstract final class MotionCurves {
  static const Curve easeOutExpo = Cubic(0.16, 1.0, 0.3, 1.0);
  static const Curve easeOutQuint = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Curve easeInOutQuart = Cubic(0.76, 0.0, 0.24, 1.0);
  static const Curve snappyOut = Cubic(0.19, 1.0, 0.22, 1.0);
  static const Curve fastExit = Cubic(0.4, 0.0, 1.0, 1.0);
}
