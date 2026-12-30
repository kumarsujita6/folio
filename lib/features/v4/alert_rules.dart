import '../statements/parser/statement_text_utils.dart';

/// Parse only structured facts. No URL, creditor identifier or SMS body is retained.
abstract final class AlertRules {
  static const version = 4;
  static RegExp rx(String pattern) => RegExp(pattern, caseSensitive: false);
  static final sensitive = rx(
    r'\b(?:otp|one[ -]?time password|pin|cvv|security code|verification code|password|passcode)\b',
  );
  static final invalidReceipt = rx(
    r'\b(?:not|no(?!\s*[.:#]|\s+(?:[xX*\u2022]|\d))|never|yet|pending|failed|declined|unsuccessful|awaiting|initiated|processing|revers(?:ed|al)|refund(?:ed)?|disputed|cancelled|scheduled|will|if|please|request(?:ed)?|overdue|reminder|payable|due|bounced|returned|unsuccessful|rejected|outstanding)\b',
  );
  static final receipt = rx(
    r'\b(?:received (?:a |your )?payment|payment\b.{0,55}\b(?:received|credited|posted|successful)|thank you for your payment)\b',
  );
  static final _currency = rx(r'(?:\binr\b|\brs\.?|\u20b9)\s*\d');
  static bool affirmative(String body) {
    if (invalidReceipt.hasMatch(body)) return false;
    if (!receipt.hasMatch(body)) return false;
    final count = _currency.allMatches(body).length;
    if (count == 1) return true;
    // Allow a second currency figure strictly when the message explicitly
    // separates the remaining/available balance in another clause.
    if (count == 2 &&
        rx(r'\b(?:remaining|outstanding|avl\.?\s*(?:lmt|limit|bal(?:ance)?)|available\s+(?:credit\s+)?(?:limit|balance)|balance\s+(?:payable|is))\b')
            .hasMatch(body) &&
        rx(r'\bpayment\s+of\s+(?:INR|Rs\.?|\u20b9)\s*[0-9]').hasMatch(body)) {
      return true;
    }
    return false;
  }
  static final explicitTotal = rx(
    r'\b(?:total\s*(?:amt\.?|amount)?\s*due|tad|bill\s+(?:amount|amt\.?|of))\s*(?:is\s*)?[:=\-]?\s*(?:INR|Rs\.?|\u20b9)?\s*([0-9][0-9,]*(?:\.\d{1,2})?)(?![\d,/]|[.-]\d)',
  );
  static final _min = rx(
    r'\b(?:minimum|min)\s*(?:amount|amt\.?)?\s*due\b|\bmad\b',
  );
  static final _card = rx(r'\b(?:credit\s+card|card\s+(?:ending|xx)|cc\b)');
  static final _intent = rx(
    r'\b(?:bill payment|bill generated|bill is generated|statement generated|statement is generated|stmt generated|bill due|payment due|payable by|due on|due by)\b',
  );
  static bool bill(String s) => _card.hasMatch(s) && !affirmative(s) &&
      (explicitTotal.hasMatch(s) || _min.hasMatch(s) || _intent.hasMatch(s));
  static final _request = rx(
    r'\b(?:bill payment of|payment due|amount due|payable amount|bill generated for|bill of|bill amount|bill is)\s*[:=]?\s*(?:INR|Rs\.?|\u20b9)\s*(\d[\d,]*(?:\.\d{1,2})?)(?![\d,/]|[.-]\d)',
  );

  static final _billDate = rx(
    r'\b(?:bill|statement|stmt)\s+date\s*(?:is\s*)?[:=\-]?\s*(\d{4}[-/]\d{1,2}[-/]\d{1,2}|\d{1,2}[-/.]\d{1,2}[-/.]\d{2,4}|\d{1,2}[\s-]*[a-z]{3,9}(?:[,\s-]*\d{2,4})?)\b',
  );
  static final _schedDebit = rx(
    r'\b(?:will\s+be\s+debited|will\s+be\s+deducted|will\s+be\s+charged|auto[ -]?debit(?:ed)?|scheduled)\s+(?:on|for)\s*(?:is\s*)?[:=\-]?\s*(\d{4}[-/]\d{1,2}[-/]\d{1,2}|\d{1,2}[-/.]\d{1,2}[-/.]\d{2,4}|\d{1,2}[\s-]*[a-z]{3,9}(?:[,\s-]*\d{2,4})?)\b',
  );
  static final _outstanding = rx(
    r'\b(?:remaining|outstanding|balance\s+payable)\s*(?:amount|amt\.?|due|balance|bal\.?)?\s*(?:is\s*)?[:=\-]?\s*(?:INR|Rs\.?|\u20b9)\s*([0-9][0-9,]*(?:\.\d{1,2})?)(?![\d,/]|[.-]\d)',
  );
  static final _paymentOf = rx(
    r'\b(?:payment\s+of|received\s+(?:a\s+)?payment\s+of)\s*(?:INR|Rs\.?|\u20b9)\s*([0-9][0-9,]*(?:\.\d{1,2})?)(?![\d,/]|[.-]\d)',
  );

  static DateTime? statementDate(String body, DateTime received) {
    final today = DateTime.utc(received.year, received.month, received.day);
    final choices = <DateTime>{};
    for (final match in _billDate.allMatches(body)) {
      final raw = match[1]!;
      for (final year in [received.year - 1, received.year, received.year + 1]) {
        final d = StatementTextUtils.parseDate(raw, fallbackYear: year);
        if (d == null) continue;
        final delta = DateTime.utc(d.year, d.month, d.day).difference(today).inDays;
        if (delta >= -60 && delta <= 7) choices.add(d);
      }
    }
    return choices.length == 1 ? choices.single : null;
  }

  static DateTime? scheduledDebitDate(String body, DateTime received) {
    final today = DateTime.utc(received.year, received.month, received.day);
    final choices = <DateTime>{};
    for (final match in _schedDebit.allMatches(body)) {
      final raw = match[1]!;
      for (final year in [received.year - 1, received.year, received.year + 1]) {
        final d = StatementTextUtils.parseDate(raw, fallbackYear: year);
        if (d == null) continue;
        final delta = DateTime.utc(d.year, d.month, d.day).difference(today).inDays;
        if (delta >= -15 && delta <= 60) choices.add(d);
      }
    }
    return choices.length == 1 ? choices.single : null;
  }

  static int? minDuePaise(String body) {
    final m = rx(
      r'(?:\b(?:minimum|min)\s*(?:amount|amt\.?)?\s*due|\bmad\b)[^0-9\n]{0,16}(?:INR|Rs\.?|\u20b9)?\s*([0-9][0-9,]*(?:\.\d{1,2})?)(?![\d,/]|[.-]\d)',
    ).firstMatch(body);
    return m == null ? null : paise(m[1]);
  }

  static int? reportedOutstandingPaise(String body) {
    if (rx(r'\b(?:usd|eur|gbp|aed)\b').hasMatch(body)) return null;
    final matches = _outstanding.allMatches(body).map((m) => paise(m[1])).toSet();
    return matches.length == 1 ? matches.single : null;
  }

  static int? receiptAmountPaise(String body) {
    if (rx(r'\b(?:usd|eur|gbp|aed)\b').hasMatch(body)) return null;
    final explicit = _paymentOf.allMatches(body).map((m) => paise(m[1])).toSet();
    if (explicit.length == 1 && explicit.single != null) return explicit.single;
    return null;
  }

  static int? paise(String? value) {
    if (value == null || !RegExp(
      r'^(?:\d+|\d{1,3}(?:,\d{3})+|\d{1,2}(?:,\d{2})+,\d{3})(?:\.\d{1,2})?$',
    ).hasMatch(value)) {
      return null;
    }
    final p = value.replaceAll(',', '').split('.');
    if (p.first.length > 12) return null;
    return int.parse(p.first) * 100 +
        (p.length == 1 ? 0 : int.parse(p.last.padRight(2, '0')));
  }

  static double? total(String body) {
    final matches = explicitTotal.allMatches(body).toList();
    if(rx(r'\b(?:usd|eur|gbp|aed)\b').hasMatch(body)) return null;
    if(matches.any((m)=>rx(r'\b(?:jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*\b')
        .hasMatch(body.substring(m.end).trimLeft().split(' ').first))) {
      return null;
    }
    if(matches.isEmpty && _min.hasMatch(body)) return null;
    final candidates = matches.isNotEmpty ? matches : _request.allMatches(body)
        .where((m) => !rx(r'\bmin(?:imum)?\s*$').hasMatch(body.substring(0, m.start))).toList();
    final values = candidates.map((m) => paise(m[1])).toSet();
    if (values.length != 1 || values.single == null) return null;
    return values.single! / 100;
  }

  static final _date = rx(
    r'\b(?:due(?:\s+(?:on|by|date|is))?|payable by|pay by|by|debit(?:ed)? on|scheduled for|renew(?:s|al)? on)\s*(?:is\s+)?[:=\-]?\s*(\d{4}[-/]\d{1,2}[-/]\d{1,2}|\d{1,2}[-/.]\d{1,2}[-/.]\d{2,4}|\d{1,2}[\s-]*[a-z]{3,9}(?:[,\s-]*\d{2,4})?)\b',
  );
  static DateTime? due(String body, DateTime received) {
    final today = DateTime.utc(received.year, received.month, received.day);
    final choices = <DateTime>{};
    for (final match in _date.allMatches(body)) {
      final raw = match[1]!;
      for (final year in [received.year - 1, received.year, received.year + 1]) {
        final d = StatementTextUtils.parseDate(raw, fallbackYear: year);
        if (d == null) continue;
        final delta = DateTime.utc(d.year, d.month, d.day).difference(today).inDays;
        if (delta >= -45 && delta <= 60) choices.add(d);
      }
    }
    return choices.length == 1 ? choices.single : null;
  }

  static bool allowedSender(String sender) =>
      RegExp(r'^(?:[A-Za-z]{2}-)?[A-Za-z0-9]{3,12}(?:-[A-Za-z])?$')
          .hasMatch(sender) && !RegExp(r'^\d+$').hasMatch(sender);
  static bool reliableReference(String? ref) => ref != null &&
      RegExp(r'^[a-zA-Z0-9]{8,22}$').hasMatch(ref) &&
      RegExp(r'\d').hasMatch(ref) && !RegExp(r'^(.)\1+$').hasMatch(ref);

  static final _categories = <String, RegExp>{
    'Electricity': rx(r'\b(?:tpsodl|tpnodl|tpwodl|tpcodl|electricity|power bill)\b'),
    'Telecom': rx(r'\b(?:jio|airtel|bsnl|broadband|fiber|fibre|postpaid|mobile bill)\b'),
    'Insurance': rx(r'\b(?:rpli|pli|lic|insurance|premium due)\b'),
    'Investment': rx(r'\b(?:sip|mutual fund|recurring deposit|rd instalment)\b'),
    'Subscription': rx(r'\b(?:netflix|spotify|google one|subscription|membership)\b'),
    'Household': rx(r'\b(?:rent|tuition fee|school fees?|maintenance bill)\b'),
    'Loan EMI': rx(r'\b(?:emi|instalment|installment)\b'),
    'Mandate': rx(r'\b(?:autopay|auto[ -]?debit|nach|ecs|mandate)\b'),
  };
  static final _scheduled = rx(
    r'\b(?:due|payable|scheduled|renewal|renews|upcoming|will be charged|will be debited|will be deducted|pay by|bill generated)\b',
  );
  static final _amount = rx(
    r'(?:INR|Rs\.?|\u20b9)\s*(\d[\d,]*(?:\.\d{1,2})?)(?![\d,/]|[.-]\d)',
  );
  /// Only review suggestions. Never turn a mandate into a ledger debit.
  static ({String category, int? amount, int? minDue, DateTime? dueAt, String reason})?
      suggestion(String sender, String text, DateTime received) {
    final body = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (!allowedSender(sender) || sensitive.hasMatch(body) ||
        rx(r'\b(?:apply now|pre[ -]?approved|special offer|loan offer|cashback offer|win up to)\b').hasMatch(body)) {
      return null;
    }
    final header = sender.toUpperCase().replaceFirst(RegExp(r'^[A-Z]{2}-'), '')
        .replaceFirst(RegExp(r'-[A-Z]$'), '');
    final category = _card.hasMatch(body) ? 'Card' :
        _categories.entries.where((e) => e.value.hasMatch('$header $body')).firstOrNull?.key;
    if (category == null) return null;
    final failure = rx(r'\b(?:not received|unsuccessful|failed|declined|returned|bounced|reversal|reversed|pending|initiated|awaiting|processing)\b').hasMatch(body);
    if (!failure && !_scheduled.hasMatch(body) && !bill(body)) return null;
    final candidates = _amount.allMatches(body).map((m) => paise(m[1])).toSet();
    final exact = total(body);
    final minP = _min.hasMatch(body) ? minDuePaise(body) : null;
    final amount = exact != null ? (exact * 100).round() :
        _min.hasMatch(body) || candidates.length != 1 ||
        rx(r'\b(?:limit|bal|balance|usd|eur|gbp|aed)\b').hasMatch(body) ? null : candidates.single;
    return (category: category, amount: amount, minDue: minP, dueAt: due(body, received),
        reason: failure ? 'Check payment' : category == 'Card' ? 'Check statement' : 'Expected payment');
  }
}
