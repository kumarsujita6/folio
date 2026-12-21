/// Clean, user-facing categories for parsed statement transactions.
abstract final class StatementCategories {
  static const String foodDining = 'Food & Dining';
  static const String shopping = 'Shopping';
  static const String travelFuel = 'Travel & Fuel';
  static const String billsUtilities = 'Bills & Utilities';
  static const String subscriptions = 'Subscriptions';
  static const String health = 'Health';
  static const String transfers = 'Transfers';
  static const String feesInterest = 'Fees & Interest';
  static const String other = 'Other';

  static const List<String> all = [
    foodDining,
    shopping,
    travelFuel,
    billsUtilities,
    subscriptions,
    health,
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
    this.totalDue,
    this.minDue,
    this.creditLimit,
    this.billingMonth,
  });

  final String? detectedBank;
  final String? last4;
  final DateTime? statementDate;
  final DateTime? dueDate;
  final double? totalDue;
  final double? minDue;
  final double? creditLimit;
  final String? billingMonth; // YYYY-MM

  ParsedStatementHeader copyWith({
    String? detectedBank,
    String? last4,
    DateTime? statementDate,
    DateTime? dueDate,
    double? totalDue,
    double? minDue,
    double? creditLimit,
    String? billingMonth,
  }) {
    return ParsedStatementHeader(
      detectedBank: detectedBank ?? this.detectedBank,
      last4: last4 ?? this.last4,
      statementDate: statementDate ?? this.statementDate,
      dueDate: dueDate ?? this.dueDate,
      totalDue: totalDue ?? this.totalDue,
      minDue: minDue ?? this.minDue,
      creditLimit: creditLimit ?? this.creditLimit,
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
  });

  final DateTime date;
  final String merchant;
  final double amount;
  final bool isCredit;
  final String rawLine;
  final String category;
  final bool isFlaggedFee;
  final String flagReason;

  ParsedTransaction copyWith({
    String? category,
    bool? isFlaggedFee,
    String? flagReason,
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
  });

  final ParsedStatementHeader header;
  final List<ParsedTransaction> transactions;
  final List<FeeAlert> alerts;
  final double totalSpend;
  final double totalCredits;
  final double totalFees;
  final CardMatchResult? matchedCard;

  int get flaggedCount =>
      transactions.where((t) => t.isFlaggedFee).length;
}
