/// Parsed update derived from an incoming Indian bank SMS or IMAP alert.
/// Strictly NEVER stores or retains the raw message body.
enum SmsUpdateType {
  cardBillDue,
  cardSpend,
  paymentConfirmation,
  loanEmiDue,
  bankBalance,
}

class SmsParsedUpdate {
  const SmsParsedUpdate({
    required this.smsId,
    required this.smsDateMs,
    required this.type,
    required this.bankName,
    this.last4,
    required this.amount,
    this.minDue,
    this.dueDay,
    this.availableBalance,
    this.availableLimit,
    this.merchant,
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
  final double amount;
  final double? minDue;
  final int? dueDay;
  final double? availableBalance;
  final double? availableLimit;
  final String? merchant;
  final DateTime? txDate;
  final bool isCredit;
  final String source; // 'sms' | 'imap'
  final String summary;
}
