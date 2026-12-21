import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../data/db/app_database.dart';
import '../skins/procedural_card_widget.dart';
import '../skins/tilt_card_wrapper.dart';

/// Interactive stacked wallet deck showing the active hero credit card with
/// 3D gyroscope tilt and up to 3 remaining cards fanned/peeking neatly below.
///
/// Gesture contract:
/// - Vertical drags are NOT captured here so parent scroll views always scroll smoothly.
/// - Horizontal drags cycle stacked cards cleanly.
/// - Card taps use [HitTestBehavior.translucent] so scroll immediately wins.
class StackedCardDeck extends StatelessWidget {
  const StackedCardDeck({
    super.key,
    required this.cards,
    required this.activeCardId,
    required this.onSelectCard,
    required this.onOpenDetail,
  });

  final List<CreditCardEntry> cards;
  final int activeCardId;
  final ValueChanged<int> onSelectCard;
  final ValueChanged<CreditCardEntry> onOpenDetail;

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return const SizedBox.shrink();

    final activeIdx = cards.indexWhere((c) => c.id == activeCardId);
    final safeIdx = activeIdx >= 0 ? activeIdx : 0;
    final activeCard = cards[safeIdx];

    final others = <CreditCardEntry>[
      ...cards.sublist(safeIdx + 1),
      ...cards.sublist(0, safeIdx),
    ];
    final peeking = others.take(3).toList();
    final animDur = FolioMotion.durationOf(context, FolioMotion.weighted);

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth;
        final cardHeight = cardWidth / kCardAspectRatio;
        const peekStep = 28.0;
        final totalHeight = cardHeight + (peeking.length * peekStep);

        return SizedBox(
          height: totalHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Fanned peeking cards underneath (back to front)
              for (int i = peeking.length - 1; i >= 0; i--)
                _buildPeekingCard(
                  context: context,
                  card: peeking[i],
                  depth: i + 1,
                  peekStep: peekStep,
                  cardWidth: cardWidth,
                ),

              // Active hero card on top: horizontal swipe only + translucent tap
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onOpenDetail(activeCard);
                  },
                  onHorizontalDragEnd: (details) {
                    if (cards.length < 2) return;
                    final vx = details.primaryVelocity ?? 0;
                    if (vx < -260) {
                      HapticFeedback.selectionClick();
                      onSelectCard(cards[(safeIdx + 1) % cards.length].id);
                    } else if (vx > 260) {
                      HapticFeedback.selectionClick();
                      onSelectCard(
                        cards[(safeIdx - 1 + cards.length) % cards.length].id,
                      );
                    }
                  },
                  child: AnimatedSwitcher(
                    duration: animDur,
                    switchInCurve: FolioMotion.curveOf(context, Curves.easeOutCubic),
                    switchOutCurve: FolioMotion.curveOf(context, Curves.easeInCubic),
                    transitionBuilder: (child, anim) => ScaleTransition(
                      scale: Tween<double>(begin: 0.95, end: 1.0).animate(anim),
                      child: FadeTransition(opacity: anim, child: child),
                    ),
                    child: TiltCardWrapper(
                      key: ValueKey(activeCard.id),
                      triggerShimmer: true,
                      builder: (context, tiltX, tiltY) {
                        final badge = _badgeFor(activeCard);
                        return Hero(
                          tag: 'credit_card_${activeCard.id}',
                          child: Material(
                            type: MaterialType.transparency,
                            child: ProceduralCardWidget(
                              skinId: activeCard.skinId,
                              headerTitle: activeCard.bankName,
                              subtitle: activeCard.cardName,
                              last4: activeCard.last4,
                              network: activeCard.network,
                              badgeText: badge.label,
                              badgeColor: badge.color,
                              tiltX: tiltX,
                              tiltY: tiltY,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPeekingCard({
    required BuildContext context,
    required CreditCardEntry card,
    required int depth,
    required double peekStep,
    required double cardWidth,
  }) {
    final scale = math.max(0.84, 1.0 - depth * 0.042);
    final topOffset = depth * peekStep;
    final horizontalInset = (cardWidth * (1.0 - scale)) / 2;
    final badge = _badgeFor(card);

    return AnimatedPositioned(
      duration: FolioMotion.durationOf(context, FolioMotion.standard),
      curve: FolioMotion.curveOf(context, FolioMotion.easeOut),
      top: topOffset,
      left: horizontalInset,
      right: horizontalInset,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          HapticFeedback.selectionClick();
          onSelectCard(card.id);
        },
        child: Opacity(
          opacity: (1.0 - depth * 0.14).clamp(0.55, 1.0),
          child: ProceduralCardWidget(
            skinId: card.skinId,
            headerTitle: card.bankName,
            subtitle: card.cardName,
            last4: card.last4,
            network: card.network,
            badgeText: badge.label,
            badgeColor: badge.color,
            showChip: false,
            cornerRadius: 18,
          ),
        ),
      ),
    );
  }

  ({String? label, Color? color}) _badgeFor(CreditCardEntry card) {
    final rem = card.isPaidThisCycle
        ? 0.0
        : (card.totalDue - card.paidAmount).clamp(0.0, double.infinity);
    if (card.isPaidThisCycle || rem <= 0) {
      return (label: 'PAID', color: FolioColors.emerald);
    }
    final urgency = DueDateUtils.urgencyFor(
      dueDay: card.dueDay,
      isPaid: false,
    );
    final days = DueDateUtils.daysUntilDue(card.dueDay);
    if (urgency == DueUrgency.critical) {
      return (
        label: days == 0 ? 'DUE TODAY' : '${days}D LEFT',
        color: FolioColors.crimson,
      );
    }
    if (urgency == DueUrgency.warning) {
      return (label: '${days}D LEFT', color: FolioColors.amber);
    }
    return (label: null, color: null);
  }
}
