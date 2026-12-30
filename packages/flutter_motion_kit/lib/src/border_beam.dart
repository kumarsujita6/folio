import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Hairline luminous sweep animated around a rounded border.
///
/// Defaults to [loop] = `false` so a single glint plays on mount and whenever
/// [triggerKey] changes, keeping idle power draw low and widget tests compatible
/// with `pumpAndSettle`. Skips painting when
/// `MediaQuery.disableAnimationsOf(context)` is `true`.
class BorderBeam extends StatefulWidget {
  const BorderBeam({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.beamColor = const Color(0xFFE8C97A),
    this.strokeWidth = 1.25,
    this.duration = const Duration(milliseconds: 1600),
    this.loop = false,
    this.triggerKey,
  });

  /// Content framed by the sweeping border highlight.
  final Widget child;

  /// Corner radius matching the child surface.
  final BorderRadius borderRadius;

  /// Primary tint color of the beam highlight.
  final Color beamColor;

  /// Thickness of the rendered border stroke.
  final double strokeWidth;

  /// Time required for one complete revolution around the perimeter.
  final Duration duration;

  /// Whether the beam repeats continuously instead of playing once per trigger.
  final bool loop;

  /// Changing this value restarts a one-shot sweep.
  final Object? triggerKey;

  @override
  State<BorderBeam> createState() => _BorderBeamState();
}

class _BorderBeamState extends State<BorderBeam>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _startIfAllowed();
    }
  }

  @override
  void didUpdateWidget(covariant BorderBeam oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.triggerKey != widget.triggerKey ||
        oldWidget.loop != widget.loop) {
      _startIfAllowed();
    }
  }

  void _startIfAllowed() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.0;
      return;
    }
    if (widget.loop) {
      _controller.repeat();
    } else {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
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
        final opacity = widget.loop
            ? 1.0
            : (t < 0.15 ? t / 0.15 : (t > 0.80 ? (1.0 - t) / 0.20 : 1.0));
        return CustomPaint(
          foregroundPainter: opacity <= 0.01
              ? null
              : _BorderBeamPainter(
                  progress: t,
                  opacity: opacity.clamp(0.0, 1.0),
                  borderRadius: widget.borderRadius,
                  beamColor: widget.beamColor,
                  strokeWidth: widget.strokeWidth,
                ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _BorderBeamPainter extends CustomPainter {
  const _BorderBeamPainter({
    required this.progress,
    required this.opacity,
    required this.borderRadius,
    required this.beamColor,
    required this.strokeWidth,
  });

  final double progress;
  final double opacity;
  final BorderRadius borderRadius;
  final Color beamColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect).deflate(strokeWidth / 2);
    final angle = progress * math.pi * 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = SweepGradient(
        startAngle: 0.0,
        endAngle: math.pi * 2,
        transform: GradientRotation(angle),
        colors: [
          Colors.transparent,
          beamColor.withValues(alpha: 0.0),
          beamColor.withValues(alpha: 0.85 * opacity),
          Colors.white.withValues(alpha: 0.9 * opacity),
          beamColor.withValues(alpha: 0.0),
          Colors.transparent,
        ],
        stops: const [0.0, 0.72, 0.86, 0.92, 0.98, 1.0],
      ).createShader(rect);

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _BorderBeamPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.opacity != opacity ||
        oldDelegate.beamColor != beamColor;
  }
}
