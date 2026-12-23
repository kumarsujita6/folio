import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Shared 120Hz motion tokens and bubbly spring physics used across Folio.
/// Always respects [MediaQuery.disableAnimationsOf].
abstract final class FolioMotion {
  /// Organic, lively, slightly bouncy spring for tab pills, switches,
  /// press-release rebounds, and badge pops.
  static const SpringDescription bubbleSpring = SpringDescription(
    mass: 1.0,
    stiffness: 420.0,
    damping: 24.0,
  );

  /// Zero-slop smooth settle spring for card swaps, sheets, and the
  /// Samsung Wallet cascade stack.
  static const SpringDescription crispSpring = SpringDescription(
    mass: 1.0,
    stiffness: 380.0,
    damping: 32.0,
  );

  /// Alias retained for existing call sites.
  static const SpringDescription spring = crispSpring;

  /// Primary Samsung Wallet-style cascade stack spring (snappy, zero wobble).
  static const SpringDescription cascadeSpring = SpringDescription(
    mass: 1.0,
    stiffness: 360.0,
    damping: 30.0,
  );

  static const Duration fast = Duration(milliseconds: 200);
  static const Duration standard = Duration(milliseconds: 300);
  static const Duration weighted = Duration(milliseconds: 380);
  static const Duration ambientCrossfade = Duration(milliseconds: 450);
  static const Duration staggerStep = Duration(milliseconds: 35);
  static const Duration entryDuration = Duration(milliseconds: 480);
  static const Duration trayDuration = Duration(milliseconds: 220);
  static const Duration toastExitDuration = Duration(milliseconds: 160);

  static const Curve easeOut = Curves.easeOutCubic;
  static const Curve easeInOut = Curves.easeInOutQuart;
  static const Curve cascadeCurve = Curves.easeOutQuart;
  static const Curve toastExitCurve = Curves.easeInCubic;

  static Duration durationOf(BuildContext context, Duration target) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : target;
  }

  static Curve curveOf(BuildContext context, Curve target) {
    return MediaQuery.disableAnimationsOf(context) ? Curves.linear : target;
  }
}

/// Soft vertical fade-and-rise entrance with optional stagger index.
class FolioStaggerEntrance extends StatefulWidget {
  const FolioStaggerEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.offsetY = 14.0,
  });

  final Widget child;
  final int index;
  final double offsetY;

  @override
  State<FolioStaggerEntrance> createState() => _FolioStaggerEntranceState();
}

class _FolioStaggerEntranceState extends State<FolioStaggerEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: FolioMotion.weighted,
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: FolioMotion.easeOut);
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: FolioMotion.easeOut));

    final delayMs = math.min(widget.index * 35, 245);
    if (delayMs == 0) {
      _ctrl.forward();
    } else {
      Future.delayed(Duration(milliseconds: delayMs), () {
        if (mounted) _ctrl.forward();
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) => Opacity(
        opacity: _fade.value,
        child: Transform.translate(
          offset: _slide.value,
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}

/// Subtle celebratory emerald ring-burst + micro-particles triggered when
/// marking a card or loan EMI as Paid.
class FolioPaidBurstOverlay extends StatefulWidget {
  const FolioPaidBurstOverlay({
    super.key,
    required this.triggerKey,
    required this.child,
    this.color = const Color(0xFF34D399),
  });

  final Object triggerKey;
  final Widget child;
  final Color color;

  @override
  State<FolioPaidBurstOverlay> createState() => _FolioPaidBurstOverlayState();
}

class _FolioPaidBurstOverlayState extends State<FolioPaidBurstOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
  }

  @override
  void didUpdateWidget(covariant FolioPaidBurstOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.triggerKey != widget.triggerKey &&
        widget.triggerKey == true &&
        !MediaQuery.disableAnimationsOf(context)) {
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (context, _) {
                if (_ctrl.value == 0 || _ctrl.value == 1) {
                  return const SizedBox.shrink();
                }
                return CustomPaint(
                  painter: _RingBurstPainter(
                    progress: _ctrl.value,
                    color: widget.color,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _RingBurstPainter extends CustomPainter {
  const _RingBurstPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final eased = Curves.easeOutCubic.transform(progress);
    final alpha = (1.0 - progress).clamp(0.0, 1.0);
    final center = Offset(size.width / 2, size.height / 2);

    final ringR = (size.shortestSide * 0.55) + eased * 24;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: size.width + eased * 22,
          height: size.height + eased * 18,
        ),
        Radius.circular((size.height * 0.5) + eased * 6),
      ),
      Paint()
        ..color = color.withValues(alpha: alpha * 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 * (1.0 - eased * 0.6),
    );

    final dotPaint = Paint()..color = color.withValues(alpha: alpha * 0.9);
    const count = 8;
    for (var i = 0; i < count; i++) {
      final angle = (math.pi * 2 / count) * i + 0.25;
      final dist = ringR * (0.85 + (i.isEven ? 0.35 : 0.18));
      final dx = center.dx + math.cos(angle) * (size.width * 0.44 + eased * 18);
      final dy = center.dy + math.sin(angle) * (size.height * 0.55 + eased * 20);
      if (dist > 0) {
        canvas.drawCircle(Offset(dx, dy), 2.8 * (1.0 - eased * 0.5), dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RingBurstPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

/// Tactile bubbly press wrapper (`1.0 -> 0.94` over `90ms`, rebounding via
/// [FolioMotion.bubbleSpring] on release with subtle selection haptics).
/// Uses a passive [Listener] so it never competes with vertical scroll views
/// or the Samsung Wallet cascade pull-down gesture.
class FolioBubbleTap extends StatefulWidget {
  const FolioBubbleTap({
    super.key,
    required this.child,
    this.pressedScale = 0.94,
    this.enabled = true,
    this.enableHaptic = true,
  });

  final Widget child;
  final double pressedScale;
  final bool enabled;
  final bool enableHaptic;

  @override
  State<FolioBubbleTap> createState() => _FolioBubbleTapState();
}

class _FolioBubbleTapState extends State<FolioBubbleTap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _pressed = false;
  int? _pointerId;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      value: 1.0,
      lowerBound: 0.85,
      upperBound: 1.12,
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _pressDown(PointerDownEvent event) {
    if (!widget.enabled || _pointerId != null) return;
    _pointerId = event.pointer;
    _pressed = true;
    if (widget.enableHaptic) {
      HapticFeedback.selectionClick();
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _ctrl.value = widget.pressedScale;
      return;
    }
    _ctrl.animateTo(
      widget.pressedScale,
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOutCubic,
    );
  }

  void _release(PointerEvent event) {
    if (event.pointer != _pointerId) return;
    _pointerId = null;
    if (!_pressed) return;
    _pressed = false;
    if (MediaQuery.disableAnimationsOf(context)) {
      _ctrl.value = 1.0;
      return;
    }
    _ctrl.animateWith(
      SpringSimulation(FolioMotion.bubbleSpring, _ctrl.value, 1.0, 0.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _pressDown,
      onPointerUp: _release,
      onPointerCancel: _release,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, child) => Transform.scale(
          scale: _ctrl.value,
          alignment: Alignment.center,
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Backward-compatible wrapper powered by [FolioBubbleTap] with subtle scale.
class FolioPressScale extends StatelessWidget {
  const FolioPressScale({
    super.key,
    required this.child,
    this.pressedScale = 0.94,
    this.enabled = true,
    this.enableHaptic = false,
  });

  final Widget child;
  final double pressedScale;
  final bool enabled;
  final bool enableHaptic;

  @override
  Widget build(BuildContext context) {
    return FolioBubbleTap(
      pressedScale: pressedScale,
      enabled: enabled,
      enableHaptic: enableHaptic,
      child: child,
    );
  }
}
