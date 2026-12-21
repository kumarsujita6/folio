/// Parsed update derived from an incoming Indian bank SMS alert.
/// Strictly NEVER stores or retains the raw SMS message body.
enum SmsUpdateType {
  cardBillDue,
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
  final String summary;
}
