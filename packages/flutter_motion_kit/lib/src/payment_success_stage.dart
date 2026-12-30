import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'curves.dart';
import 'springs.dart';

/// Key/value receipt item rendered inside [TransactionSuccessStage].
@immutable
class ReceiptSummaryRow {
  const ReceiptSummaryRow({required this.label, required this.value});

  final String label;
  final String value;
}

/// Celebratory transaction confirmation layout with curved accent header,
/// one-shot confetti/sparkle burst, spring-popped check badge, animated goal
/// bar, summary card, and primary pill CTA.
class TransactionSuccessStage extends StatefulWidget {
  const TransactionSuccessStage({
    super.key,
    required this.title,
    required this.amountText,
    required this.subtitle,
    required this.onDone,
    this.doneLabel = 'Done',
    this.accentColor = const Color(0xFFFF5A1F),
    this.badgeIcon = Icons.check_rounded,
    this.progressLabel,
    this.progress,
    this.summaryRows = const [],
  });

  final String title;
  final String amountText;
  final String subtitle;
  final VoidCallback onDone;
  final String doneLabel;
  final Color accentColor;
  final IconData badgeIcon;
  final String? progressLabel;
  final double? progress;
  final List<ReceiptSummaryRow> summaryRows;

  @override
  State<TransactionSuccessStage> createState() =>
      _TransactionSuccessStageState();
}

class _TransactionSuccessStageState extends State<TransactionSuccessStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burst;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _burst = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _burst.value = 1.0;
    } else {
      _burst.forward();
    }
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark
        ? Colors.white.withValues(alpha: 0.62)
        : Colors.black.withValues(alpha: 0.56);
    final cardSurface = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.black.withValues(alpha: 0.035);
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 156,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Positioned.fill(
                bottom: 24,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  child: CustomPaint(
                    painter: _CurvedCelebrationPainter(
                      accentColor: widget.accentColor,
                      progress: _burst,
                    ),
                  ),
                ),
              ),
              AnimatedBuilder(
                animation: _burst,
                builder: (context, child) {
                  final scale = disableAnim
                      ? 1.0
                      : MotionCurves.easeOutExpo
                          .transform((_burst.value * 1.4).clamp(0.0, 1.0));
                  return Transform.scale(
                      scale: 0.55 + (0.45 * scale), child: child);
                },
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white : const Color(0xFF17171B),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.22),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(
                    widget.badgeIcon,
                    color: isDark ? const Color(0xFF17171B) : Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          widget.title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: muted,
          ),
        ),
        const SizedBox(height: 6),
        FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              widget.amountText,
              style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.0,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            )),
        const SizedBox(height: 4),
        Text(
          widget.subtitle,
          style: TextStyle(fontSize: 13, color: muted),
        ),
        if (widget.progress != null) ...[
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.progressLabel ?? 'Progress',
                style: TextStyle(fontSize: 12, color: muted),
              ),
              Text(
                '${(widget.progress!.clamp(0.0, 1.0) * 100).round()}%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: widget.progress!.clamp(0.0, 1.0)),
              duration: disableAnim
                  ? Duration.zero
                  : const Duration(milliseconds: 520),
              curve: MotionCurves.easeOutExpo,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 7,
                  backgroundColor: isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.black.withValues(alpha: 0.08),
                  valueColor: AlwaysStoppedAnimation<Color>(widget.accentColor),
                );
              },
            ),
          ),
        ],
        if (widget.summaryRows.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: cardSurface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                for (var i = 0; i < widget.summaryRows.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.summaryRows[i].label,
                        style: TextStyle(fontSize: 13, color: muted),
                      ),
                      Flexible(
                          child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                widget.summaryRows[i].value,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ))),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: SpringPress(
            onTap: widget.onDone,
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: widget.accentColor,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Center(
                child: Text(
                  widget.doneLabel,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CurvedCelebrationPainter extends CustomPainter {
  _CurvedCelebrationPainter({
    required this.accentColor,
    required this.progress,
  }) : super(repaint: progress);

  final Color accentColor;
  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final t = MotionCurves.easeOutExpo.transform(progress.value);

    // Curved header wash
    final path = Path()
      ..lineTo(0, size.height * 0.85)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.52,
        size.width,
        size.height * 0.85,
      )
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accentColor.withValues(alpha: 0.92),
            accentColor.withValues(alpha: 0.72),
          ],
        ).createShader(Offset.zero & size),
    );

    // Subtle confetti & sparkle dots expanding cleanly from center
    final origin = Offset(size.width / 2, size.height * 0.55);
    const confettiColors = [
      Colors.white,
      Color(0xFFFDE047),
      Color(0xFF93C5FD),
      Color(0xFF6EE7B7),
    ];

    for (var i = 0; i < 12; i++) {
      final angle = (i / 12) * math.pi * 2;
      final radius = (26.0 + (i % 3) * 18.0) * t;
      final pos = Offset(
        origin.dx + math.cos(angle) * radius * 1.45,
        origin.dy + math.sin(angle) * radius * 0.75,
      );
      final alpha = (1.0 - (t * 0.35)).clamp(0.0, 1.0);
      canvas.drawCircle(
        pos,
        i.isEven ? 3.2 : 2.2,
        Paint()
          ..color = confettiColors[i % confettiColors.length]
              .withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CurvedCelebrationPainter oldDelegate) {
    return oldDelegate.accentColor != accentColor;
  }
}
