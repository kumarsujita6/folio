import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../data/db/app_database.dart';
import '../skins/procedural_card_widget.dart';

/// Sticky bottom `ALL (N)` mini-card thumbnail dock + `+ Add` button.
///
/// Thumbnails outside the currently active filter are visually softened
/// (`0.78` opacity) while staying fully tappable so every card is 1 tap away.
class CardDock extends StatelessWidget {
  const CardDock({
    super.key,
    required this.cards,
    required this.activeCardId,
    required this.onSelectCard,
    required this.onAddCard,
    this.filteredCardIds,
  });

  final List<CreditCardEntry> cards;
  final int? activeCardId;
  final Set<int>? filteredCardIds;
  final ValueChanged<int> onSelectCard;
  final VoidCallback onAddCard;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        color: context.folioSurface.withValues(alpha: 0.96),
        border: Border(top: BorderSide(color: context.folioBorder)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'ALL (${cards.length})',
                maxLines: 1,
                softWrap: false,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      letterSpacing: 1.2,
                    ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tap to select \u00B7 tap active for details',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: context.folioTextMuted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 54,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: cards.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 9),
              itemBuilder: (context, index) {
                if (index == cards.length) {
                  return _AddCardTile(onTap: onAddCard);
                }
                final card = cards[index];
                final isActive = card.id == activeCardId;
                final isInFilter = filteredCardIds == null ||
                    filteredCardIds!.contains(card.id);
                final rem = card.isPaidThisCycle
                    ? 0.0
                    : (card.totalDue - card.paidAmount)
                        .clamp(0.0, double.infinity);
                final urgency = DueDateUtils.urgencyFor(
                  dueDay: card.dueDay,
                  isPaid: card.isPaidThisCycle || rem <= 0,
                );
                final dotColor = switch (urgency) {
                  DueUrgency.paid => FolioColors.emerald,
                  DueUrgency.critical => FolioColors.crimson,
                  DueUrgency.warning => FolioColors.amber,
                  DueUrgency.normal => null,
                };

                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: ValueKey('dock_card_${card.id}'),
                    borderRadius: BorderRadius.circular(11),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onSelectCard(card.id);
                    },
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 180),
                      opacity: isActive || isInFilter ? 1.0 : 0.78,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: isActive
                                ? context.folioAccent
                                : Colors.transparent,
                            width: 1.6,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Stack(
                            children: [
                              ProceduralCardWidget(
                                skinId: card.skinId,
                                headerTitle: card.bankName,
                                subtitle: card.cardName,
                                last4: card.last4,
                                network: card.network,
                                compact: true,
                                cornerRadius: 8,
                              ),
                              if (dotColor != null)
                                Positioned(
                                  top: 5,
                                  right: 5,
                                  child: IgnorePointer(
                                    child: Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: dotColor,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.black
                                              .withValues(alpha: 0.6),
                                          width: 1,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AddCardTile extends StatelessWidget {
  const _AddCardTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.folioElevated,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: Container(
          width: 78,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: context.folioBorder),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_rounded, size: 18, color: context.folioAccent),
              const SizedBox(height: 1),
              Text(
                'Add',
                style: TextStyle(
                  color: context.folioTextPrimary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
