import '../../../data/db/app_database.dart';

/// Mandatory on-device PII scrubber & snapshot builder for BYOK Gemini AI.
///
/// Never sends: user names, bank account numbers, card last-4 digits, merchant
/// street addresses, UPI VPAs, phone numbers, PDF passwords, or raw SMS bodies.
abstract final class FinancialAnonymizer {
  static final RegExp _emailOrVpa =
      RegExp(r'\b[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\b');
  static final RegExp _longDigits = RegExp(r'\b\d{6,}\b');
  static final RegExp _maskedLast4 = RegExp(r'[\u2022*xX]{2,4}\s*\d{4}');

  /// Builds a strictly anonymized JSON summary of the user's current finances.
  static Map<String, dynamic> buildAnonymizedSnapshot({
    required List<CreditCardEntry> cards,
    required List<LoanEntry> loans,
    required List<BankAccountEntry> banks,
    required List<StatementEntry> statements,
    required List<StatementTransactionEntry> transactions,
  }) {
    final cardSummaries = <Map<String, dynamic>>[];
    final cardLabelById = <int, String>{};
    double totalCardDue = 0;

    for (var i = 0; i < cards.length; i++) {
      final c = cards[i];
      final label = 'Card ${String.fromCharCode(65 + (i % 26))}${i >= 26 ? i + 1 : ''}';
      cardLabelById[c.id] = label;
      final remaining = c.isPaidThisCycle
          ? 0.0
          : (c.totalDue - c.paidAmount).clamp(0.0, double.infinity);
      totalCardDue += remaining;
      final utilPct = c.creditLimit > 0
          ? double.parse(((remaining / c.creditLimit) * 100).toStringAsFixed(1))
          : null;

      cardSummaries.add({
        'label': label,
        'network': c.network,
        'remainingDueInr': remaining.round(),
        'minDueInr': c.minDue.round(),
        'creditLimitInr': c.creditLimit.round(),
        'utilizationPct': utilPct,
        'dueDayOfMonth': c.dueDay,
        'statementDayOfMonth': c.statementDay,
        'isPaidThisCycle': c.isPaidThisCycle,
      });
    }

    final loanSummaries = <Map<String, dynamic>>[];
    double totalLoanRemainingThisMonth = 0;
    for (var i = 0; i < loans.length; i++) {
      final l = loans[i];
      final label = 'Loan ${i + 1}';
      final remainingEmis = (l.totalEmis - l.paidEmis).clamp(0, l.totalEmis);
      if (!l.isPaidThisMonth && remainingEmis > 0) {
        totalLoanRemainingThisMonth += l.emiAmount;
      }
      loanSummaries.add({
        'label': label,
        'loanType': l.loanType,
        'emiAmountInr': l.emiAmount.round(),
        'emiDayOfMonth': l.emiDay,
        'remainingEmis': remainingEmis,
        'totalEmis': l.totalEmis,
        'isPaidThisMonth': l.isPaidThisMonth,
      });
    }

    final totalLiquidCash =
        banks.fold<double>(0, (sum, b) => sum + b.currentBalance);

    // Aggregate latest statement category totals & fee counts (zero raw merchants)
    final categoryTotals = <String, int>{};
    int flaggedFeeCount = 0;
    double totalFees = 0;
    for (final s in statements) {
      totalFees += s.totalFees;
    }
    for (final tx in transactions) {
      if (tx.isFlaggedFee) flaggedFeeCount++;
      if (tx.isCredit) continue;
      final rounded = tx.amount.round();
      categoryTotals[tx.category] = (categoryTotals[tx.category] ?? 0) + rounded;
    }

    return {
      'currency': 'INR',
      'summary': {
        'totalLiquidCashInr': totalLiquidCash.round(),
        'bankAccountCount': banks.length,
        'totalRemainingCardDueInr': totalCardDue.round(),
        'totalRemainingLoanEmiInr': totalLoanRemainingThisMonth.round(),
        'netAfterMonthlyDuesInr':
            (totalLiquidCash - totalCardDue - totalLoanRemainingThisMonth).round(),
      },
      'cards': cardSummaries,
      'loans': loanSummaries,
      'latestStatementAggregates': {
        'statementCount': statements.length,
        'totalFeesInr': totalFees.round(),
        'flaggedAnomalyCount': flaggedFeeCount,
        'categorySpendInr': categoryTotals,
      },
    };
  }

  /// Defense-in-depth text scrubber removing VPAs, emails, phone/account
  /// numbers, and masked last-4 tokens from user prompts before transmission.
  static String scrubText(String input) {
    return input
        .replaceAll(_emailOrVpa, '[REDACTED_ID]')
        .replaceAll(_maskedLast4, '[CARD]')
        .replaceAll(_longDigits, '[REDACTED_NUMBER]');
  }
}
