import 'package:flutter/animation.dart';

/// Curated cubic-bezier easing curves for UI transitions.
abstract final class MotionCurves {
  /// Fast initial acceleration with an extended, calm deceleration tail.
  static const Curve easeOutExpo = Cubic(0.16, 1.0, 0.3, 1.0);

  /// Smooth deceleration curve suited to layout settling and elevation changes.
  static const Curve easeOutQuint = Cubic(0.22, 1.0, 0.36, 1.0);

  /// Symmetrical curve with pronounced acceleration and deceleration phases.
  static const Curve easeInOutQuart = Cubic(0.76, 0.0, 0.24, 1.0);

  /// Crisp exit curve for small interactive controls and state swaps.
  static const Curve snappyOut = Cubic(0.19, 1.0, 0.22, 1.0);

  /// Quick accelerating exit curve for disappearing icons and transient layers.
  static const Curve fastExit = Cubic(0.4, 0.0, 1.0, 1.0);
}
