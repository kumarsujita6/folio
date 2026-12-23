import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/ui/folio_toast.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../data/db/app_database.dart';
import '../domain/billing_cycle_utils.dart';

/// Quick actions row beneath the active hero card:
/// Urgency pill, Due amount/date, "Copy \u20B9", smart "Pay" (UPI Quick-Pay),
/// and morphing emerald checkmark "Mark Paid" with celebratory ring-burst.
class CardActionBar extends StatelessWidget {
  const CardActionBar({
    super.key,
    required this.card,
    required this.onTogglePaid,
    required this.onOpenDetail,
    this.onPayTap,
    this.latestStatement,
  });

  final CreditCardEntry card;
  final VoidCallback onTogglePaid;
  final VoidCallback onOpenDetail;
  final VoidCallback? onPayTap;
  final StatementEntry? latestStatement;

  @override
  Widget build(BuildContext context) {
    final cycle = BillingCycleUtils.resolveCardCycle(
      card,
      latestStatement: latestStatement,
    );
    final remaining = cycle.remainingDue;
    final isEffectivelyPaid = cycle.isPaid;
    final dueDate = cycle.dueDate;
    final urgency = cycle.urgency;
    final statusLabel = cycle.statusLabel;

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
        borderRadius: BorderRadius.circular(FolioRadius.lg),
        border: Border.all(
          color: context.folioBorder,
          width: FolioBorders.hairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: FolioSpacing.sm,
                      vertical: FolioSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: urgencyColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(FolioRadius.pill),
                      border: Border.all(
                        color: urgencyColor.withValues(alpha: 0.32),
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
                        const SizedBox(width: FolioSpacing.xs),
                        Flexible(
                          child: Text(
                            statusLabel,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: urgencyColor,
                              fontSize: 11.5,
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
              FolioPressScale(
                child: TextButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    onOpenDetail();
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: FolioSpacing.xs,
                      vertical: FolioSpacing.xxs,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
                      const SizedBox(width: FolioSpacing.xxs),
                      Icon(
                        LucideIcons.chevronRight,
                        size: 15,
                        color: context.folioTextSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: FolioSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEffectivelyPaid ? 'STATEMENT TOTAL' : 'REMAINING DUE',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: FolioSpacing.xxs),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        CurrencyFormatter.formatInr(
                          isEffectivelyPaid ? card.totalDue : remaining,
                        ),
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          color: isEffectivelyPaid
                              ? context.folioSuccess
                              : context.folioTextPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          letterSpacing: FolioTypography.trackingPx(24, -0.025),
                        ).tabular,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: FolioSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'DUE DATE',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: FolioSpacing.xxs),
                  Text(
                    DueDateUtils.formatShort(dueDate),
                    style: TextStyle(
                      color: cycle.isOverdue
                          ? context.folioError
                          : context.folioTextPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ).tabular,
                  ),
                  if (isEffectivelyPaid)
                    Text(
                      cycle.nextBillLabel,
                      style: TextStyle(
                        color: context.folioTextMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ).tabular,
                    )
                  else if (card.minDue > 0)
                    Text(
                      'Min ${CurrencyFormatter.formatInr(card.minDue)}',
                      style: TextStyle(
                        color: context.folioTextMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ).tabular,
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: FolioSpacing.md),
          Row(
            children: [
              // Compact Copy \u20B9 icon button
              FolioPressScale(
                child: IconButton.outlined(
                  tooltip: 'Copy \u20B9',
                  onPressed: () async {
                    final copyVal = CurrencyFormatter.formatForClipboard(
                      isEffectivelyPaid ? card.totalDue : remaining,
                    );
                    await Clipboard.setData(ClipboardData(text: copyVal));
                    if (context.mounted) {
                      FolioToast.success(
                        context,
                        'Copied \u20B9$copyVal for ${card.bankName} \u2022\u2022 ${card.last4}',
                      );
                    }
                  },
                  style: IconButton.styleFrom(
                    side: BorderSide(
                      color: context.folioBorder,
                      width: FolioBorders.hairline,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(FolioRadius.sm),
                    ),
                    minimumSize: const Size(44, 44),
                  ),
                  icon: const Icon(LucideIcons.copy, size: 17),
                ),
              ),
              if (!isEffectivelyPaid && onPayTap != null) ...[
                const SizedBox(width: FolioSpacing.xs),
                FolioPressScale(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      onPayTap!();
                    },
                    icon: const Icon(LucideIcons.zap, size: 16),
                    label: const Text('Pay'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: context.folioAccent,
                      side: BorderSide(
                        color: context.folioAccent.withValues(alpha: 0.45),
                        width: FolioBorders.hairline,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: FolioSpacing.md,
                        vertical: FolioSpacing.sm,
                      ),
                      minimumSize: const Size(0, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(FolioRadius.sm),
                      ),
                      textStyle: const TextStyle(
                        fontFamily: FolioTypography.fontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(width: FolioSpacing.xs),
              // Morphing emerald checkmark Mark Paid button with burst effect
              Expanded(
                child: FolioPaidBurstOverlay(
                  triggerKey: card.isPaidThisCycle,
                  child: FolioPressScale(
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

class _MorphMarkPaidButton extends StatelessWidget {
  const _MorphMarkPaidButton({
    required this.isPaid,
    required this.onTap,
  });

  final bool isPaid;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = isPaid
        ? FolioColors.emeraldLight
        : (context.isDark
            ? FolioColors.darkTextPrimary
            : const Color(0xFF111318));
    final fgColor = isPaid
        ? Colors.white
        : (context.isDark ? Colors.black : Colors.white);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration:
            FolioMotion.durationOf(context, const Duration(milliseconds: 280)),
        curve: FolioMotion.curveOf(context, Curves.easeOutBack),
        height: 44,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(FolioRadius.sm),
          boxShadow: isPaid
              ? [
                  BoxShadow(
                    color: FolioColors.emerald.withValues(alpha: 0.30),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: FolioSpacing.xs),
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
                            size: 17,
                            color: Colors.white,
                          ),
                          SizedBox(width: FolioSpacing.xs),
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
                          Icon(LucideIcons.check, size: 17, color: fgColor),
                          const SizedBox(width: FolioSpacing.xs),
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
