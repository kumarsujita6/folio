/// Clean, user-facing categories for parsed statement and unbilled card transactions.
abstract final class StatementCategories {
  static const String foodDining = 'Food & Dining';
  static const String shopping = 'Shopping';
  static const String travelFuel = 'Travel & Fuel';
  static const String billsUtilities = 'Bills & Utilities';
  static const String insurance = 'Insurance';
  static const String subscriptions = 'Subscriptions';
  static const String health = 'Health';
  static const String paymentsCredits = 'Payments / Credits';
  static const String transfers = 'Transfers';
  static const String feesInterest = 'Fees & Interest';
  static const String other = 'Other';

  static const List<String> all = [
    foodDining,
    shopping,
    travelFuel,
    billsUtilities,
    insurance,
    subscriptions,
    health,
    paymentsCredits,
    transfers,
    feesInterest,
    other,
  ];
}

/// Extracted header summary fields from an Indian credit card statement.
class ParsedStatementHeader {
  const ParsedStatementHeader({
    this.detectedBank,
    this.last4,
    this.statementDate,
    this.dueDate,
    this.billingPeriodStart,
    this.billingPeriodEnd,
    this.totalDue,
    this.minDue,
    this.creditLimit,
    this.previousDues,
    this.paymentsCredits,
    this.purchasesDebit,
    this.financeCharges,
    this.availableCreditLimit,
    this.availableCashLimit,
    this.rewardPoints,
    this.billingMonth,
  });

  final String? detectedBank;
  final String? last4;
  final DateTime? statementDate;
  final DateTime? dueDate;
  final DateTime? billingPeriodStart;
  final DateTime? billingPeriodEnd;
  final double? totalDue;
  final double? minDue;
  final double? creditLimit;
  final double? previousDues;
  final double? paymentsCredits;
  final double? purchasesDebit;
  final double? financeCharges;
  final double? availableCreditLimit;
  final double? availableCashLimit;
  final int? rewardPoints;
  final String? billingMonth; // YYYY-MM

  ParsedStatementHeader copyWith({
    String? detectedBank,
    String? last4,
    DateTime? statementDate,
    DateTime? dueDate,
    DateTime? billingPeriodStart,
    DateTime? billingPeriodEnd,
    double? totalDue,
    double? minDue,
    double? creditLimit,
    double? previousDues,
    double? paymentsCredits,
    double? purchasesDebit,
    double? financeCharges,
    double? availableCreditLimit,
    double? availableCashLimit,
    int? rewardPoints,
    String? billingMonth,
  }) {
    return ParsedStatementHeader(
      detectedBank: detectedBank ?? this.detectedBank,
      last4: last4 ?? this.last4,
      statementDate: statementDate ?? this.statementDate,
      dueDate: dueDate ?? this.dueDate,
      billingPeriodStart: billingPeriodStart ?? this.billingPeriodStart,
      billingPeriodEnd: billingPeriodEnd ?? this.billingPeriodEnd,
      totalDue: totalDue ?? this.totalDue,
      minDue: minDue ?? this.minDue,
      creditLimit: creditLimit ?? this.creditLimit,
      previousDues: previousDues ?? this.previousDues,
      paymentsCredits: paymentsCredits ?? this.paymentsCredits,
      purchasesDebit: purchasesDebit ?? this.purchasesDebit,
      financeCharges: financeCharges ?? this.financeCharges,
      availableCreditLimit: availableCreditLimit ?? this.availableCreditLimit,
      availableCashLimit: availableCashLimit ?? this.availableCashLimit,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      billingMonth: billingMonth ?? this.billingMonth,
    );
  }
}

/// Single line-item transaction extracted from a statement PDF.
class ParsedTransaction {
  const ParsedTransaction({
    required this.date,
    required this.merchant,
    required this.amount,
    required this.isCredit,
    required this.rawLine,
    this.category = StatementCategories.other,
    this.isFlaggedFee = false,
    this.flagReason = '',
    this.isEmiInstallment = false,
  });

  final DateTime date;
  final String merchant;
  final double amount;
  final bool isCredit;
  final String rawLine;
  final String category;
  final bool isFlaggedFee;
  final String flagReason;
  final bool isEmiInstallment;

  ParsedTransaction copyWith({
    String? category,
    bool? isFlaggedFee,
    String? flagReason,
    bool? isEmiInstallment,
  }) {
    return ParsedTransaction(
      date: date,
      merchant: merchant,
      amount: amount,
      isCredit: isCredit,
      rawLine: rawLine,
      category: category ?? this.category,
      isFlaggedFee: isFlaggedFee ?? this.isFlaggedFee,
      flagReason: flagReason ?? this.flagReason,
      isEmiInstallment: isEmiInstallment ?? this.isEmiInstallment,
    );
  }
}

enum FeeAlertType {
  feeOrCharge,
  duplicateCharge,
  largeTransaction,
}

/// Highlighted hidden fee, duplicate charge, or anomalous spend alert.
class FeeAlert {
  const FeeAlert({
    required this.type,
    required this.title,
    required this.detail,
    required this.amount,
    required this.transactionIndex,
  });

  final FeeAlertType type;
  final String title;
  final String detail;
  final double amount;
  final int transactionIndex;
}

/// Lightweight card metadata for pure-Dart matching inside isolates/tests.
class CardMatchCandidate {
  const CardMatchCandidate({
    required this.id,
    required this.bankName,
    required this.cardName,
    required this.last4,
  });

  final int id;
  final String bankName;
  final String cardName;
  final String last4;
}

class CardMatchResult {
  const CardMatchResult({
    required this.cardId,
    required this.score,
    required this.reason,
  });

  final int cardId;
  final int score;
  final String reason;
}

/// Full output produced by the offline Smart Statement Engine.
class ParsedStatementResult {
  const ParsedStatementResult({
    required this.header,
    required this.transactions,
    required this.alerts,
    required this.totalSpend,
    required this.totalCredits,
    required this.totalFees,
    this.matchedCard,
    this.extractionMode = 'lines',
    this.pageCount = 0,
    this.charCount = 0,
    this.diagnosticPreview,
  });

  final ParsedStatementHeader header;
  final List<ParsedTransaction> transactions;
  final List<FeeAlert> alerts;
  final double totalSpend;
  final double totalCredits;
  final double totalFees;
  final CardMatchResult? matchedCard;

  /// RAM-only diagnostic metadata (never persisted to disk or database).
  final String extractionMode;
  final int pageCount;
  final int charCount;
  final String? diagnosticPreview;

  int get flaggedCount => transactions.where((t) => t.isFlaggedFee).length;

  /// Difference between extracted debit sum and header `PURCHASES/DEBIT`.
  double? get purchasesDelta {
    final hdr = header.purchasesDebit;
    if (hdr == null) return null;
    return totalSpend - hdr;
  }

  /// True when header `PURCHASES/DEBIT` matches `sum(debits)` within INR 1.00.
  bool get isReconciled {
    final d = purchasesDelta;
    return d != null && d.abs() <= 1.0;
  }

  /// True when header `FINANCE CHARGES` is 0.00 yet line-item GST or EMI
  /// interest charges were detected inside transactions.
  bool get hasHiddenEmiOrGstCharges {
    final fc = header.financeCharges;
    if (fc == null || fc > 0) return false;
    return transactions.any((t) {
      if (t.isCredit || !t.isFlaggedFee) return false;
      final r = t.flagReason.toLowerCase();
      return r.contains('gst') || r.contains('emi interest');
    });
  }
}
