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
enum SmsDiagnosticStatus {
  matched,
  ignored,
  unmatched,
}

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
    this.availableBalance,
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
  final double? availableBalance;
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
