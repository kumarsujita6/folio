import '../../v4/alert_rules.dart';
import '../../statements/parser/statement_text_utils.dart';
import 'sms_models.dart';

/// Pure local rule-based regex parser tailored for Indian bank SMS & email alerts:
/// - Bank account debits, credits & `Avl Bal` snapshots (HDFC, SBI, ICICI
///   incl. 3-digit tails, Axis, Kotak, IDFC FIRST, BOB, PNB, Canara, Union,
///   Federal, IPPB, IndusInd, Amex)
/// - Credit card bill due & reminder alerts with due-date sanity validation
/// - Real-time credit card spend / refund alerts (`Avl Lmt`)
/// - Card bill payment confirmations
/// - Executed loan EMI debit alerts
///
/// Raw alert bodies are discarded immediately after parsing.
abstract final class BankSmsParser {
  static final RegExp _amountPattern = RegExp(
    '(?:INR|Rs\\.?|\u20B9)\\s*([0-9][0-9,]*(?:\\.\\d{1,2})?)',
    caseSensitive: false,
  );
  static final RegExp _looseTxAmountPattern = RegExp(
    '\\b(?:debited|credited|sent|paid|withdrawn|deposited|charged|spent)\\s+(?:by|for|with|of)?\\s*(?:INR|Rs\\.?|\u20B9)?\\s*([0-9][0-9,]*(?:\\.\\d{1,2})?)',
    caseSensitive: false,
  );
  static final RegExp _minDuePattern = RegExp(
    '(?:min(?:imum)?\\s*(?:amt\\.?|amount)?\\s*due|\\bmad\\b)[^0-9\\n]{0,16}(?:INR|Rs\\.?|\u20B9)?\\s*([0-9][0-9,]*(?:\\.\\d{1,2})?)',
    caseSensitive: false,
  );
  static final RegExp _dueDatePattern = RegExp(
    r'(?:due on|due by|due date)\s*[:=-]?\s*(\d{1,2}[-/.]\d{1,2}[-/.]\d{2,4})',
    caseSensitive: false,
  );
  static final RegExp _txDatePattern = RegExp(
    r'(?:\bon(?:\s+date)?|\bdate)\s*[:=-]?\s*(\d{1,2}[-/.]\d{1,2}[-/.]\d{2,4}|\d{1,2}[\s-]+[A-Za-z]{3,9}(?:[\s-]+\d{2,4})?|\d{1,2}[A-Za-z]{3,9}\d{2,4})',
    caseSensitive: false,
  );
  static final RegExp _avlBalPattern = RegExp(
    '(?:avl\\.?\\s*bal(?:ance)?|available\\s*bal(?:ance)?|cleared?\\s*bal(?:ance)?|bal(?:ance)?\\s*(?:is|:))[^0-9\\n]{0,18}(?:INR|Rs\\.?|\u20B9)?\\s*([0-9][0-9,]*(?:\\.\\d{1,2})?)',
    caseSensitive: false,
  );
  static final RegExp _avlLimitPattern = RegExp(
    '(?:avl\\.?\\s*lmt|avl\\.?\\s*limit|available\\s*(?:credit\\s*)?limit|avl\\.?\\s*credit\\s*limit|avbl\\.?\\s*lmt)[^0-9\\n]{0,18}(?:INR|Rs\\.?|\u20B9)?\\s*([0-9][0-9,]*(?:\\.\\d{1,2})?)',
    caseSensitive: false,
  );

  // Supports 3-4 trailing digits for bank accounts (e.g. ICICI XX234, HDFC *1234, SBI X1234).
  static final RegExp _accountTailPattern = RegExp(
    '(?:a/c|acct|account)(?:\\s*no\\.?)?\\s*[:.-]?\\s*[xX*\u2022]{0,12}(\\d{3,4})\\b',
    caseSensitive: false,
  );
  static final RegExp _cardLast4Pattern = RegExp(
    '(?:credit\\s+card|debit\\s+card|card)(?:\\s*(?:no\\.?|number|ending(?:\\s+(?:with|in))?))?\\s*[:.-]?\\s*[xX*\u2022]{0,12}(\\d{4})\\b',
    caseSensitive: false,
  );
  static final RegExp _endingLast4Pattern = RegExp(
    '(?:ending(?:\\s+(?:with|in))?|no\\.?)\\s*[:.-]?\\s*[xX*\u2022]{0,12}(\\d{4})\\b',
    caseSensitive: false,
  );
  static final RegExp _masked4Fallback = RegExp('[xX*\u2022]{2,10}(\\d{4})\\b');

  // UPI / UTR / Ref extraction
  static final RegExp _axisUpiPathPattern = RegExp(
    r'\bUPI/(?:P2M|P2A|P2P|CR|DR)/([A-Za-z0-9]{6,22})/([^.;,\n]+)',
    caseSensitive: false,
  );
  static final RegExp _iciciUpiRefPattern = RegExp(
    r'\bUPI\s*[:#]\s*([A-Za-z0-9]{6,22})',
    caseSensitive: false,
  );
  static final RegExp _refIdPattern = RegExp(
    r'\b(?:upi\s*ref(?:no|erence)?|ref(?:\s*no\.?|\s*#)?|utr(?:\s*no\.?)?|rrn)\s*[:.#/-]?\s*([A-Za-z0-9]{6,22})',
    caseSensitive: false,
  );

  static final RegExp _merchantAtPattern = RegExp(
    r'\b(?:at|to|towards|trf\s+to|transfer\s+to)\s+([A-Za-z0-9][A-Za-z0-9 .,&*/_-]{1,50}?)(?=\s+(?:on|via|using|from|avl|avbl|available|cleared|bal|ref|refno|upi|utr|rrn|not\s+you|if\s+not|call)\b|[.,;]|$)',
    caseSensitive: false,
  );
  static final RegExp _creditFromPattern = RegExp(
    r'\b(?:from|by|transfer\s+from)\s+(?:vpa\s+)?([A-Za-z0-9@._ -]{2,50}?)(?=\s+(?:on|via|using|ref|refno|upi|utr|rrn|avl|avbl|available|bal)\b|[.,;(]|$)',
    caseSensitive: false,
  );
  static final RegExp _iciciCounterpartyPattern = RegExp(
    r';\s*([A-Za-z0-9][A-Za-z0-9 .,&*/_-]{1,40}?)\s+credited\b',
    caseSensitive: false,
  );

  static final RegExp _otpFilter = RegExp(
    r'\botp\b|one[\s-]?time[\s-]?password|verification\s+code|security\s+code|do\s+not\s+share.{0,24}(?:otp|code)',
    caseSensitive: false,
  );
  static final RegExp _promoFilter = RegExp(
    r'pre-approved|apply\s+now|instant\s+loan|congratulations|special\s+offer|click\s+here|limit\s+enhancement|upgrade\s+your\s+card|limited\s+period\s+offer|cashback\s+offer|win\s+up\s+to',
    caseSensitive: false,
  );
  static final RegExp _failedFilter = RegExp(
    r'\bfailed\b|\bdeclined\b|\bunsuccessful\b|could\s+not\s+be\s+processed|transaction.{0,12}rejected|not\s+completed',
    caseSensitive: false,
  );
  static final RegExp _reversedFilter = RegExp(
    r'\breversed\b|\breversal\b',
    caseSensitive: false,
  );
  static final RegExp _futureMandateFilter = RegExp(
    r'will\s+be\s+debited|will\s+be\s+deducted|will\s+be\s+charged|scheduled\s+for|auto[\s-]?debit\s+(?:reminder|scheduled)|upcoming\s+(?:debit|emi|autopay|mandate|si)\b|mandate.{0,20}(?:due|scheduled|registered|created)',
    caseSensitive: false,
  );
  static final RegExp _ccPaymentRejectPattern = RegExp(
    r'\b(?:refund|refunded|cashback|cash\s*back|reward|rewards|reversal|reversed|voucher|emi|converted|spent|debited|purchase)\b|will\s+be\s+debited|auto[\s-]?debit\s+scheduled',
    caseSensitive: false,
  );
  // Never use generic "ending" or masked-account fallbacks for payments.
  static final RegExp _paymentCardTail = RegExp(
    r'\b(?:credit\s+card|card|cc)\b\s*'
    r'(?:(?:no\.?|number)\s*)?(?:ending(?:\s+(?:with|in))?\s*)?'
    r'[:.-]?\s*[xX*\u2022]{0,12}\s*(\d{4})\b',
    caseSensitive: false,
  );
  static final RegExp _ccBillPaymentPhrasePattern = RegExp(
    r'(?:payment\s+of\s+[^\n]{0,48}(?:received|credited)\s+(?:towards|for|against|on)\s+[^\n]{0,48}\b(?:card|cc)\b)'
    r'|(?:payment\s+of\s+[^\n]{0,48}(?:received|credited)[^\n]{0,24}\b(?:credit\s+card|cc)\b)'
    r'|(?:received\s+(?:a\s+)?payment\s+of\s+[^\n]{0,48}(?:for|towards|against)\s+[^\n]{0,48}\b(?:card|cc)\b)'
    r'|(?:bill\s+payment\s+[^\n]{0,56}\b(?:card|cc)\b)'
    r'|(?:thank\s+you\s+for\s+(?:your\s+)?payment\s+[^\n]{0,64}\b(?:card|cc)\b)'
    r'|(?:payment\s+towards\s+[^\n]{0,48}\b(?:card|cc)\b[^\n]{0,36}(?:received|credited))',
    caseSensitive: false,
  );

  static SmsParsedUpdate? parse({
    required int id,
    required String sender,
    required String body,
    required int dateMs,
    String source = 'sms',
  }) {
    return parseDiagnostic(
      id: id,
      sender: sender,
      body: body,
      dateMs: dateMs,
      source: source,
    ).update;
  }

  /// Parses [body] strictly in RAM and returns structured [SmsParseDiagnostic]
  /// explaining why a message matched, was ignored, or remained unmatched.
  static SmsParseDiagnostic parseDiagnostic({
    required int id,
    required String sender,
    required String body,
    required int dateMs,
    String source = 'sms',
  }) {
    final trimmed = body.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (trimmed.isEmpty) {
      return SmsParseDiagnostic(
        smsId: id,
        smsDateMs: dateMs,
        sender: sender,
        status: SmsDiagnosticStatus.ignored,
        reason: 'Non-Financial',
      );
    }

    final lower = trimmed.toLowerCase();

    // 1. Strict Pre-Filter
    if (AlertRules.sensitive.hasMatch(trimmed) || _otpFilter.hasMatch(trimmed)) {
      return SmsParseDiagnostic(
        smsId: id,
        smsDateMs: dateMs,
        sender: sender,
        status: SmsDiagnosticStatus.ignored,
        reason: 'OTP',
      );
    }

    final looksLikeCardBill = AlertRules.bill(trimmed);
    if (_promoFilter.hasMatch(looksLikeCardBill
        ? trimmed.replaceAll(RegExp('click here', caseSensitive: false), '')
        : trimmed)) {
      return SmsParseDiagnostic(
        smsId: id,
        smsDateMs: dateMs,
        sender: sender,
        status: SmsDiagnosticStatus.ignored,
        reason: 'Non-Financial',
      );
    }

    if (_failedFilter.hasMatch(trimmed)) {
      return SmsParseDiagnostic(
        smsId: id,
        smsDateMs: dateMs,
        sender: sender,
        status: SmsDiagnosticStatus.ignored,
        reason: 'Failed Tx',
      );
    }

    // Reversed transactions are ignored unless explicitly an incoming reversal credit.
    final isCreditKeyword =
        lower.contains('credited') ||
        lower.contains('credited back') ||
        lower.contains('refund') ||
        lower.contains('reversal credit');
    if (_reversedFilter.hasMatch(trimmed) && !isCreditKeyword) {
      return SmsParseDiagnostic(
        smsId: id,
        smsDateMs: dateMs,
        sender: sender,
        status: SmsDiagnosticStatus.ignored,
        reason: 'Failed Tx',
      );
    }

    if (!looksLikeCardBill && (_futureMandateFilter.hasMatch(trimmed) ||
        RegExp(r'\b(?:pending|initiated|processing)\b').hasMatch(lower) ||
        (lower.contains('due on') &&
        RegExp(r'emi|nach|ecs|mandate|auto-debit|a/c|acct|account').hasMatch(lower)))) {
      return SmsParseDiagnostic(
        smsId: id,
        smsDateMs: dateMs,
        sender: sender,
        status: SmsDiagnosticStatus.ignored,
        reason: 'Future Mandate',
      );
    }

    if (!looksLikeCardBill &&
        !isCreditKeyword &&
        RegExp(
          r'\b(?:not (?:yet )?(?:received|debited|credited|paid)|not been (?:received|debited|credited)|never received|payment awaited|awaiting payment|reversed)\b',
        ).hasMatch(lower)) {
      return SmsParseDiagnostic(
        smsId: id,
        smsDateMs: dateMs,
        sender: sender,
        status: SmsDiagnosticStatus.unmatched,
        reason: 'Payment requires review',
      );
    }
    final hasCardMention =
        lower.contains('credit card') ||
        lower.contains('card ending') ||
        RegExp(r'\bcard\b').hasMatch(lower);
    if (!looksLikeCardBill &&
        isCreditKeyword &&
        hasCardMention &&
        RegExp(
          r'\b(?:not (?:yet )?(?:received|credited|paid)|not been (?:received|credited)|never received|payment awaited|awaiting payment)\b',
        ).hasMatch(lower)) {
      return SmsParseDiagnostic(
        smsId: id,
        smsDateMs: dateMs,
        sender: sender,
        status: SmsDiagnosticStatus.unmatched,
        reason: 'Payment requires review',
      );
    }
    final bank = _detectBankFromSenderOrBody(sender, trimmed);
    if (bank == null) {
      final looksFinancial =
          _amountPattern.hasMatch(trimmed) ||
          lower.contains('debited') ||
          lower.contains('credited') ||
          lower.contains('a/c') ||
          lower.contains('acct') ||
          lower.contains('credit card');
      return SmsParseDiagnostic(
        smsId: id,
        smsDateMs: dateMs,
        sender: sender,
        status: looksFinancial
            ? SmsDiagnosticStatus.unmatched
            : SmsDiagnosticStatus.ignored,
        reason: looksFinancial ? 'Bank not recognized' : 'Non-Financial',
      );
    }

    final smsTime = DateTime.fromMillisecondsSinceEpoch(dateMs);
    final hasAccountWord =
        lower.contains('a/c') ||
        lower.contains('acct') ||
        lower.contains('account');
    final hasCardWord =
        lower.contains('credit card') ||
        lower.contains('card ending') ||
        RegExp(r'\bcard\b').hasMatch(lower);

    final acctTail = _accountTailPattern.firstMatch(trimmed)?.group(1);
    final cardLast4 =
        _cardLast4Pattern.firstMatch(trimmed)?.group(1) ??
        _endingLast4Pattern.firstMatch(trimmed)?.group(1) ??
        _masked4Fallback.firstMatch(trimmed)?.group(1);
    final refId = _extractReferenceId(trimmed);
    final paymentMode = _detectPaymentMode(trimmed);

    // A lender's acknowledgement is evidence only. It must not be parsed
    // as an incoming bank credit just because it mentions a funding account.
    if (!hasCardWord &&
        RegExp(r'\bemi\b', caseSensitive: false).hasMatch(trimmed) &&
        RegExp(r'\b(?:received|acknowledged)\b').hasMatch(lower) &&
        !RegExp(
          r'\b(?:not|no|never|pending|initiated|awaiting|processing|reversed|refund|credited|if|yet)\b',
        ).hasMatch(lower)) {
      final amount = _amountPattern.allMatches(trimmed).length == 1 ? _parseFirstAmount(_amountPattern, trimmed) : null;
      if (amount != null && amount > 0) {
        final funding = RegExp(r'\bfrom\s+(?:your\s+)?(?:a/c|acct|account)\b')
            .hasMatch(lower);
        return SmsParseDiagnostic(
          smsId: id,
          smsDateMs: dateMs,
          sender: sender,
          status: SmsDiagnosticStatus.matched,
          update: SmsParsedUpdate(
            smsId: id,
            smsDateMs: dateMs,
            type: SmsUpdateType.loanEmiDue,
            bankName: bank,
            accountTail: funding ? acctTail : null,
            amount: amount,
            referenceId: refId,
            txDate: smsTime,
            paymentMode: 'Lender receipt',
            source: source,
            summary: '$bank EMI received',
          ),
        );
      }
    }

    // 2. Credit card bill payment received confirmation
    // Strictly reject refunds, cashback, rewards, reversals, EMI conversions,
    // card spends, vouchers, and scheduled mandates; require explicit bill
    // payment phrasing referencing a credit card.
    final isPaymentReceived =
        !looksLikeCardBill &&
        AlertRules.affirmative(trimmed) &&
        !_ccPaymentRejectPattern.hasMatch(trimmed) &&
        _ccBillPaymentPhrasePattern.hasMatch(trimmed);
    if (isPaymentReceived && !lower.contains('debit card')) {
      final receiptPaise = AlertRules.receiptAmountPaise(trimmed);
      final outstandingPaise = AlertRules.reportedOutstandingPaise(trimmed);
      final amt = receiptPaise != null
          ? receiptPaise / 100
          : (_parseFirstAmount(_amountPattern, trimmed) ??
                _parseFirstAmount(_looseTxAmountPattern, trimmed));
      if (amt == null || amt <= 0) {
        return SmsParseDiagnostic(
          smsId: id,
          smsDateMs: dateMs,
          sender: sender,
          status: SmsDiagnosticStatus.unmatched,
          reason: 'Amount not detected',
        );
      }
      // Require card-specific last4 digits (never substitute an A/c tail for CC payments).
      final tails = _paymentCardTail
          .allMatches(trimmed)
          .map((m) => m[1]!)
          .toSet();
      final last4 = tails.length == 1 ? tails.single : null;
      return SmsParseDiagnostic(
        smsId: id,
        smsDateMs: dateMs,
        sender: sender,
        status: last4 == null
            ? SmsDiagnosticStatus.unmatched
            : SmsDiagnosticStatus.matched,
        reason: last4 == null ? 'Missing exact card last4' : null,
        update: SmsParsedUpdate(
          smsId: id,
          smsDateMs: dateMs,
          type: SmsUpdateType.paymentConfirmation,
          bankName: bank,
          last4: last4,
          accountTail: last4,
          amount: amt,
          reportedOutstanding:
              outstandingPaise == null ? null : outstandingPaise / 100,
          referenceId: refId,
          paymentMode: paymentMode,
          txDate: smsTime,
          isCredit: true,
          source: source,
          summary:
              '$bank payment received (${last4 != null ? "\u2022\u2022 $last4" : "card"}): \u20B9${amt.round()}',
        ),
      );
    }

    // Never fall through to the bank-credit branch for a negated card receipt.
    if (hasCardWord && lower.contains('payment') && !looksLikeCardBill &&
        RegExp(r'\b(?:not received|not credited|yet to receive|awaiting|unpaid)\b').hasMatch(lower)) {
      return SmsParseDiagnostic(smsId: id, smsDateMs: dateMs, sender: sender,
          status: SmsDiagnosticStatus.unmatched, reason: 'Payment unresolved');
    }

    // 3. Credit card bill generated / reminder alert
    if (looksLikeCardBill) {
      final totalDue = AlertRules.total(trimmed);
      if (totalDue == null || totalDue <= 0) {
        return SmsParseDiagnostic(
          smsId: id,
          smsDateMs: dateMs,
          sender: sender,
          status: SmsDiagnosticStatus.unmatched,
          reason: 'Amount not detected',
        );
      }

      final minDue = _parseFirstAmount(_minDuePattern, trimmed);
      final validatedDue = AlertRules.due(trimmed, smsTime);
      final billDate = AlertRules.statementDate(trimmed, smsTime);
      final schedDebit = AlertRules.scheduledDebitDate(trimmed, smsTime);
      final avlLimit = _parseFirstAmount(_avlLimitPattern, trimmed);
      final tails = _paymentCardTail.allMatches(trimmed).map((m) => m[1]!).toSet();
      final last4 = tails.length == 1 ? tails.single : null;
      if ((minDue != null && minDue > totalDue) ||
          RegExp(r'\b(?:remaining|outstanding|balance payable|not received|not credited|reversed|reversal)\b').hasMatch(lower)) {
        return SmsParseDiagnostic(smsId: id, smsDateMs: dateMs, sender: sender,
            status: SmsDiagnosticStatus.unmatched, reason: 'Bill requires reconciliation');
      }

      return SmsParseDiagnostic(
        smsId: id,
        smsDateMs: dateMs,
        sender: sender,
        status: SmsDiagnosticStatus.matched,
        update: SmsParsedUpdate(
          smsId: id,
          smsDateMs: dateMs,
          type: SmsUpdateType.cardBillDue,
          bankName: bank,
          last4: last4,
          accountTail: last4,
          amount: totalDue,
          minDue: minDue,
          dueDay: validatedDue?.day,
          dueDate: validatedDue,
          statementDate: billDate,
          scheduledDebitDate: schedDebit,
          autoDebitScheduled: schedDebit != null,
          availableLimit: avlLimit,
          source: source,
          summary:
              '$bank card bill${last4 != null ? " (\u2022\u2022 $last4)" : ""}: \u20B9${totalDue.round()} due',
        ),
      );
    }

    // 4. Bank account debit / credit / snapshot alerts
    //    Ensure credit card alerts without A/c/Acct/Account fall through to section 5.
    final isDebitCardLinkedToAccount =
        hasAccountWord && lower.contains('debit card');
    final isBankAccountContext =
        hasAccountWord ||
        (!hasCardWord &&
            (lower.contains('credit alert') ||
                lower.contains('upi') &&
                    (lower.contains('debited') ||
                        lower.contains('credited') ||
                        lower.contains('sent') ||
                        lower.contains('received'))));
    if (isBankAccountContext || isDebitCardLinkedToAccount) {
      final avlBal = _parseFirstAmount(_avlBalPattern, trimmed);
      final direction = _detectBankDirection(trimmed);
      final tail = acctTail ?? cardLast4;
      final last4 = (tail != null && tail.length == 4) ? tail : null;

      if (direction != null) {
        final isCredit = direction == 'credit';
        final txAmt = _extractBankTxAmount(trimmed, avlBal);
        if (txAmt == null || txAmt <= 0) {
          if (avlBal != null) {
            return SmsParseDiagnostic(
              smsId: id,
              smsDateMs: dateMs,
              sender: sender,
              status: SmsDiagnosticStatus.matched,
              update: SmsParsedUpdate(
                smsId: id,
                smsDateMs: dateMs,
                type: SmsUpdateType.bankBalance,
                bankName: bank,
                last4: last4,
                accountTail: tail,
                amount: avlBal,
                hasTransaction: false,
                availableBalance: avlBal,
                referenceId: refId,
                paymentMode: paymentMode,
                txDate: smsTime,
                isCredit: isCredit,
                source: source,
                summary:
                    '$bank balance${tail != null ? " (\u2022\u2022 $tail)" : ""}: \u20B9${avlBal.round()}',
              ),
            );
          }
          return SmsParseDiagnostic(
            smsId: id,
            smsDateMs: dateMs,
            sender: sender,
            status: SmsDiagnosticStatus.unmatched,
            reason: 'Amount not detected',
          );
        }

        final counterparty = _extractBankCounterparty(
          trimmed,
          isCredit: isCredit,
          fallbackBank: bank,
        );
        // Use bankBalance when Avl Bal snapshot is present so callers & legacy
        // tests expecting bankBalance on snapshot alerts remain compatible;
        // BankBalanceEngine uses availableBalance != null for Snapshot Priority.
        final updateType = avlBal != null
            ? SmsUpdateType.bankBalance
            : (isCredit ? SmsUpdateType.bankCredit : SmsUpdateType.bankDebit);
        final summary = avlBal != null
            ? '$bank ${isCredit ? "credit" : "debit"}${tail != null ? " (\u2022\u2022 $tail)" : ""}: \u20B9${txAmt.round()} \u00B7 Bal \u20B9${avlBal.round()}'
            : '$bank ${isCredit ? "credit" : "debit"}${tail != null ? " (\u2022\u2022 $tail)" : ""}: \u20B9${txAmt.round()}${counterparty.isNotEmpty ? " \u00B7 $counterparty" : ""}';

        return SmsParseDiagnostic(
          smsId: id,
          smsDateMs: dateMs,
          sender: sender,
          status: SmsDiagnosticStatus.matched,
          update: SmsParsedUpdate(
            smsId: id,
            smsDateMs: dateMs,
            type: updateType,
            bankName: bank,
            last4: last4,
            accountTail: tail,
            amount: txAmt,
            hasTransaction: true,
            availableBalance: avlBal,
            counterparty: counterparty,
            merchant: counterparty,
            paymentMode: !isCredit && RegExp(r'\bemi\b').hasMatch(lower)
                ? 'EMI'
                : paymentMode,
            referenceId: refId,
            txDate: smsTime,
            isCredit: isCredit,
            source: source,
            summary: summary,
          ),
        );
      }

      if (avlBal != null) {
        return SmsParseDiagnostic(
          smsId: id,
          smsDateMs: dateMs,
          sender: sender,
          status: SmsDiagnosticStatus.matched,
          update: SmsParsedUpdate(
            smsId: id,
            smsDateMs: dateMs,
            type: SmsUpdateType.bankBalance,
            bankName: bank,
            last4: last4,
            accountTail: tail,
            amount: avlBal,
                hasTransaction: false,
            availableBalance: avlBal,
            referenceId: refId,
            paymentMode: paymentMode,
            txDate: smsTime,
            source: source,
            summary:
                '$bank balance${tail != null ? " (\u2022\u2022 $tail)" : ""}: \u20B9${avlBal.round()}',
          ),
        );
      }
    }

    // 5. Real-time credit card spend / refund alert (unbilled tracker)
    final isCardSpendAlert =
        (hasCardWord || cardLast4 != null) &&
        !hasAccountWord &&
        (lower.contains('spent') ||
            lower.contains('debited for') ||
            lower.contains('used for') ||
            lower.contains('charged') ||
            lower.contains('transaction of') ||
            lower.contains('refund') ||
            lower.contains('cashback') ||
            lower.contains('credited back'));
    if (isCardSpendAlert) {
      final amt =
          _parseFirstAmount(_amountPattern, trimmed) ??
          _parseFirstAmount(_looseTxAmountPattern, trimmed);
      if (amt == null || amt <= 0) {
        return SmsParseDiagnostic(
          smsId: id,
          smsDateMs: dateMs,
          sender: sender,
          status: SmsDiagnosticStatus.unmatched,
          reason: 'Amount not detected',
        );
      }

      final isCredit =
          lower.contains('refund') ||
          lower.contains('cashback') ||
          lower.contains('reversed') ||
          lower.contains('credited back');
      final rawMerchant = _merchantAtPattern
          .firstMatch(trimmed)
          ?.group(1)
          ?.trim();
      final merchant = (rawMerchant != null && rawMerchant.length >= 2)
          ? rawMerchant
          : (isCredit ? '$bank Card Refund' : '$bank Card Spend');
      final txDateRaw = _txDatePattern.firstMatch(trimmed)?.group(1);
      final parsedDate = StatementTextUtils.parseDate(
        txDateRaw,
        fallbackYear: smsTime.year,
      );
      final txDate = parsedDate ?? smsTime;
      final avlLimit = _parseFirstAmount(_avlLimitPattern, trimmed);

      return SmsParseDiagnostic(
        smsId: id,
        smsDateMs: dateMs,
        sender: sender,
        status: SmsDiagnosticStatus.matched,
        update: SmsParsedUpdate(
          smsId: id,
          smsDateMs: dateMs,
          type: SmsUpdateType.cardSpend,
          bankName: bank,
          last4: cardLast4,
          accountTail: cardLast4,
          amount: amt,
          merchant: merchant,
          counterparty: merchant,
          paymentMode: 'CARD',
          referenceId: refId,
          txDate: DateTime(txDate.year, txDate.month, txDate.day),
          isCredit: isCredit,
          availableLimit: avlLimit,
          source: source,
          summary:
              '$bank ${isCredit ? "refund" : "spend"}${cardLast4 != null ? " (\u2022\u2022 $cardLast4)" : ""}: \u20B9${amt.round()} at $merchant',
        ),
      );
    }

    // 6. Executed Loan EMI debit confirmation (future mandates were filtered in step 1)
    final isLoanEmi =
        lower.contains('emi') &&
        (lower.contains('debited') ||
            lower.contains('auto-debit') ||
            lower.contains('ecs') ||
            lower.contains('nach'));
    if (isLoanEmi) {
      final amt = _parseFirstAmount(_amountPattern, trimmed);
      if (amt == null || amt <= 0) {
        return SmsParseDiagnostic(
          smsId: id,
          smsDateMs: dateMs,
          sender: sender,
          status: SmsDiagnosticStatus.unmatched,
          reason: 'Amount not detected',
        );
      }
      final dueDateRaw = _dueDatePattern.firstMatch(trimmed)?.group(1);
      final dueDate = StatementTextUtils.parseDate(
        dueDateRaw,
        fallbackYear: smsTime.year,
      );
      return SmsParseDiagnostic(
        smsId: id,
        smsDateMs: dateMs,
        sender: sender,
        status: SmsDiagnosticStatus.matched,
        update: SmsParsedUpdate(
          smsId: id,
          smsDateMs: dateMs,
          type: SmsUpdateType.loanEmiDue,
          bankName: bank,
          last4: cardLast4,
          accountTail: acctTail ?? cardLast4,
          amount: amt,
          dueDay: dueDate?.day,
          dueDate: dueDate,
          txDate: smsTime,
          source: source,
          summary: '$bank EMI alert: \u20B9${amt.round()}',
        ),
      );
    }

    final hasAmount = _amountPattern.hasMatch(trimmed);
    return SmsParseDiagnostic(
      smsId: id,
      smsDateMs: dateMs,
      sender: sender,
      status: hasAmount
          ? SmsDiagnosticStatus.unmatched
          : SmsDiagnosticStatus.ignored,
      reason: hasAmount ? 'Unrecognized format' : 'Non-Financial',
    );
  }

  /// Determines bank debit vs credit while protecting against the ICICI trap:
  /// `ICICI Bank Acct XX234 debited for Rs 500.00 on 26-Aug-26; MERCHANT credited.`
  static String? _detectBankDirection(String body) {
    final primaryClause = body.contains(';') ? body.split(';').first : body;
    final primaryLower = primaryClause.toLowerCase();
    final fullLower = body.toLowerCase();

    // Explicit account-level debit always wins (never let "; MERCHANT credited" flip it).
    final explicitDebit = RegExp(
      r'(?:a/c|acct|account)[^;.\n]{0,36}\b(?:debited|withdrawn|transferred\s+from|paid|sent)\b|\b(?:debited|withdrawn|transferred)\s+(?:by|for|from)\b|\bsent\b[^;.\n]{0,40}\bfrom\b[^;.\n]{0,30}(?:a/c|acct|account)|\btrf\s+to\b',
      caseSensitive: false,
    );
    if (explicitDebit.hasMatch(primaryClause)) return 'debit';

    final explicitCredit = RegExp(
      r'(?:a/c|acct|account)[^;.\n]{0,36}\b(?:credited|received|deposited)\b|\b(?:credited|deposited|received)\s+(?:by|to|in|into|with)\b|\bcredit\s+alert\b|\brefund\b',
      caseSensitive: false,
    );
    if (explicitCredit.hasMatch(primaryClause)) return 'credit';

    if (primaryLower.contains('debited') ||
        primaryLower.contains('sent') ||
        primaryLower.contains('withdrawn') ||
        primaryLower.contains('paid') ||
        primaryLower.contains('trf to') ||
        primaryLower.contains('transferred from')) {
      return 'debit';
    }
    if (primaryLower.contains('credited') ||
        primaryLower.contains('received') ||
        primaryLower.contains('deposited') ||
        primaryLower.contains('refund')) {
      return 'credit';
    }
    if (fullLower.contains('debited')) return 'debit';
    if (fullLower.contains('credited')) return 'credit';
    return null;
  }

  static double? _extractBankTxAmount(String body, double? avlBal) {
    final primaryClause = body.contains(';') ? body.split(';').first : body;

    // Exclude Avl Bal snippet so we grab the actual transaction amount.
    final balStrip = primaryClause.replaceAll(_avlBalPattern, ' ');
    final loose = _parseFirstAmount(_looseTxAmountPattern, balStrip);
    if (loose != null && loose > 0) return loose;

    final curr = _parseFirstAmount(_amountPattern, balStrip);
    if (curr != null && curr > 0) return curr;

    // Fallback: look across full body minus Avl Bal.
    final fullStrip = body.replaceAll(_avlBalPattern, ' ');
    final fallback =
        _parseFirstAmount(_amountPattern, fullStrip) ??
        _parseFirstAmount(_looseTxAmountPattern, fullStrip);
    if (fallback != null && fallback > 0) {
      if (avlBal != null && (fallback - avlBal).abs() < 0.001) return null;
      return fallback;
    }
    return null;
  }

  static String? _extractReferenceId(String body) {
    final axisMatch = _axisUpiPathPattern.firstMatch(body);
    if (axisMatch != null) return axisMatch.group(1);

    final iciciMatch = _iciciUpiRefPattern.firstMatch(body);
    if (iciciMatch != null) return iciciMatch.group(1);

    final refMatch = _refIdPattern.firstMatch(body);
    if (refMatch != null) return refMatch.group(1);
    return null;
  }

  static String _detectPaymentMode(String body) {
    final lower = body.toLowerCase();
    if (lower.contains('upi') || lower.contains('vpa')) return 'UPI';
    if (lower.contains('imps')) return 'IMPS';
    if (lower.contains('neft')) return 'NEFT';
    if (lower.contains('atm') || lower.contains('cash withdrawal')) {
      return 'ATM';
    }
    if (lower.contains('debit card') ||
        lower.contains('pos') ||
        lower.contains('credit card')) {
      return 'CARD';
    }
    return 'OTHER';
  }

  static String _extractBankCounterparty(
    String body, {
    required bool isCredit,
    required String fallbackBank,
  }) {
    final axisMatch = _axisUpiPathPattern.firstMatch(body);
    if (axisMatch != null) {
      final cp = axisMatch.group(2)?.trim() ?? '';
      final cleaned = cp
          .replaceAll(
            RegExp(r'\s+(?:avl|bal|ref|not\s+you).*$', caseSensitive: false),
            '',
          )
          .trim();
      if (cleaned.length >= 2) return cleaned;
    }

    if (!isCredit) {
      final iciciMatch = _iciciCounterpartyPattern.firstMatch(body);
      if (iciciMatch != null) {
        final cp = iciciMatch.group(1)!.trim();
        if (cp.length >= 2) return cp;
      }
      final toMatch = _merchantAtPattern.firstMatch(body)?.group(1)?.trim();
      if (toMatch != null && toMatch.length >= 2) return toMatch;
      return '$fallbackBank Debit';
    }

    final fromMatch = _creditFromPattern.firstMatch(body)?.group(1)?.trim();
    if (fromMatch != null && fromMatch.length >= 2) return fromMatch;
    return '$fallbackBank Credit';
  }

  static double? _parseFirstAmount(RegExp pattern, String text) {
    final m = pattern.firstMatch(text);
    if (m == null) return null;
    return StatementTextUtils.parseAmount(m.group(1));
  }

  static String? _detectBankFromSenderOrBody(String sender, String body) {
    // Strip standard Indian DLT header prefixes/suffixes (e.g. VM-HDFCBK-S -> HDFCBK).
    final normSender = sender
        .toUpperCase()
        .replaceAll(RegExp(r'^[A-Z]{2}[-_]'), '')
        .replaceAll(RegExp(r'[-_][STPG]$'), '');
    final senderLower = normSender.toLowerCase();

    if (senderLower.contains('hdfcbk') ||
        senderLower.contains('hdfccc') ||
        senderLower.contains('hdfc')) {
      return 'HDFC';
    }
    if (senderLower.contains('sbiupi') ||
        senderLower.contains('sbiinb') ||
        senderLower.contains('sbicrd') ||
        senderLower.contains('sbipsg') ||
        senderLower.contains('sbiln') ||
        senderLower.contains('sbmsms') ||
        senderLower.contains('cbssbi') ||
        senderLower.contains('atmsbi') ||
        senderLower.contains('sbi')) {
      return 'SBI';
    }
    if (senderLower.contains('icicib') ||
        senderLower.contains('icicic') ||
        senderLower.contains('icici')) {
      return 'ICICI';
    }
    if (senderLower.contains('axisbk') ||
        senderLower.contains('axiscc') ||
        senderLower.contains('axis')) {
      return 'Axis';
    }
    if (senderLower.contains('kotakb') ||
        senderLower.contains('kotak') ||
        senderLower.contains('kmbl')) {
      return 'Kotak';
    }
    if (senderLower.contains('idfcfb') ||
        senderLower.contains('idfcbk') ||
        senderLower.contains('idfc')) {
      return 'IDFC';
    }
    if (senderLower.contains('bobtxn') ||
        senderLower.contains('bobsms') ||
        senderLower.contains('bobcrd') ||
        senderLower.contains('baroda')) {
      return 'BOB';
    }
    if (senderLower.contains('pnbsms') || senderLower.contains('pnb')) {
      return 'PNB';
    }
    if (senderLower.contains('canbnk') || senderLower.contains('canara')) {
      return 'Canara';
    }
    if (senderLower.contains('unionb') ||
        senderLower.contains('uboi') ||
        senderLower.contains('ubin')) {
      return 'Union';
    }
    if (senderLower.contains('fedbnk') ||
        senderLower.contains('fedcrd') ||
        senderLower.contains('federal')) {
      return 'Federal';
    }
    if (RegExp(r'^iob(?:bank|bnk|sms|txn|inb|net|cc)?$').hasMatch(senderLower)) {
      return 'IOB';
    }
    if (senderLower.contains('ippb')) {
      return 'IPPB';
    }
    if (senderLower.contains('amex')) {
      return 'Amex';
    }
    if (senderLower.contains('indusb') || senderLower.contains('indus')) {
      return 'IndusInd';
    }

    final bodyLower = body.toLowerCase();
    if (bodyLower.contains('hdfc')) return 'HDFC';
    if (bodyLower.contains('state bank') ||
        RegExp(r'\bsbi\b').hasMatch(bodyLower)) {
      return 'SBI';
    }
    if (bodyLower.contains('icici')) return 'ICICI';
    if (bodyLower.contains('axis')) return 'Axis';
    if (bodyLower.contains('kotak')) return 'Kotak';
    if (bodyLower.contains('idfc')) return 'IDFC';
    if (bodyLower.contains('bank of baroda') ||
        RegExp(r'\bbob\b').hasMatch(bodyLower)) {
      return 'BOB';
    }
    if (bodyLower.contains('punjab national') ||
        RegExp(r'\bpnb\b').hasMatch(bodyLower)) {
      return 'PNB';
    }
    if (bodyLower.contains('canara')) return 'Canara';
    if (bodyLower.contains('union bank')) return 'Union';
    if (bodyLower.contains('federal bank') || bodyLower.contains('fedbnk')) {
      return 'Federal';
    }
    if (bodyLower.contains('indian overseas bank') || RegExp(r'\biob\b').hasMatch(bodyLower)) return 'IOB';
    if (bodyLower.contains('ippb') || bodyLower.contains('india post')) {
      return 'IPPB';
    }
    if (bodyLower.contains('amex') || bodyLower.contains('american express')) {
      return 'Amex';
    }
    if (bodyLower.contains('indusind')) return 'IndusInd';
    return null;
  }
}

/// Redacts sensitive personal data before copying SMS debugger logs.
abstract final class SmsRedactor {
  static final RegExp _upiPattern = RegExp(
    r'\b[A-Za-z0-9._-]{2,}@[A-Za-z0-9.-]{2,}\b',
  );
  static final RegExp _acctMaskPattern = RegExp(
    '(a/c|acct|account|card)(\\s*(?:no\\.?|number|ending(?:\\s+(?:with|in))?)?\\s*[:.-]?\\s*)([0-9xX*\u2022]{4,18})(\\d{4})\\b',
    caseSensitive: false,
  );
  static final RegExp _salutationPattern = RegExp(
    r'\b(Dear|dear|Hi|hi|Hello|hello)\s+(?:(?:Mr|Ms|Mrs|Dr|MR|MS|MRS|DR)\.?\s+)?([A-Za-z]{2,24}(?:\s+[A-Za-z]{2,24})?)',
  );
  static final RegExp _refValuePattern = RegExp(
    r'\b(upi\s*ref(?:no|erence)?|ref(?:\s*no\.?|\s*#)?|utr(?:\s*no\.?)?|rrn|upi)\s*([:.#/-]?\s*)([A-Za-z0-9]{6,22})\b',
    caseSensitive: false,
  );
  static final RegExp _longDigitsPattern = RegExp(
    r'\b(?:\+?91[- ]?)?[6-9]\d{9}\b|\b\d{6,}\b',
  );

  static String redact(String raw) {
    var out = raw;
    out = out.replaceAll(_upiPattern, '[UPI_ID]');
    out = out.replaceAllMapped(
      _acctMaskPattern,
      (m) => '${m.group(1)}${m.group(2)}XXXX${m.group(4)}',
    );
    out = out.replaceAllMapped(
      _refValuePattern,
      (m) => '${m.group(1)}${m.group(2)}[REF]',
    );
    out = out.replaceAllMapped(_salutationPattern, (m) {
      final name = (m.group(2) ?? '').trim();
      final tokens = name.toLowerCase().split(RegExp(r'\s+'));
      const genericWords = {
        'upi',
        'customer',
        'user',
        'sir',
        'madam',
        'cardholder',
        'member',
        'valued',
        'guest',
        'client',
        'bank',
      };
      if (tokens.every(genericWords.contains)) {
        return m.group(0)!;
      }
      return '${m.group(1)} [NAME]';
    });
    out = out.replaceAllMapped(_longDigitsPattern, (m) {
      final s = m.group(0)!;
      if (s.length == 10 || s.startsWith('+91')) return '[PHONE]';
      return '[REF]';
    });
    return out;
  }
}
