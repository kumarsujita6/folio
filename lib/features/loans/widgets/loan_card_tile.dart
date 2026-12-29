import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../data/db/app_database.dart';

/// Sleek architectural obsidian/porcelain loan & EMI card matching Banks —
/// differentiated by a crisp glowing 4dp payoff progress bar (emerald /
/// champagne, zero purple), compact frosted auto-debit strip, and stadium
/// `Mark Paid` pill.
class LoanCardTile extends StatelessWidget {
  const LoanCardTile({
    super.key,
    required this.loan,
    this.linkedBank,
    required this.onTogglePaid,
    required this.onTap,
  });

  final LoanEntry loan;
  final BankAccountEntry? linkedBank;
  final VoidCallback onTogglePaid;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final completed = loan.paidEmis >= loan.totalEmis && loan.totalEmis > 0;
    final progress = loan.totalEmis > 0
        ? (loan.paidEmis / loan.totalEmis).clamp(0.0, 1.0)
        : 0.0;
    final urgency =
        !loan.isPaidThisMonth &&
            !completed &&
            DueDateUtils.emiDate(
              loan.emiDay,
              paid: false,
            ).isBefore(DateTime.now())
        ? DueUrgency.critical
        : DueDateUtils.urgencyFor(
            dueDay: loan.emiDay,
            isPaid: loan.isPaidThisMonth || completed,
          );
    final urgencyColor = switch (urgency) {
      DueUrgency.paid => context.folioSuccess,
      DueUrgency.critical => context.folioError,
      DueUrgency.warning => context.folioWarning,
      DueUrgency.normal => context.folioTextSecondary,
    };
    final barColor = completed || loan.isPaidThisMonth
        ? context.folioSuccess
        : context.folioChampagne;
    final nextDebit = DueDateUtils.emiDate(
      loan.emiDay,
      paid: loan.isPaidThisMonth,
    );
    final statusLabel = completed
        ? 'Completed'
        : DueDateUtils.loanStatusLabel(
            emiDay: loan.emiDay,
            isPaid: loan.isPaidThisMonth,
          );
    final bankShort =
        !loan.isPaidThisMonth &&
        !completed &&
        linkedBank != null &&
        linkedBank!.currentBalance < loan.emiAmount;

    return FolioBubbleTap(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: Hero(
          tag: 'loan_card_${loan.id}',
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              margin: const EdgeInsets.only(bottom: FolioSpacing.sm),
              padding: const EdgeInsets.all(FolioSpacing.md + 2),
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
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${loan.lenderName.toUpperCase()} \u00B7 ${loan.loanType.toUpperCase()}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: context.folioTextMuted,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                letterSpacing: FolioTypography.trackingPx(
                                  10,
                                  FolioTypography.microLabelTrackingEm,
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              loan.loanName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: context.folioTextPrimary,
                                fontSize: 16.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.25,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: FolioSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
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
                        child: Text(
                          statusLabel,
                          style: TextStyle(
                            color: urgencyColor,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ).tabular,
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
                              'MONTHLY EMI',
                              style: TextStyle(
                                color: context.folioTextMuted,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                letterSpacing: FolioTypography.trackingPx(
                                  10,
                                  FolioTypography.microLabelTrackingEm,
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              CurrencyFormatter.formatInr(loan.emiAmount),
                              style: TextStyle(
                                color: context.folioTextPrimary,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.7,
                              ).tabular,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'NEXT DEBIT',
                            style: TextStyle(
                              color: context.folioTextMuted,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: FolioTypography.trackingPx(
                                10,
                                FolioTypography.microLabelTrackingEm,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            DueDateUtils.formatShort(nextDebit),
                            style: TextStyle(
                              color: context.folioTextPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ).tabular,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: FolioSpacing.md),
                  // Crisp glowing 4dp progress bar (emerald / champagne)
                  SizedBox(
                    height: 4,
                    width: double.infinity,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : Colors.black.withValues(alpha: 0.07),
                              borderRadius: BorderRadius.circular(
                                FolioRadius.pill,
                              ),
                            ),
                          ),
                        ),
                        if (progress > 0)
                          FractionallySizedBox(
                            widthFactor: progress,
                            heightFactor: 1.0,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: barColor,
                                borderRadius: BorderRadius.circular(
                                  FolioRadius.pill,
                                ),
                                boxShadow: isDark
                                    ? [
                                        BoxShadow(
                                          color: barColor.withValues(
                                            alpha: 0.45,
                                          ),
                                          blurRadius: 8,
                                        ),
                                      ]
                                    : null,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: FolioSpacing.xs + 2),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${loan.paidEmis} / ${loan.totalEmis} EMIs \u00B7 ${(progress * 100).round()}%',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: context.folioTextSecondary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ).tabular,
                        ),
                      ),
                      if (!completed) ...[
                        const SizedBox(width: FolioSpacing.xs),
                        FolioBubbleTap(
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.mediumImpact();
                              onTogglePaid();
                            },
                            child: AnimatedContainer(
                              duration: FolioMotion.durationOf(
                                context,
                                FolioMotion.fast,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: loan.isPaidThisMonth
                                    ? FolioColors.emeraldLight
                                    : context.folioPrimaryCta,
                                borderRadius: BorderRadius.circular(
                                  FolioRadius.pill,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    loan.isPaidThisMonth
                                        ? LucideIcons.circleCheck
                                        : LucideIcons.check,
                                    size: 13,
                                    color: loan.isPaidThisMonth
                                        ? Colors.white
                                        : context.folioOnPrimaryCta,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    loan.isPaidThisMonth ? 'Paid' : 'Mark Paid',
                                    style: TextStyle(
                                      color: loan.isPaidThisMonth
                                          ? Colors.white
                                          : context.folioOnPrimaryCta,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (linkedBank != null) ...[
                    const SizedBox(height: FolioSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: FolioSpacing.sm,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: bankShort
                            ? context.folioError.withValues(
                                alpha: isDark ? 0.14 : 0.09,
                              )
                            : context.folioSurface2,
                        borderRadius: BorderRadius.circular(FolioRadius.sm),
                        border: Border.all(
                          color: bankShort
                              ? context.folioError.withValues(alpha: 0.35)
                              : context.folioBorder,
                          width: FolioBorders.hairline,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            bankShort
                                ? LucideIcons.triangleAlert
                                : LucideIcons.landmark,
                            size: 13.5,
                            color: bankShort
                                ? context.folioError
                                : context.folioTextMuted,
                          ),
                          const SizedBox(width: FolioSpacing.xs),
                          Expanded(
                            child: Text(
                              bankShort
                                  ? 'Low balance \u00B7 ${linkedBank!.bankName} \u2022\u2022 ${linkedBank!.last4} (${CurrencyFormatter.formatCompact(linkedBank!.currentBalance)})'
                                  : '${linkedBank!.bankName} \u2022\u2022 ${linkedBank!.last4} \u00B7 ${CurrencyFormatter.formatCompact(linkedBank!.currentBalance)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: bankShort
                                    ? context.folioError
                                    : context.folioTextSecondary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                              ).tabular,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
