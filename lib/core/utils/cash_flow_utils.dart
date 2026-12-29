import 'money.dart';
/// Coverage status comparing liquid bank balances to remaining monthly dues.
enum CashFlowStatus {
  /// Bank balance comfortably covers remaining dues (with buffer).
  covered,

  /// Bank balance covers dues but with less than 15% breathing room, or dues are 0 with 0 balance.
  tight,

  /// Bank balance is lower than remaining monthly dues.
  shortfall,
}

/// Aggregated month-end command-center math.
class CashFlowSummary {
  const CashFlowSummary({
    required this.totalCardDue,
    required this.totalCardPaid,
    required this.remainingCardDue,
    required this.totalLoanDue,
    required this.totalLoanPaid,
    required this.remainingLoanDue,
    required this.totalBankBalance,
    required this.unpaidCardCount,
    required this.unpaidLoanCount,
  });

  final double totalCardDue;
  final double totalCardPaid;
  final double remainingCardDue;
  final double totalLoanDue;
  final double totalLoanPaid;
  final double remainingLoanDue;
  final double totalBankBalance;
  final int unpaidCardCount;
  final int unpaidLoanCount;

  double get totalMonthlyDue => totalCardDue + totalLoanDue;
  double get totalMonthlyPaid => totalCardPaid + totalLoanPaid;
  double get totalRemainingDue => remainingCardDue + remainingLoanDue;
  int get totalUnpaidCount => unpaidCardCount + unpaidLoanCount;

  /// Progress fraction (0.0 to 1.0) of paid vs total due.
  double get paidProgress {
    if (totalMonthlyDue <= 0) return 1.0;
    return (totalMonthlyPaid / totalMonthlyDue).clamp(0.0, 1.0);
  }

  /// Positive = surplus after clearing all remaining dues; negative = shortfall.
  double get netAfterDues => totalBankBalance - totalRemainingDue;

  double get shortfallAmount =>
      netAfterDues < 0 ? netAfterDues.abs() : 0.0;

  CashFlowStatus get status {
    if (totalRemainingDue <= 0) return CashFlowStatus.covered;
    if (totalBankBalance < totalRemainingDue) return CashFlowStatus.shortfall;
    final buffer = totalBankBalance - totalRemainingDue;
    if (buffer < totalRemainingDue * 0.15) return CashFlowStatus.tight;
    return CashFlowStatus.covered;
  }

  /// Pure computation helper (easy to unit test without Drift rows).
  factory CashFlowSummary.compute({
    required Iterable<({double totalDue, double paidAmount, bool isPaid})> cards,
    required Iterable<({double emiAmount, bool isPaid, int paidEmis, int totalEmis})> loans,
    required Iterable<double> bankBalances,
  }) {
    double cardDue = 0;
    double cardPaid = 0;
    double cardRemaining = 0;
    int unpaidCards = 0;

    for (final c in cards) {
      final due = c.totalDue < 0 ? 0.0 : c.totalDue;
      cardDue += due;
      if (c.isPaid || due == 0) {
        cardPaid += due;
      } else {
        final paid = c.paidAmount.clamp(0.0, due);
        final rem = Money.remaining(due, paid);
        cardPaid += paid;
        cardRemaining += rem;
        if (rem > 0) unpaidCards++;
      }
    }

    double loanDue = 0;
    double loanPaid = 0;
    double loanRemaining = 0;
    int unpaidLoans = 0;

    for (final l in loans) {
      final completed = l.paidEmis >= l.totalEmis && l.totalEmis > 0;
      if (completed) continue;
      final emi = l.emiAmount < 0 ? 0.0 : l.emiAmount;
      loanDue += emi;
      if (l.isPaid) {
        loanPaid += emi;
      } else {
        loanRemaining += emi;
        if (emi > 0) unpaidLoans++;
      }
    }

    double totalBank = 0;
    for (final b in bankBalances) {
      totalBank += b;
    }

    return CashFlowSummary(
      totalCardDue: cardDue,
      totalCardPaid: cardPaid,
      remainingCardDue: Money.exact(cardRemaining),
      totalLoanDue: loanDue,
      totalLoanPaid: loanPaid,
      remainingLoanDue: Money.exact(loanRemaining),
      totalBankBalance: Money.exact(totalBank),
      unpaidCardCount: unpaidCards,
      unpaidLoanCount: unpaidLoans,
    );
  }
}
