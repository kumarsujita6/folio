import '../../statements/parser/statement_text_utils.dart';
import 'sms_models.dart';

/// Pure local rule-based regex parser tailored for Indian bank SMS & email alerts:
/// - Credit card bill due alerts
/// - Real-time credit card spend / refund alerts (`Spent Rs.X at MERCHANT ... Avl Lmt Rs.Y`)
/// - Card / EMI payment confirmations
/// - Loan EMI alerts
/// - Bank account available balance alerts
///
/// Raw alert bodies are discarded immediately after parsing.
abstract final class BankSmsParser {
  static final RegExp _amountPattern = RegExp(
    '(?:INR|Rs\\.?|\u20B9)\\s*([0-9][0-9,]*(?:\\.\\d{1,2})?)',
    caseSensitive: false,
  );
  static final RegExp _minDuePattern = RegExp(
    '(?:min(?:imum)?\\s*(?:amt\\.?|amount)?\\s*due[^0-9\\n]{0,14})(?:INR|Rs\\.?|\u20B9)?\\s*([0-9][0-9,]*(?:\\.\\d{1,2})?)',
    caseSensitive: false,
  );
  static final RegExp _dueDatePattern = RegExp(
    r'(?:due(?:\s+on|\s+date)?|by)\s*[:=-]?\s*(\d{1,2}[-/.]\d{1,2}[-/.]\d{2,4}|\d{1,2}[\s-]+[A-Za-z]{3,9}(?:[\s-]+\d{2,4})?)',
    caseSensitive: false,
  );
  static final RegExp _txDatePattern = RegExp(
    r'\bon\s+(\d{1,2}[-/.]\d{1,2}[-/.]\d{2,4}|\d{1,2}[\s-]+[A-Za-z]{3,9}(?:[\s-]+\d{2,4})?)',
    caseSensitive: false,
  );
  static final RegExp _avlBalPattern = RegExp(
    '(?:avl\\.?\\s*bal(?:ance)?|available\\s*bal(?:ance)?|clear\\s*bal(?:ance)?|bal(?:ance)?\\s*(?:is|:))[^0-9\\n]{0,16}(?:INR|Rs\\.?|\u20B9)?\\s*([0-9][0-9,]*(?:\\.\\d{1,2})?)',
    caseSensitive: false,
  );
  static final RegExp _avlLimitPattern = RegExp(
    '(?:avl\\.?\\s*lmt|available\\s*(?:credit\\s*)?limit|avl\\.?\\s*credit\\s*limit|avbl\\.?\\s*lmt)[^0-9\\n]{0,16}(?:INR|Rs\\.?|\u20B9)?\\s*([0-9][0-9,]*(?:\\.\\d{1,2})?)',
    caseSensitive: false,
  );
  static final RegExp _last4Pattern = RegExp(
    '(?:ending(?:\\s+with|\\s+in)?|no\\.?|a/c|acct|card)\\s*[:.-]?\\s*[xX*\u2022]{0,10}(\\d{4})\\b',
    caseSensitive: false,
  );
  static final RegExp _merchantAtPattern = RegExp(
    r'\b(?:at|to|towards)\s+([A-Za-z0-9][A-Za-z0-9 .,&*/_-]{1,50}?)(?=\s+(?:on|via|using|from|avl|avbl|available|ref|not\s+you)\b|[.,]|$)',
    caseSensitive: false,
  );

  static SmsParsedUpdate? parse({
    required int id,
    required String sender,
    required String body,
    required int dateMs,
    String source = 'sms',
  }) {
    final lower = body.toLowerCase();
    // Skip OTPs and promotional messages immediately.
    if (lower.contains('otp') ||
        lower.contains('one time password') ||
        lower.contains('verification code') ||
        lower.contains('pre-approved') ||
        lower.contains('apply now')) {
      return null;
    }

    final bank = _detectBankFromSenderOrBody(sender, body);
    if (bank == null) return null;

    final last4 = _last4Pattern.firstMatch(body)?.group(1);

    // 1. Payment confirmation (card bill or loan EMI paid)
    final isPaymentReceived = (lower.contains('payment of') &&
            (lower.contains('received') ||
                lower.contains('credited') ||
                lower.contains('thank you'))) ||
        lower.contains('bill payment received') ||
        (lower.contains('payment towards') && lower.contains('received'));
    if (isPaymentReceived &&
        (lower.contains('card') ||
            lower.contains('credit') ||
            lower.contains('emi'))) {
      final amt = _parseFirstAmount(_amountPattern, body);
      if (amt == null || amt <= 0) return null;
      return SmsParsedUpdate(
        smsId: id,
        smsDateMs: dateMs,
        type: SmsUpdateType.paymentConfirmation,
        bankName: bank,
        last4: last4,
        amount: amt,
        source: source,
        summary:
            '$bank payment received (${last4 != null ? "\u2022\u2022 $last4" : "card"}): \u20B9${amt.round()}',
      );
    }

    // 2. Credit card bill due statement alert
    final isCardBill = (lower.contains('credit card') ||
            lower.contains('card ending')) &&
        (lower.contains('total amount due') ||
            lower.contains('total due') ||
            lower.contains('bill is generated') ||
            lower.contains('statement is generated') ||
            lower.contains('stmt generated'));
    if (isCardBill) {
      final totalDueMatch = RegExp(
        '(?:total\\s*(?:amt\\.?|amount)?\\s*due|bill\\s*(?:of|amt)?)[^0-9\\n]{0,16}(?:INR|Rs\\.?|\u20B9)?\\s*([0-9][0-9,]*(?:\\.\\d{1,2})?)',
        caseSensitive: false,
      ).firstMatch(body);
      final totalDue = StatementTextUtils.parseAmount(totalDueMatch?.group(1)) ??
          _parseFirstAmount(_amountPattern, body);
      if (totalDue == null || totalDue <= 0) return null;

      final minDue = _parseFirstAmount(_minDuePattern, body);
      final dueDateRaw = _dueDatePattern.firstMatch(body)?.group(1);
      final dueDate = StatementTextUtils.parseDate(dueDateRaw);
      final avlLimit = _parseFirstAmount(_avlLimitPattern, body);

      return SmsParsedUpdate(
        smsId: id,
        smsDateMs: dateMs,
        type: SmsUpdateType.cardBillDue,
        bankName: bank,
        last4: last4,
        amount: totalDue,
        minDue: minDue,
        dueDay: dueDate?.day,
        availableLimit: avlLimit,
        source: source,
        summary:
            '$bank card bill${last4 != null ? " (\u2022\u2022 $last4)" : ""}: \u20B9${totalDue.round()} due',
      );
    }

    // 3. Real-time credit card spend / refund alert (unbilled tracker)
    final isCardSpendAlert = (lower.contains('card') || last4 != null) &&
        !(lower.contains('a/c') ||
            lower.contains('acct') ||
            lower.contains('account')) &&
        (lower.contains('spent') ||
            lower.contains('debited for') ||
            lower.contains('used for') ||
            lower.contains('transaction of') ||
            lower.contains('refund') ||
            lower.contains('reversed'));
    if (isCardSpendAlert) {
      final amt = _parseFirstAmount(_amountPattern, body);
      if (amt == null || amt <= 0) return null;

      final isCredit =
          lower.contains('refund') || lower.contains('reversed') || lower.contains('credited back');
      final rawMerchant = _merchantAtPattern.firstMatch(body)?.group(1)?.trim();
      final merchant = (rawMerchant != null && rawMerchant.length >= 2)
          ? rawMerchant
          : (isCredit ? '$bank Card Refund' : '$bank Card Spend');
      final txDateRaw = _txDatePattern.firstMatch(body)?.group(1);
      final txDate = StatementTextUtils.parseDate(txDateRaw) ??
          DateTime.fromMillisecondsSinceEpoch(dateMs);
      final avlLimit = _parseFirstAmount(_avlLimitPattern, body);

      return SmsParsedUpdate(
        smsId: id,
        smsDateMs: dateMs,
        type: SmsUpdateType.cardSpend,
        bankName: bank,
        last4: last4,
        amount: amt,
        merchant: merchant,
        txDate: DateTime(txDate.year, txDate.month, txDate.day),
        isCredit: isCredit,
        availableLimit: avlLimit,
        source: source,
        summary:
            '$bank ${isCredit ? "refund" : "spend"}${last4 != null ? " (\u2022\u2022 $last4)" : ""}: \u20B9${amt.round()} at $merchant',
      );
    }

    // 4. Loan EMI alert / debit confirmation
    final isLoanEmi = lower.contains('emi') &&
        (lower.contains('debited') ||
            lower.contains('due') ||
            lower.contains('auto-debit') ||
            lower.contains('ecs') ||
            lower.contains('nach'));
    if (isLoanEmi) {
      final amt = _parseFirstAmount(_amountPattern, body);
      if (amt == null || amt <= 0) return null;
      final dueDateRaw = _dueDatePattern.firstMatch(body)?.group(1);
      final dueDate = StatementTextUtils.parseDate(dueDateRaw);
      return SmsParsedUpdate(
        smsId: id,
        smsDateMs: dateMs,
        type: SmsUpdateType.loanEmiDue,
        bankName: bank,
        last4: last4,
        amount: amt,
        dueDay: dueDate?.day,
        source: source,
        summary: '$bank EMI alert: \u20B9${amt.round()}',
      );
    }

    // 5. Bank account available balance alert
    if ((lower.contains('a/c') ||
            lower.contains('acct') ||
            lower.contains('account')) &&
        (lower.contains('avl bal') ||
            lower.contains('avl. bal') ||
            lower.contains('available balance') ||
            lower.contains('clear balance'))) {
      final bal = _parseFirstAmount(_avlBalPattern, body);
      if (bal == null) return null;
      return SmsParsedUpdate(
        smsId: id,
        smsDateMs: dateMs,
        type: SmsUpdateType.bankBalance,
        bankName: bank,
        last4: last4,
        amount: bal,
        availableBalance: bal,
        source: source,
        summary:
            '$bank balance${last4 != null ? " (\u2022\u2022 $last4)" : ""}: \u20B9${bal.round()}',
      );
    }

    return null;
  }

  static double? _parseFirstAmount(RegExp pattern, String text) {
    final m = pattern.firstMatch(text);
    if (m == null) return null;
    return StatementTextUtils.parseAmount(m.group(1));
  }

  static String? _detectBankFromSenderOrBody(String sender, String body) {
    final hay = '${sender.toLowerCase()} ${body.toLowerCase()}';
    if (hay.contains('hdfc')) return 'HDFC';
    if (hay.contains('axis')) return 'Axis';
    if (hay.contains('icici')) return 'ICICI';
    if (hay.contains('sbi')) return 'SBI';
    if (hay.contains('kotak')) return 'Kotak';
    if (hay.contains('idfc')) return 'IDFC';
    if (hay.contains('amex') || hay.contains('american express')) return 'Amex';
    if (hay.contains('federal') || hay.contains('fedbnk')) return 'Federal';
    if (hay.contains('indus')) return 'IndusInd';
    return null;
  }
}
