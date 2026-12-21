import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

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
      DueUrgency.critical => FolioColors.crimson,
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

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Hero(
        tag: 'loan_card_${loan.id}',
        child: Material(
          type: MaterialType.transparency,
          child: Container(
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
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
                cornerRadius: 22,
                isCompact: false,
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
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
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.4,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                loan.loanName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: skin.textColor,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: urgencyColor.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: urgencyColor.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            statusLabel,
                            style: TextStyle(
                              color: skin.textColor,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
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
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              Text(
                                CurrencyFormatter.formatInr(loan.emiAmount),
                                style: TextStyle(
                                  color: skin.textColor,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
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
                                color:
                                    skin.subtleTextColor.withValues(alpha: 0.8),
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                              ),
                            ),
                            Text(
                              DueDateUtils.formatShort(nextDebit),
                              style: TextStyle(
                                color: skin.textColor,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 5.5,
                        backgroundColor: Colors.black.withValues(alpha: 0.28),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          completed ? FolioColors.emerald : skin.accentColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Text(
                          '${loan.paidEmis} / ${loan.totalEmis} EMIs paid (${(progress * 100).round()}%)',
                          style: TextStyle(
                            color: skin.subtleTextColor,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const Spacer(),
                        if (!completed)
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.mediumImpact();
                              onTogglePaid();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5.5,
                              ),
                              decoration: BoxDecoration(
                                color: loan.isPaidThisMonth
                                    ? FolioColors.emerald
                                    : Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: loan.isPaidThisMonth
                                      ? FolioColors.emerald
                                      : Colors.white.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    loan.isPaidThisMonth
                                        ? Icons.check_circle_rounded
                                        : Icons.check_rounded,
                                    size: 13.5,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    loan.isPaidThisMonth ? 'Paid' : 'Mark Paid',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (linkedBank != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: bankShort
                              ? FolioColors.crimson.withValues(alpha: 0.25)
                              : Colors.black.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: bankShort
                                ? FolioColors.crimson.withValues(alpha: 0.65)
                                : Colors.white.withValues(alpha: 0.14),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              bankShort
                                  ? Icons.warning_amber_rounded
                                  : Icons.account_balance_rounded,
                              size: 14,
                              color: bankShort
                                  ? const Color(0xFFFFB4B4)
                                  : skin.subtleTextColor,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                bankShort
                                    ? 'Low balance in ${linkedBank!.bankName} \u2022\u2022 ${linkedBank!.last4} (${CurrencyFormatter.formatInr(linkedBank!.currentBalance)})'
                                    : 'Auto-debit: ${linkedBank!.bankName} \u2022\u2022 ${linkedBank!.last4} (${CurrencyFormatter.formatCompact(linkedBank!.currentBalance)})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: bankShort
                                      ? const Color(0xFFFFDFDF)
                                      : skin.subtleTextColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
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
    );
  }
}
