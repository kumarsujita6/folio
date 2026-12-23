import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../data/db/app_database.dart';
import '../../cards/skins/card_skin.dart';
import '../../cards/skins/procedural_card_painter.dart';

/// Sleek horizontal vault-card tile for Loans & EMIs using the procedural
/// skin palette, EMI payoff progress bar, next debit date, and linked bank
/// account coverage warning.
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
    final skin = CardSkins.byId(loan.skinId);
    final completed = loan.paidEmis >= loan.totalEmis && loan.totalEmis > 0;
    final progress = loan.totalEmis > 0
        ? (loan.paidEmis / loan.totalEmis).clamp(0.0, 1.0)
        : 0.0;
    final urgency = DueDateUtils.urgencyFor(
      dueDay: loan.emiDay,
      isPaid: loan.isPaidThisMonth || completed,
    );
    final urgencyColor = switch (urgency) {
      DueUrgency.paid => FolioColors.emerald,
      DueUrgency.critical => FolioColors.rose,
      DueUrgency.warning => FolioColors.amber,
      DueUrgency.normal => context.folioTextSecondary,
    };
    final nextDebit = DueDateUtils.nextDueDate(loan.emiDay);
    final statusLabel = completed
        ? 'Completed'
        : DueDateUtils.loanStatusLabel(
            emiDay: loan.emiDay,
            isPaid: loan.isPaidThisMonth,
          );
    final bankShort = !loan.isPaidThisMonth &&
        !completed &&
        linkedBank != null &&
        linkedBank!.currentBalance < loan.emiAmount;

    return FolioPressScale(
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
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(FolioRadius.card),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.28),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                    spreadRadius: -6,
                  ),
                ],
              ),
              child: CustomPaint(
                painter: ProceduralCardPainter(
                  skin: skin,
                  cornerRadius: FolioRadius.card,
                  isCompact: false,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(FolioSpacing.lg),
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
                                    color: skin.subtleTextColor,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: FolioTypography.trackingPx(
                                      10.5,
                                      FolioTypography.microLabelTrackingEm,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: FolioSpacing.xxs),
                                Text(
                                  loan.loanName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: skin.textColor,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: FolioSpacing.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: FolioSpacing.xs,
                              vertical: FolioSpacing.xxs,
                            ),
                            decoration: BoxDecoration(
                              color: urgencyColor.withValues(alpha: 0.22),
                              borderRadius:
                                  BorderRadius.circular(FolioRadius.pill),
                              border: Border.all(
                                color: urgencyColor.withValues(alpha: 0.45),
                                width: FolioBorders.hairline,
                              ),
                            ),
                            child: Text(
                              statusLabel,
                              style: TextStyle(
                                color: skin.textColor,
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
                                    color: skin.subtleTextColor
                                        .withValues(alpha: 0.8),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: FolioTypography.trackingPx(
                                      10,
                                      FolioTypography.microLabelTrackingEm,
                                    ),
                                  ),
                                ),
                                Text(
                                  CurrencyFormatter.formatInr(loan.emiAmount),
                                  style: TextStyle(
                                    color: skin.textColor,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.4,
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
                                  color: skin.subtleTextColor
                                      .withValues(alpha: 0.8),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: FolioTypography.trackingPx(
                                    10,
                                    FolioTypography.microLabelTrackingEm,
                                  ),
                                ),
                              ),
                              Text(
                                DueDateUtils.formatShort(nextDebit),
                                style: TextStyle(
                                  color: skin.textColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ).tabular,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: FolioSpacing.md),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(FolioRadius.pill),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 6,
                          backgroundColor: Colors.black.withValues(alpha: 0.28),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            completed ? FolioColors.emerald : skin.accentColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: FolioSpacing.xs),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              '${loan.paidEmis} / ${loan.totalEmis} EMIs paid (${(progress * 100).round()}%)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: skin.subtleTextColor,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ).tabular,
                            ),
                          ),
                          const SizedBox(width: FolioSpacing.xs),
                          if (!completed)
                            GestureDetector(
                              onTap: () {
                                HapticFeedback.mediumImpact();
                                onTogglePaid();
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: FolioSpacing.sm,
                                  vertical: FolioSpacing.xxs,
                                ),
                                decoration: BoxDecoration(
                                  color: loan.isPaidThisMonth
                                      ? FolioColors.emeraldLight
                                      : Colors.white.withValues(alpha: 0.16),
                                  borderRadius:
                                      BorderRadius.circular(FolioRadius.pill),
                                  border: Border.all(
                                    color: loan.isPaidThisMonth
                                        ? FolioColors.emeraldLight
                                        : Colors.white.withValues(alpha: 0.35),
                                    width: FolioBorders.hairline,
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
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: FolioSpacing.xxs),
                                    Text(
                                      loan.isPaidThisMonth
                                          ? 'Paid'
                                          : 'Mark Paid',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (linkedBank != null) ...[
                        const SizedBox(height: FolioSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: FolioSpacing.sm,
                            vertical: FolioSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: bankShort
                                ? FolioColors.rose.withValues(alpha: 0.25)
                                : Colors.black.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(FolioRadius.xs),
                            border: Border.all(
                              color: bankShort
                                  ? FolioColors.rose.withValues(alpha: 0.6)
                                  : Colors.white.withValues(alpha: 0.14),
                              width: FolioBorders.hairline,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                bankShort
                                    ? LucideIcons.triangleAlert
                                    : LucideIcons.landmark,
                                size: 14,
                                color: bankShort
                                    ? const Color(0xFFFFC5CA)
                                    : skin.subtleTextColor,
                              ),
                              const SizedBox(width: FolioSpacing.xs),
                              Expanded(
                                child: Text(
                                  bankShort
                                      ? 'Low balance in ${linkedBank!.bankName} \u2022\u2022 ${linkedBank!.last4} (${CurrencyFormatter.formatInr(linkedBank!.currentBalance)})'
                                      : 'Auto-debit: ${linkedBank!.bankName} \u2022\u2022 ${linkedBank!.last4} (${CurrencyFormatter.formatCompact(linkedBank!.currentBalance)})',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: bankShort
                                        ? const Color(0xFFFFE4E6)
                                        : skin.subtleTextColor,
                                    fontSize: 11,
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
        ),
      ),
    );
  }
}
