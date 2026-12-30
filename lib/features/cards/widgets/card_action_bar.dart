import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../data/db/app_database.dart';
import '../../statements/parser/statement_text_utils.dart';
import '../domain/billing_cycle_utils.dart';

/// Unified, ultra-clean frosted glass action module directly beneath the hero
/// card dot indicator. Combines Status pill, Remaining Due + Min, Due Date +
/// Unbilled / `+ Log` mini chip, optional statement pill, and stadium action
/// buttons (Copy icon, frosted Pay pill, liquid white/obsidian Mark Paid pill).
class CardActionBar extends StatelessWidget {
  const CardActionBar({
    super.key,
    required this.card,
    required this.onTogglePaid,
    required this.onOpenDetail,
    this.onPayTap,
    this.onLogSpend,
    this.onOpenUnbilled,
    this.onOpenStatement,
    this.unbilledTotal = 0.0,
    this.latestStatement,
  });

  final CreditCardEntry card;
  final VoidCallback onTogglePaid;
  final VoidCallback onOpenDetail;
  final VoidCallback? onPayTap;
  final VoidCallback? onLogSpend;
  final VoidCallback? onOpenUnbilled;
  final VoidCallback? onOpenStatement;
  final double unbilledTotal;
  final StatementEntry? latestStatement;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final cycle = BillingCycleUtils.resolveCardCycle(
      card,
      latestStatement: latestStatement,
    );
    final remaining = cycle.remainingDue;
    final isEffectivelyPaid = cycle.isPaid && card.totalDue>0;
    final empty = card.totalDue<=0;
    final dueDate = cycle.dueDate;
    final urgency = cycle.urgency;
    final statusLabel = empty && card.billSource!='none' ? 'Zero due' : cycle.statusLabel;

    final urgencyColor = switch (urgency) {
      DueUrgency.paid => context.folioSuccess,
      DueUrgency.critical => context.folioError,
      DueUrgency.warning => context.folioWarning,
      DueUrgency.normal => context.folioTextSecondary,
    };

    return Container(
      padding: const EdgeInsets.all(FolioSpacing.md),
      decoration: BoxDecoration(
        color: context.folioSurface1,
        borderRadius: BorderRadius.circular(FolioRadius.card),
        border: Border.all(
          color: context.folioBorder,
          width: FolioBorders.hairline,
        ),
        boxShadow: context.folioCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (latestStatement != null && onOpenStatement != null) ...[
            _InlineStatementChip(
              statement: latestStatement!,
              onTap: onOpenStatement!,
            ),
            const SizedBox(height: FolioSpacing.sm),
          ],

          // Top row: Status pill + Details > link
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: FolioSpacing.sm - 2,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: urgencyColor.withValues(
                        alpha: isDark ? 0.14 : 0.10,
                      ),
                      borderRadius: BorderRadius.circular(FolioRadius.pill),
                      border: Border.all(
                        color: urgencyColor.withValues(
                          alpha: isDark ? 0.28 : 0.22,
                        ),
                        width: FolioBorders.hairline,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: urgencyColor,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            statusLabel,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: urgencyColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ).tabular,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: FolioSpacing.xs),
              FolioBubbleTap(
                child: InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onOpenDetail();
                  },
                  borderRadius: BorderRadius.circular(FolioRadius.pill),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: FolioSpacing.xs,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Details',
                          style: TextStyle(
                            color: context.folioTextSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          LucideIcons.chevronRight,
                          size: 14,
                          color: context.folioTextSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: FolioSpacing.sm + 2),

          // Middle split: Remaining Due on left; Due date + Unbilled / + Log on right
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      empty?'BILL STATUS':isEffectivelyPaid ? 'STATEMENT TOTAL' : 'REMAINING DUE',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        color: context.folioTextMuted,
                      ),
                    ),
                    const SizedBox(height: 3),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        empty ? (card.billSource=='none'?'Waiting':'Zero due') : CurrencyFormatter.formatInr(
                          isEffectivelyPaid ? card.totalDue : remaining,
                        ),
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          color: isEffectivelyPaid
                              ? context.folioSuccess
                              : context.folioTextPrimary,
                          fontSize: 27,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.9,
                          height: 1.08,
                        ).tabular,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      empty || isEffectivelyPaid
                          ? cycle.nextBillLabel
                          : (card.minDue > 0
                                ? 'Min ${CurrencyFormatter.formatInr(card.minDue)}'
                                : 'Due ${DueDateUtils.formatShort(dueDate)}'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.folioTextMuted,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ).tabular,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: FolioSpacing.sm),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      empty || isEffectivelyPaid ? 'Statement cycle' : 'Due ${DueDateUtils.formatShort(dueDate)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: cycle.isOverdue
                            ? context.folioError
                            : context.folioTextPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ).tabular,
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onOpenUnbilled,
                      child: Text(
                        'Unbilled ${CurrencyFormatter.formatCompact(unbilledTotal)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: context.folioTextSecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ).tabular,
                      ),
                    ),
                    if (onLogSpend != null) ...[
                      const SizedBox(height: 6),
                      FolioBubbleTap(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              onLogSpend!();
                            },
                            borderRadius: BorderRadius.circular(
                              FolioRadius.pill,
                            ),
                            child: Ink(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: context.folioSurface2,
                                borderRadius: BorderRadius.circular(
                                  FolioRadius.pill,
                                ),
                                border: Border.all(
                                  color: context.folioGlassBorder,
                                  width: FolioBorders.hairline,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    LucideIcons.plus,
                                    size: 12,
                                    color: context.folioTextPrimary,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    'Log',
                                    style: TextStyle(
                                      color: context.folioTextPrimary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: FolioSpacing.md),

          if(card.totalDue>0 && card.paidAmount>0 && remaining>0)...[
            LinearProgressIndicator(value:(card.paidAmount/card.totalDue).clamp(0.0,1.0),
              borderRadius:BorderRadius.circular(6),color:context.folioSuccess),
            const SizedBox(height:6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${CurrencyFormatter.formatInr(card.paidAmount)} paid',
                    style: Theme.of(context).textTheme.bodySmall!.tabular.copyWith(
                      color: context.folioSuccess,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${CurrencyFormatter.formatInr(card.totalDue)} statement',
                  style: Theme.of(context).textTheme.bodySmall!.tabular,
                ),
              ],
            ),
            if (card.minDue > 0 && card.paidAmount >= card.minDue) ...[
              const SizedBox(height: 2),
              Text(
                'Minimum ${CurrencyFormatter.formatInr(card.minDue)} covered \u00B7 ${CurrencyFormatter.formatInr(remaining)} remaining',
                style: Theme.of(context).textTheme.bodySmall!.tabular.copyWith(
                  color: context.folioTextSecondary,
                ),
              ),
            ],
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  LucideIcons.circleCheck,
                  size: 14,
                  color: context.folioSuccess,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${CurrencyFormatter.formatInr(card.paidAmount)} payment recorded',
                    style: Theme.of(context).textTheme.bodySmall!.tabular.copyWith(
                      color: context.folioSuccess,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height:12),
          ],
          if (remaining > 0 || isEffectivelyPaid)
            Row(
              children: [
                if (remaining > 0 && onPayTap != null) ...[
                  Expanded(
                    child: FolioBubbleTap(
                      child: FilledButton(
                        onPressed: onPayTap,
                        child: const FittedBox(child: Text('Pay Bill')),
                      ),
                    ),
                  ),
                  const SizedBox(width: FolioSpacing.xs),
                ],
                Expanded(
                  child: FolioPaidBurstOverlay(
                    triggerKey: card.isPaidThisCycle,
                    child: FolioBubbleTap(
                      child: _MorphMarkPaidButton(
                        isPaid: card.isPaidThisCycle,
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          onTogglePaid();
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _InlineStatementChip extends StatelessWidget {
  const _InlineStatementChip({required this.statement, required this.onTap});

  final StatementEntry statement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final month = StatementTextUtils.monthNameFromBillingMonth(
      statement.billingMonth,
    );
    final hasFees = statement.totalFees > 0;
    final accent = hasFees ? context.folioWarning : context.folioTextSecondary;

    return FolioBubbleTap(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(FolioRadius.pill),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: FolioSpacing.sm,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: context.isDark ? 0.12 : 0.09),
            borderRadius: BorderRadius.circular(FolioRadius.pill),
            border: Border.all(
              color: accent.withValues(alpha: context.isDark ? 0.26 : 0.20),
              width: FolioBorders.hairline,
            ),
          ),
          child: Row(
            children: [
              Icon(
                hasFees ? LucideIcons.triangleAlert : LucideIcons.sparkles,
                size: 13.5,
                color: accent,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  hasFees
                      ? '$month statement ready \u00B7 fees detected'
                      : '$month statement ready',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: accent,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(LucideIcons.chevronRight, size: 14, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}

class _MorphMarkPaidButton extends StatelessWidget {
  const _MorphMarkPaidButton({required this.isPaid, required this.onTap});

  final bool isPaid;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = isPaid ? FolioColors.emeraldLight : context.folioSurface2;
    final fgColor = isPaid ? Colors.white : context.folioTextPrimary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: FolioMotion.durationOf(
          context,
          const Duration(milliseconds: 280),
        ),
        curve: FolioMotion.curveOf(context, Curves.easeOutBack),
        height: 44,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(FolioRadius.pill),
          boxShadow: isPaid
              ? [
                  BoxShadow(
                    color: FolioColors.emerald.withValues(alpha: 0.28),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: FolioSpacing.sm),
            child: AnimatedSwitcher(
              duration: FolioMotion.durationOf(
                context,
                const Duration(milliseconds: 240),
              ),
              switchInCurve: FolioMotion.curveOf(context, Curves.easeOutBack),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: animation,
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: isPaid
                  ? const FittedBox(
                      key: ValueKey('paid'),
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.circleCheck,
                            size: 16,
                            color: Colors.white,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Paid \u00B7 Undo',
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    )
                  : FittedBox(
                      key: const ValueKey('unpaid'),
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(LucideIcons.check, size: 16, color: fgColor),
                          const SizedBox(width: 6),
                          Text(
                            'Mark Paid',
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              color: fgColor,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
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
  }
}
