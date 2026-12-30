// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import 'springs.dart';

/// Tactile precision horizontal ruler slider with major/minor tick marks,
/// spring snap-to-step physics, center needle, and haptic tick clicks.
class HorizontalRulerSlider extends StatefulWidget {
  const HorizontalRulerSlider({
    super.key,
    required this.min,
    required this.max,
    required this.value,
    required this.onChanged,
    this.step = 10.0,
    this.majorStep = 50.0,
    this.tickSpacing = 12.0,
    this.height = 72.0,
    this.accentColor = const Color(0xFFFF5A1F),
    this.tickColor,
    this.labelColor,
    this.enableHaptics = true,
    this.labelFormatter,
  }) : assert(max > min && step > 0);

  final double min;
  final double max;
  final double value;
  final ValueChanged<double> onChanged;
  final double step;
  final double majorStep;
  final double tickSpacing;
  final double height;
  final Color accentColor;
  final Color? tickColor;
  final Color? labelColor;
  final bool enableHaptics;
  final String Function(double value)? labelFormatter;

  @override
  State<HorizontalRulerSlider> createState() => _HorizontalRulerSliderState();
}

class _HorizontalRulerSliderState extends State<HorizontalRulerSlider>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late double _lastEmittedStep;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.value.clamp(widget.min, widget.max);
    _lastEmittedStep = _snap(initial);
    _controller = AnimationController.unbounded(vsync: this, value: initial);
  }

  @override
  void didUpdateWidget(covariant HorizontalRulerSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isDragging) {
      final target = widget.value.clamp(widget.min, widget.max);
      if ((target - _controller.value).abs() > 0.001) {
        _lastEmittedStep = _snap(target);
        if (MediaQuery.disableAnimationsOf(context)) {
          _controller.value = target;
        } else {
          _controller.animateWith(
            SpringSimulation(
              MotionSprings.crisp,
              _controller.value,
              target,
              0.0,
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _snap(double raw) {
    final steps = ((raw - widget.min) / widget.step).round();
    return (widget.min + steps * widget.step).clamp(widget.min, widget.max);
  }

  void _emitIfChanged(double raw) {
    final snapped = _snap(raw);
    if ((snapped - _lastEmittedStep).abs() > 0.0001) {
      _lastEmittedStep = snapped;
      if (widget.enableHaptics) {
        HapticFeedback.selectionClick();
      }
      widget.onChanged(snapped);
    }
  }

  void _onDragStart(DragStartDetails details) {
    _isDragging = true;
    _controller.stop();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    final deltaValue = (-details.delta.dx / widget.tickSpacing) * widget.step;
    final next = (_controller.value + deltaValue).clamp(widget.min, widget.max);
    _controller.value = next;
    _emitIfChanged(next);
  }

  void _onDragEnd(DragEndDetails details) {
    _isDragging = false;
    final velocityValue =
        (-(details.primaryVelocity ?? 0.0) / widget.tickSpacing) *
            widget.step *
            0.15;
    final projected =
        (_controller.value + velocityValue).clamp(widget.min, widget.max);
    final snapped = _snap(projected);
    _emitIfChanged(snapped);

    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = snapped;
    } else {
      _controller.animateWith(
        SpringSimulation(
          MotionSprings.crisp,
          _controller.value,
          snapped,
          0.0,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolvedTick = widget.tickColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.24)
            : Colors.black.withValues(alpha: 0.18));
    final resolvedLabel = widget.labelColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.50)
            : Colors.black.withValues(alpha: 0.45));

    return Semantics(
      slider: true,
      value: widget.labelFormatter?.call(_lastEmittedStep) ??
          _lastEmittedStep.toStringAsFixed(0),
      increasedValue: _snap(_lastEmittedStep + widget.step).toStringAsFixed(0),
      decreasedValue: _snap(_lastEmittedStep - widget.step).toStringAsFixed(0),
      onIncrease: () => _emitIfChanged(_lastEmittedStep + widget.step),
      onDecrease: () => _emitIfChanged(_lastEmittedStep - widget.step),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: _onDragStart,
        onHorizontalDragUpdate: _onDragUpdate,
        onHorizontalDragEnd: _onDragEnd,
        child: SizedBox(
          height: widget.height,
          width: double.infinity,
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (bounds) => const LinearGradient(
              colors: [
                Colors.transparent,
                Colors.white,
                Colors.white,
                Colors.transparent,
              ],
              stops: [0.0, 0.14, 0.86, 1.0],
            ).createShader(bounds),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return CustomPaint(
                  painter: _RulerPainter(
                    currentValue: _controller.value,
                    min: widget.min,
                    max: widget.max,
                    step: widget.step,
                    majorStep: widget.majorStep,
                    tickSpacing: widget.tickSpacing,
                    accentColor: widget.accentColor,
                    tickColor: resolvedTick,
                    labelColor: resolvedLabel,
                    labelFormatter: widget.labelFormatter,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _RulerPainter extends CustomPainter {
  const _RulerPainter({
    required this.currentValue,
    required this.min,
    required this.max,
    required this.step,
    required this.majorStep,
    required this.tickSpacing,
    required this.accentColor,
    required this.tickColor,
    required this.labelColor,
    required this.labelFormatter,
  });

  final double currentValue;
  final double min;
  final double max;
  final double step;
  final double majorStep;
  final double tickSpacing;
  final Color accentColor;
  final Color tickColor;
  final Color labelColor;
  final String Function(double value)? labelFormatter;

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final baselineY = size.height * 0.58;
    final totalSteps = ((max - min) / step).round();
    final majorEvery = (majorStep / step).round().clamp(1, 1000);

    final minorPaint = Paint()
      ..color = tickColor
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final majorPaint = Paint()
      ..color = tickColor.withValues(alpha: (tickColor.a * 1.6).clamp(0.0, 1.0))
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final visibleHalfSteps = (size.width / (2 * tickSpacing)).ceil() + 2;
    final centerStep = ((currentValue - min) / step).round();
    final startIdx = (centerStep - visibleHalfSteps).clamp(0, totalSteps);
    final endIdx = (centerStep + visibleHalfSteps).clamp(0, totalSteps);

    for (var i = startIdx; i <= endIdx; i++) {
      final v = min + (i * step);
      final dx = centerX + ((v - currentValue) / step) * tickSpacing;
      final isMajor = i % majorEvery == 0;
      final halfHeight = isMajor ? 15.0 : 8.5;

      canvas.drawLine(
        Offset(dx, baselineY - halfHeight),
        Offset(dx, baselineY + halfHeight * 0.45),
        isMajor ? majorPaint : minorPaint,
      );

      if (isMajor) {
        final text = labelFormatter?.call(v) ?? v.toStringAsFixed(0);
        final tp = TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              color: labelColor,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(dx - tp.width / 2, baselineY + 11));
      }
    }

    // Center accent indicator needle
    final needlePaint = Paint()
      ..color = accentColor
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(centerX, baselineY - 22),
      Offset(centerX, baselineY + 12),
      needlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RulerPainter oldDelegate) {
    return oldDelegate.currentValue != currentValue ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.tickColor != tickColor;
  }
}
