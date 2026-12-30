import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'curves.dart';

/// Segmented radial tick-mark progress gauge with smooth clockwise animation,
/// centered tabular percentage readout, and optional active-tip accent glow.
class RadialTickGauge extends StatelessWidget {
  const RadialTickGauge({
    super.key,
    required this.progress,
    this.size = 120.0,
    this.tickCount = 44,
    this.tickLength = 13.0,
    this.tickWidth = 2.6,
    this.activeColor = const Color(0xFFFF5A1F),
    this.inactiveColor,
    this.duration = const Duration(milliseconds: 360),
    this.curve = MotionCurves.easeOutExpo,
    this.showTipBadge = false,
    this.centerBuilder,
  });

  /// Normalized progress value from `0.0` to `1.0`.
  final double progress;
  final double size;
  final int tickCount;
  final double tickLength;
  final double tickWidth;
  final Color activeColor;
  final Color? inactiveColor;
  final Duration duration;
  final Curve curve;

  /// Displays a subtle glowing marker on the leading active tick.
  final bool showTipBadge;

  /// Optional custom widget placed inside the ring; defaults to a tabular `%`.
  final Widget Function(BuildContext context, double animatedProgress)?
      centerBuilder;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor = inactiveColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.12)
            : Colors.black.withValues(alpha: 0.09));
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: clamped),
      duration: disableAnim ? Duration.zero : duration,
      curve: curve,
      builder: (context, value, _) {
        final pct = (value * 100).round();
        return Semantics(
          label: '$pct percent',
          excludeSemantics: centerBuilder == null,
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: Size.square(size),
                  painter: _RadialTickPainter(
                    progress: value,
                    tickCount: tickCount,
                    tickLength: tickLength,
                    tickWidth: tickWidth,
                    activeColor: activeColor,
                    inactiveColor: trackColor,
                    showTipBadge: showTipBadge,
                  ),
                ),
                if (centerBuilder != null)
                  centerBuilder!(context, value)
                else
                  Text(
                    '$pct%',
                    style: TextStyle(
                      fontSize: size * 0.21,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.6,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RadialTickPainter extends CustomPainter {
  const _RadialTickPainter({
    required this.progress,
    required this.tickCount,
    required this.tickLength,
    required this.tickWidth,
    required this.activeColor,
    required this.inactiveColor,
    required this.showTipBadge,
  });

  final double progress;
  final int tickCount;
  final double tickLength;
  final double tickWidth;
  final Color activeColor;
  final Color inactiveColor;
  final bool showTipBadge;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = (size.shortestSide / 2) - 4.0;
    final innerRadius = outerRadius - tickLength;
    final activeTicks = (progress * tickCount).round().clamp(0, tickCount);

    final paint = Paint()
      ..strokeWidth = tickWidth
      ..strokeCap = StrokeCap.round;

    const startAngle = -math.pi / 2;
    final step = (math.pi * 2) / tickCount;

    for (var i = 0; i < tickCount; i++) {
      final angle = startAngle + (i * step);
      final isActive = i < activeTicks;
      if (isActive) {
        final t = activeTicks <= 1 ? 1.0 : i / (activeTicks - 1);
        paint.color = Color.lerp(
          activeColor.withValues(alpha: 0.62),
          activeColor,
          t,
        )!;
      } else {
        paint.color = inactiveColor;
      }

      final cosA = math.cos(angle);
      final sinA = math.sin(angle);
      final p1 = Offset(
        center.dx + innerRadius * cosA,
        center.dy + innerRadius * sinA,
      );
      final p2 = Offset(
        center.dx + outerRadius * cosA,
        center.dy + outerRadius * sinA,
      );
      canvas.drawLine(p1, p2, paint);
    }

    if (showTipBadge && activeTicks > 0) {
      final tipAngle = startAngle + ((activeTicks - 1) * step);
      final midRadius = (innerRadius + outerRadius) / 2;
      final tipCenter = Offset(
        center.dx + midRadius * math.cos(tipAngle),
        center.dy + midRadius * math.sin(tipAngle),
      );
      canvas.drawCircle(
        tipCenter,
        tickWidth * 2.4,
        Paint()..color = activeColor.withValues(alpha: 0.24),
      );
      canvas.drawCircle(
        tipCenter,
        tickWidth * 1.3,
        Paint()..color = activeColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RadialTickPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.tickCount != tickCount ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.inactiveColor != inactiveColor ||
        oldDelegate.showTipBadge != showTipBadge;
  }
}
