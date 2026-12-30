// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'curves.dart';
import 'sliding_pill_track.dart';
import 'springs.dart';

/// Immutable visual model for an account or card rendered inside [WalletPocketCarousel].
@immutable
class WalletPocketCard {
  const WalletPocketCard({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.last4,
    required this.gradientColors,
    required this.badgeLabel,
    this.badgeColor,
    this.icon = Icons.account_balance_rounded,
  });

  final String id;
  final String title;
  final String subtitle;
  final String last4;
  final List<Color> gradientColors;
  final String badgeLabel;
  final Color? badgeColor;
  final IconData icon;
}

/// Interactive card-in-wallet pocket selector with stitched leather pocket,
/// tuck-in linked animation, morphing clasp badge, and bank chip selector strip.
class WalletPocketCarousel extends StatelessWidget {
  const WalletPocketCarousel({
    super.key,
    required this.cards,
    required this.selectedIndex,
    required this.onSelected,
    this.isLinked = false,
    this.pocketLabel = 'folio',
    this.accentColor = const Color(0xFFFF5A1F),
    this.linkedColor = const Color(0xFF16A34A),
    this.pocketColor = const Color(0xFF1A2234),
  });

  final List<WalletPocketCard> cards;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool isLinked;
  final String pocketLabel;
  final Color accentColor;
  final Color linkedColor;
  final Color pocketColor;

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return const SizedBox.shrink();
    final activeIndex = selectedIndex.clamp(0, cards.length - 1);
    final activeCard = cards[activeIndex];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final animDuration =
        disableAnim ? Duration.zero : const Duration(milliseconds: 360);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragEnd: (details) {
            final v = details.primaryVelocity ?? 0;
            if (v < -160 && activeIndex < cards.length - 1) {
              HapticFeedback.selectionClick();
              onSelected(activeIndex + 1);
            } else if (v > 160 && activeIndex > 0) {
              HapticFeedback.selectionClick();
              onSelected(activeIndex - 1);
            }
          },
          child: SizedBox(
            height: 204,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                // Background peeking cards
                for (var i = 0; i < cards.length; i++)
                  _AnimatedPocketCard(
                    card: cards[i],
                    offsetIndex: i - activeIndex,
                    isLinked: isLinked && i == activeIndex,
                    duration: animDuration,
                  ),
                // Foreground stitched wallet pocket
                Positioned(
                  bottom: 0,
                  child: Container(
                    width: 286,
                    height: 112,
                    decoration: BoxDecoration(
                      color: pocketColor,
                      borderRadius: BorderRadius.circular(24),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color.lerp(pocketColor, Colors.white, 0.08)!,
                          pocketColor,
                          Color.lerp(pocketColor, Colors.black, 0.18)!,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.28),
                          blurRadius: 22,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: CustomPaint(
                      painter: _PocketStitchPainter(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                pocketLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.4,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            AnimatedContainer(
                              duration: animDuration,
                              curve: MotionCurves.easeOutExpo,
                              width: 52,
                              height: 36,
                              decoration: BoxDecoration(
                                color: isLinked ? linkedColor : accentColor,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        (isLinked ? linkedColor : accentColor)
                                            .withValues(alpha: 0.45),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: MorphIcon(
                                  icon: isLinked
                                      ? Icons.check_rounded
                                      : Icons.lock_open_rounded,
                                  stateKey: isLinked,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        AnimatedSwitcher(
          duration: animDuration,
          child: Column(
            key: ValueKey<String>('${activeCard.id}_$isLinked'),
            children: [
              Text(
                isLinked ? '${activeCard.title} linked' : activeCard.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${activeCard.subtitle} \u2022\u2022 ${activeCard.last4}',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.56)
                      : Colors.black.withValues(alpha: 0.54),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.045),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.05),
            ),
          ),
          child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List<Widget>.generate(cards.length, (index) {
                  final card = cards[index];
                  final selected = index == activeIndex;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: SpringPress(
                      onTap: () => onSelected(index),
                      child: AnimatedContainer(
                        duration: animDuration,
                        curve: MotionCurves.easeOutExpo,
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: selected
                              ? (isDark
                                  ? const Color(0xFF1F1F28)
                                  : Colors.white)
                              : Colors.transparent,
                          border: Border.all(
                            color: selected ? accentColor : Colors.transparent,
                            width: 2.0,
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            card.icon,
                            size: 18,
                            color: card.badgeColor ?? card.gradientColors.first,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              )),
        ),
      ],
    );
  }
}

class _AnimatedPocketCard extends StatelessWidget {
  const _AnimatedPocketCard({
    required this.card,
    required this.offsetIndex,
    required this.isLinked,
    required this.duration,
  });

  final WalletPocketCard card;
  final int offsetIndex;
  final bool isLinked;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final isCenter = offsetIndex == 0;
    final dx = offsetIndex * 185.0;
    final dy = isCenter ? (isLinked ? 32.0 : 12.0) : 28.0;
    final scale = isCenter ? (isLinked ? 0.96 : 1.0) : 0.88;
    final opacity = offsetIndex.abs() > 1 ? 0.0 : (isCenter ? 1.0 : 0.72);

    return AnimatedPositioned(
      duration: duration,
      curve: MotionCurves.easeOutExpo,
      bottom: 64 - dy,
      child: AnimatedOpacity(
        duration: duration,
        opacity: opacity,
        child: AnimatedContainer(
          duration: duration,
          curve: MotionCurves.easeOutExpo,
          transform: Matrix4.identity()
            ..translateByDouble(dx, 0.0, 0.0, 1.0)
            ..scaleByDouble(scale, scale, 1.0, 1.0),
          transformAlignment: Alignment.center,
          width: 248,
          height: 132,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: card.gradientColors,
            ),
            boxShadow: [
              BoxShadow(
                color: card.gradientColors.first.withValues(alpha: 0.32),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      card.badgeLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    card.icon,
                    color: Colors.white.withValues(alpha: 0.9),
                    size: 18,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      card.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '\u2022\u2022\u2022\u2022 ${card.last4}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PocketStitchPainter extends CustomPainter {
  const _PocketStitchPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    const inset = 8.0;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        inset,
        inset,
        size.width - inset * 2,
        size.height - inset * 2,
      ),
      const Radius.circular(18),
    );

    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      const dashLength = 5.0;
      const gapLength = 4.5;
      while (distance < metric.length) {
        final end = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PocketStitchPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
