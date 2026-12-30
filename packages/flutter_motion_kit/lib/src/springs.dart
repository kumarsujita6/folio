import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

/// Reusable [SpringDescription] presets tuned for interactive UI physics.
abstract final class MotionSprings {
  /// Slightly underdamped spring with a lively rebound for tabs and tap release.
  static const SpringDescription bubble = SpringDescription(
    mass: 1.0,
    stiffness: 420.0,
    damping: 24.0,
  );

  /// Tightly damped spring for card swaps, sheets, and confirmation states.
  static const SpringDescription crisp = SpringDescription(
    mass: 1.0,
    stiffness: 380.0,
    damping: 32.0,
  );

  /// Soft spring settle for staggered surface entrances and content reveals.
  static const SpringDescription gentle = SpringDescription(
    mass: 1.0,
    stiffness: 260.0,
    damping: 28.0,
  );
}

/// Tactile press-down scale wrapper that rebounds with [MotionSprings.bubble].
///
/// Honors `MediaQuery.disableAnimationsOf(context)` by skipping the scale
/// animation while preserving tap and long-press callbacks.
class SpringPress extends StatefulWidget {
  const SpringPress({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.95,
    this.enableHaptics = true,
  });

  /// Content rendered inside the pressable target.
  final Widget child;

  /// Called when the user taps the widget.
  final VoidCallback? onTap;

  /// Called when the user long-presses the widget.
  final VoidCallback? onLongPress;

  /// Target scale factor applied while pressed. Clamped to `[0.85, 1.08]`.
  final double pressedScale;

  /// Whether to emit selection or medium-impact haptics on activation.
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

/// Staggered spring entrance transition combining opacity, vertical lift, and scale.
///
/// Renders [child] directly at rest when `MediaQuery.disableAnimationsOf(context)`
/// is `true`.
class MotionEnter extends StatefulWidget {
  const MotionEnter({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offsetY = 16.0,
    this.scaleFrom = 0.97,
  });

  /// Content revealed on mount.
  final Widget child;

  /// Optional wait period before starting the entrance spring.
  final Duration delay;

  /// Initial vertical displacement in logical pixels.
  final double offsetY;

  /// Initial scale factor interpolated toward `1.0`.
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
