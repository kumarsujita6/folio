import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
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
      padding: const EdgeInsets.fromLTRB(
        FolioSpacing.md,
        FolioSpacing.sm,
        FolioSpacing.md,
        FolioSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: context.folioSurface1.withValues(alpha: 0.96),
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
                style: Theme.of(context).textTheme.labelSmall?.tabular,
              ),
              const SizedBox(width: FolioSpacing.xs),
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
          const SizedBox(height: FolioSpacing.xs),
          SizedBox(
            height: 54,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: cards.length + 1,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: FolioSpacing.xs),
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
                  DueUrgency.critical => FolioColors.rose,
                  DueUrgency.warning => FolioColors.amber,
                  DueUrgency.normal => null,
                };

                return FolioPressScale(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      key: ValueKey('dock_card_${card.id}'),
                      borderRadius: BorderRadius.circular(FolioRadius.sm),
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
                            borderRadius: BorderRadius.circular(FolioRadius.sm),
                            border: Border.all(
                              color: isActive
                                  ? context.folioAccent
                                  : Colors.transparent,
                              width: 1.5,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(FolioRadius.xs),
                            child: Stack(
                              children: [
                                ProceduralCardWidget(
                                  skinId: card.skinId,
                                  headerTitle: card.bankName,
                                  subtitle: card.cardName,
                                  last4: card.last4,
                                  network: card.network,
                                  compact: true,
                                  cornerRadius: FolioRadius.xs,
                                ),
                                if (dotColor != null)
                                  Positioned(
                                    top: FolioSpacing.xxs,
                                    right: FolioSpacing.xxs,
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
    return FolioPressScale(
      child: Material(
        color: context.folioSurface2,
        borderRadius: BorderRadius.circular(FolioRadius.sm),
        child: InkWell(
          borderRadius: BorderRadius.circular(FolioRadius.sm),
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          child: Container(
            width: 78,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(FolioRadius.sm),
              border: Border.all(
                color: context.folioBorder,
                width: FolioBorders.hairline,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.plus, size: 17, color: context.folioAccent),
                const SizedBox(height: 2),
                Text(
                  'Add',
                  style: TextStyle(
                    color: context.folioTextPrimary,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
