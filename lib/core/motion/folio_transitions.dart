import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Shared physics and easing tokens tuned for 120Hz tactile responsiveness.
abstract final class FolioTactileMotion {
  static const Curve easeOutExpo = Cubic(0.16, 1.0, 0.3, 1.0);
  static const Curve easeOutQuint = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Curve fastOut = Cubic(0.4, 0.0, 1.0, 1.0);

  static const SpringDescription tapSpring = SpringDescription(
    mass: 1.0,
    stiffness: 460.0,
    damping: 26.0,
  );

  static const SpringDescription settleSpring = SpringDescription(
    mass: 1.0,
    stiffness: 340.0,
    damping: 30.0,
  );
}

/// Opaque fade-and-rise route transition that eliminates back-navigation
/// ghosting while feeling fluid and weighty.
class FolioSmoothRoute<T> extends PageRouteBuilder<T> {
  FolioSmoothRoute({
    required WidgetBuilder builder,
    super.settings,
  }) : super(
          opaque: true,
          transitionDuration: const Duration(milliseconds: 300),
          reverseTransitionDuration: const Duration(milliseconds: 240),
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (MediaQuery.disableAnimationsOf(context)) return child;
            final curved = CurvedAnimation(
              parent: animation,
              curve: FolioTactileMotion.easeOutExpo,
              reverseCurve: FolioTactileMotion.fastOut,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.035),
                  end: Offset.zero,
                ).animate(curved),
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.985, end: 1.0).animate(curved),
                  child: child,
                ),
              ),
            );
          },
        );
}

/// Tactile press-down + spring rebound wrapper for buttons, tiles, and chips.
class TactileBounce extends StatefulWidget {
  const TactileBounce({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.94,
    this.haptics = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double pressedScale;
  final bool haptics;

  @override
  State<TactileBounce> createState() => _TactileBounceState();
}

class _TactileBounceState extends State<TactileBounce>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scale;

  @override
  void initState() {
    super.initState();
    _scale = AnimationController.unbounded(vsync: this, value: 1.0);
  }

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  void _down() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _scale.animateTo(
      widget.pressedScale,
      duration: const Duration(milliseconds: 80),
      curve: Curves.easeOutCubic,
    );
  }

  void _up() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _scale.value = 1.0;
      return;
    }
    _scale.animateWith(
      SpringSimulation(FolioTactileMotion.tapSpring, _scale.value, 1.0, 0.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.onTap != null || widget.onLongPress != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: active ? (_) => _down() : null,
      onTapUp: active ? (_) => _up() : null,
      onTapCancel: active ? _up : null,
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.haptics) HapticFeedback.selectionClick();
              widget.onTap!();
            },
      onLongPress: widget.onLongPress == null
          ? null
          : () {
              if (widget.haptics) HapticFeedback.mediumImpact();
              widget.onLongPress!();
            },
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) => Transform.scale(
          scale: _scale.value.clamp(0.86, 1.06),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}
