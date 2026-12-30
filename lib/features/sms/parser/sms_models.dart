/// Parsed update derived from an incoming Indian bank SMS or IMAP alert.
/// Strictly NEVER stores or retains the raw message body.
enum SmsUpdateType {
  cardBillDue,
  cardSpend,
  paymentConfirmation,
  loanEmiDue,
  bankBalance,
  bankDebit,
  bankCredit,
}

/// Diagnostic classification for the RAM-only SMS Parser Debugger.
enum SmsDiagnosticStatus { matched, ignored, unmatched }

class SmsParsedUpdate {
  const SmsParsedUpdate({
    required this.smsId,
    required this.smsDateMs,
    required this.type,
    required this.bankName,
    this.last4,
    this.accountTail,
    required this.amount,
    this.minDue,
    this.dueDay,
    this.dueDate,
    this.statementDate,
    this.scheduledDebitDate,
    this.reportedOutstanding,
    this.autoDebitScheduled = false,
    this.availableBalance,
    this.hasTransaction,
    this.strongReference = false,
    this.autoBillEligible = false,
    this.availableLimit,
    this.merchant,
    this.counterparty,
    this.paymentMode,
    this.referenceId,
    this.txDate,
    this.isCredit = false,
    this.source = 'sms',
    required this.summary,
  });

  // Explicit allowlist. No envelope, body, sender or free-form SMS text.
  Map<String, dynamic> toReview() => {
    'id': smsId,
    'date': smsDateMs,
    'type': type.name,
    'bank': bankName,
    'last4': last4,
    'account': accountTail,
    'amount': amount,
    'min': minDue,
    'day': dueDay,
    'due': dueDate?.millisecondsSinceEpoch,
    if (statementDate != null) 'stmtDate': statementDate!.millisecondsSinceEpoch,
    if (scheduledDebitDate != null)
      'schedDebit': scheduledDebitDate!.millisecondsSinceEpoch,
    if (reportedOutstanding != null) 'outstanding': reportedOutstanding,
    if (autoDebitScheduled) 'autoDebit': true,
    'balance': availableBalance,
    'hasTx': hasTransaction,
    'strongRef': strongReference,
    'autoBill4': autoBillEligible,
    'limit': availableLimit,
    'mode': paymentMode,
    'ref': referenceId,
    'tx': txDate?.millisecondsSinceEpoch,
    'credit': isCredit,
    'source': source,
    'merchant': merchant,
    'counterparty': counterparty,
  };

  factory SmsParsedUpdate.fromReview(Map<String, dynamic> m) {
    DateTime? date(String k) =>
        m[k] == null ? null : DateTime.fromMillisecondsSinceEpoch(m[k]);
    final type = SmsUpdateType.values.byName(m['type']);
    return SmsParsedUpdate(
      smsId: m['id'],
      smsDateMs: m['date'],
      type: type,
      bankName: m['bank'],
      last4: m['last4'],
      accountTail: m['account'],
      amount: (m['amount'] as num).toDouble(),
      minDue: (m['min'] as num?)?.toDouble(),
      dueDay: m['day'] as int?,
      dueDate: date('due'),
      statementDate: date('stmtDate'),
      scheduledDebitDate: date('schedDebit'),
      reportedOutstanding: (m['outstanding'] as num?)?.toDouble(),
      autoDebitScheduled: m['autoDebit'] == true,
      availableBalance: (m['balance'] as num?)?.toDouble(),
      hasTransaction: m['hasTx'] as bool?,
      strongReference: m['strongRef'] == true,
      autoBillEligible: m['autoBill4'] == true,
      availableLimit: (m['limit'] as num?)?.toDouble(),
      paymentMode: m['mode'] as String?,
      referenceId: m['ref'] as String?,
      txDate: date('tx'),
      isCredit: m['credit'] == true,
      source: (m['source'] as String?) ?? 'sms',
      merchant: m['merchant'] as String?,
      counterparty: m['counterparty'] as String?,
      summary:
          "${m['bank']} \u2022\u2022 ${m['last4'] ?? m['account'] ?? ''}  \u20B9${m['amount']}",
    );
  }

  final int smsId;
  final int smsDateMs;
  final SmsUpdateType type;
  final String bankName;
  final String? last4;

  /// Exact 3- or 4-digit account/card tail matched in the SMS (e.g., `'234'`
  /// for ICICI `XX234` or `'1234'` for `*1234`).
  final String? accountTail;

  /// Primary transaction amount (or bill total due for [cardBillDue], or
  /// balance when a balance inquiry SMS contains no debit/credit amount).
  final double amount;
  final double? minDue;
  final int? dueDay;
  final DateTime? dueDate;
  final DateTime? statementDate;
  final DateTime? scheduledDebitDate;
  final double? reportedOutstanding;
  final bool autoDebitScheduled;
  final double? availableBalance;
  final bool? hasTransaction;
  final bool strongReference;
  final bool autoBillEligible;
  final double? availableLimit;
  final String? merchant;
  final String? counterparty;
  final String? paymentMode;
  final String? referenceId;
  final DateTime? txDate;
  final bool isCredit;
  final String source; // 'sms' | 'imap'
  final String summary;

  /// Best available tail digits (`last4` or 3-digit `accountTail`).
  String? get matchTail => accountTail ?? last4;

  /// Human-readable classification label used in debugger & review sheets.
  String get displayTypeLabel {
    switch (type) {
      case SmsUpdateType.bankBalance:
        return availableBalance != null ? 'Bank Snapshot' : 'Bank Balance';
      case SmsUpdateType.bankDebit:
        return 'Bank Debit';
      case SmsUpdateType.bankCredit:
        return 'Bank Credit';
      case SmsUpdateType.cardBillDue:
        return 'CC Bill';
      case SmsUpdateType.cardSpend:
        return isCredit ? 'CC Refund' : 'CC Spend';
      case SmsUpdateType.paymentConfirmation:
        return 'CC Payment';
      case SmsUpdateType.loanEmiDue:
        return 'Loan EMI';
    }
  }
}

/// Result of inspecting one SMS strictly in RAM.
class SmsParseDiagnostic {
  const SmsParseDiagnostic({
    required this.smsId,
    required this.smsDateMs,
    required this.sender,
    required this.status,
    this.reason,
    this.update,
  });

  final int smsId;
  final int smsDateMs;
  final String sender;
  final SmsDiagnosticStatus status;
  final String? reason;
  final SmsParsedUpdate? update;
}
