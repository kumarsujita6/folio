// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Non-blocking radial highlight that follows touch and hover coordinates.
///
/// Uses a translucent [Listener] so parent scrolling, dragging, and swipe
/// gestures continue without arena contention. Respects
/// `MediaQuery.disableAnimationsOf(context)` by suppressing glow updates.
class SpotlightCard extends StatefulWidget {
  const SpotlightCard({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.spotlightColor = const Color(0xFFE8C97A),
    this.radius = 140.0,
    this.maxAlpha = 0.14,
  });

  /// Surface content illuminated by the foreground radial highlight.
  final Widget child;

  /// Clip radius applied to the glow overlay.
  final BorderRadius borderRadius;

  /// Color of the radial spotlight center.
  final Color spotlightColor;

  /// Radius of the radial gradient in logical pixels.
  final double radius;

  /// Peak opacity at the pointer position when fully faded in.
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
