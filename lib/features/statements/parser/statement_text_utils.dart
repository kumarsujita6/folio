import 'statement_models.dart';

/// Shared date, INR amount, issuer, fee, and EMI detection helpers for Indian
/// bank credit card statements.
abstract final class StatementTextUtils {
  static const Map<String, int> _months = {
    'jan': 1,
    'january': 1,
    'feb': 2,
    'february': 2,
    'mar': 3,
    'march': 3,
    'apr': 4,
    'april': 4,
    'may': 5,
    'jun': 6,
    'june': 6,
    'jul': 7,
    'july': 7,
    'aug': 8,
    'august': 8,
    'sep': 9,
    'sept': 9,
    'september': 9,
    'oct': 10,
    'october': 10,
    'nov': 11,
    'november': 11,
    'dec': 12,
    'december': 12,
  };

  /// Parses Indian/international formatted currency strings like `1,24,500.00`,
  /// `Rs. 14,320.50`, `INR 9,850`, `\u20B9 91.26`, or `450.00`.
  static double? parseAmount(String? raw) {
    if (raw == null) return null;
    final cleaned = raw
        .replaceAll('\u20B9', '')
        .replaceAll(RegExp(r'\b(?:INR|Rs\.?)\b', caseSensitive: false), '')
        .replaceAll(',', '')
        .replaceAll(RegExp(r'\s+'), '')
        .replaceAll(RegExp(r'^[+-]'), '')
        .replaceAll(RegExp(r'(?:CR|DR)$', caseSensitive: false), '')
        .trim();
    if (cleaned.isEmpty) return null;
    final parsed = double.tryParse(cleaned);
    if (parsed == null || parsed.isNaN || parsed.isInfinite) return null;
    return parsed.abs();
  }

  /// Parses dates in common Indian statement formats:
  /// `DD/MM/YYYY`, `DD-MM-YYYY`, `DD/MM/YY`, `DD MMM YYYY`, `DD-MMM-YYYY`,
  /// `DD MMM, YYYY`, `YYYY-MM-DD`, or `DD MMM` (using [fallbackYear]).
  static DateTime? parseDate(String? raw, {int? fallbackYear}) {
    if (raw == null) return null;
    final s = raw.trim().replaceAll(',', ' ').replaceAll(RegExp(r'\s+'), ' ');

    // YYYY-MM-DD
    final iso = RegExp(r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})$').firstMatch(s);
    if (iso != null) {
      return _validDate(
        int.parse(iso.group(1)!),
        int.parse(iso.group(2)!),
        int.parse(iso.group(3)!),
      );
    }

    // DD/MM/YYYY or DD-MM-YYYY or DD/MM/YY
    final dmy = RegExp(r'^(\d{1,2})[-/.](\d{1,2})[-/.](\d{2,4})$').firstMatch(s);
    if (dmy != null) {
      var year = int.parse(dmy.group(3)!);
      if (year < 100) year += 2000;
      return _validDate(
        year,
        int.parse(dmy.group(2)!),
        int.parse(dmy.group(1)!),
      );
    }

    // DD MMM YYYY or DD-MMM-YY or DD MMM
    final dMonY = RegExp(
      r'^(\d{1,2})[\s-]+([A-Za-z]{3,9})(?:[\s-]+(\d{2,4}))?$',
    ).firstMatch(s);
    if (dMonY != null) {
      final month = _months[dMonY.group(2)!.toLowerCase()];
      if (month == null) return null;
      var year = dMonY.group(3) != null
          ? int.parse(dMonY.group(3)!)
          : (fallbackYear ?? DateTime.now().year);
      if (year < 100) year += 2000;
      return _validDate(year, month, int.parse(dMonY.group(1)!));
    }

    // Compact SMS format without separators: 26Aug26, 08Jan2027, 26Aug
    final compactDMonY = RegExp(
      r'^(\d{1,2})([A-Za-z]{3,9})(\d{2,4})?$',
    ).firstMatch(s);
    if (compactDMonY != null) {
      final month = _months[compactDMonY.group(2)!.toLowerCase()];
      if (month == null) return null;
      var year = compactDMonY.group(3) != null
          ? int.parse(compactDMonY.group(3)!)
          : (fallbackYear ?? DateTime.now().year);
      if (year < 100) year += 2000;
      return _validDate(year, month, int.parse(compactDMonY.group(1)!));
    }

    // MMM DD YYYY (Amex / international format)
    final monDY = RegExp(
      r'^([A-Za-z]{3,9})[\s-]+(\d{1,2})(?:[\s-]+(\d{2,4}))?$',
    ).firstMatch(s);
    if (monDY != null) {
      final month = _months[monDY.group(1)!.toLowerCase()];
      if (month == null) return null;
      var year = monDY.group(3) != null
          ? int.parse(monDY.group(3)!)
          : (fallbackYear ?? DateTime.now().year);
      if (year < 100) year += 2000;
      return _validDate(year, month, int.parse(monDY.group(2)!));
    }

    return null;
  }

  static DateTime? _validDate(int year, int month, int day) {
    if (year < 2000 || year > 2100 || month < 1 || month > 12) return null;
    final lastDay = DateTime(year, month + 1, 0).day;
    if (day < 1 || day > lastDay) return null;
    return DateTime(year, month, day);
  }

  /// Formats a DateTime as `YYYY-MM`.
  static String billingMonthOf(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}';
  }

  /// Returns a human-readable month label such as `December` from `2026-12`.
  static String monthNameFromBillingMonth(String billingMonth) {
    const names = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final parts = billingMonth.split('-');
    if (parts.length != 2) return billingMonth;
    final month = int.tryParse(parts[1]);
    if (month == null || month < 1 || month > 12) return billingMonth;
    return names[month - 1];
  }

  /// Returns a compact short month label such as `Nov` from `2026-11`.
  static String shortMonthNameFromBillingMonth(String billingMonth) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final parts = billingMonth.split('-');
    if (parts.length != 2) return billingMonth;
    final month = int.tryParse(parts[1]);
    if (month == null || month < 1 || month > 12) return billingMonth;
    return names[month - 1];
  }

  /// Normalizes a merchant name for duplicate comparison.
  static String normalizeMerchant(String merchant) {
    return merchant
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .trim();
  }

  /// Detects issuer name from raw statement text.
  static String? detectBank(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('hdfc bank') || lower.contains('hdfcbank')) {
      return 'HDFC';
    }
    if (lower.contains('axis bank') || lower.contains('axisbank')) {
      return 'Axis';
    }
    if (lower.contains('sbi card') ||
        lower.contains('sbicard') ||
        lower.contains('state bank of india')) {
      return 'SBI';
    }
    if (lower.contains('icici bank') || lower.contains('icicibank')) {
      return 'ICICI';
    }
    if (lower.contains('kotak mahindra') || lower.contains('kotak bank')) {
      return 'Kotak';
    }
    if (lower.contains('idfc first') || lower.contains('idfc bank')) {
      return 'IDFC';
    }
    if (lower.contains('american express') || lower.contains('amex')) {
      return 'Amex';
    }
    if (lower.contains('diners club') || lower.contains('diners black')) {
      return 'HDFC';
    }
    return null;
  }

  // Require actual mask characters. A separator or a four-digit prefix
  // on its own is never evidence of a card number.
  static const _mask =
      r'(?:\d{4}(?:[ \t-]*\d{4})?[ \t-]*)?'
      r'[xX*\u2022]{2,12}(?:[ \t-]+[xX*\u2022]{2,4}){0,2}[ \t-]*';
  static final _maskedTail = RegExp(
    '(?<![a-zA-Z0-9])$_mask' r'(\d{4})(?![a-zA-Z0-9])',
  );
  static final _labelledTail = RegExp(
    r'\b(?:card[ \t]*(?:no\.?|number|ending(?:[ \t]+(?:in|with))?)|ending[ \t]+with)'
    r'[ \t]*[:#-]?[ \t]*' '(?:$_mask)?' r'(\d{4})\b(?![.,]\d|[ \t-]*[xX*\u2022\d])',
    caseSensitive: false,
  );
  static final _nonCardLabel = RegExp(
    r'\b(?:ref(?:erence)?|a/c|acct|account|transaction|utr)'
    r'[ \t]*(?:no\.?|number|code|id)?[ \t]*[:#-]?[ \t]*$',
    caseSensitive: false,
  );

  static String? extractLast4(String text) {
    for (final pattern in [_labelledTail, _maskedTail]) {
      final tails = <String>{};
      for (final match in pattern.allMatches(text)) {
        final prefix = text.substring((match.start - 48).clamp(0, match.start), match.start);
        if (!_nonCardLabel.hasMatch(prefix)) tails.add(match[1]!);
      }
      if (tails.isNotEmpty) return tails.length == 1 ? tails.single : null;
    }
    return null;
  }

  static String? extractLast4FromFileName(String? fileName) =>
      fileName == null ? null : _maskedTail.firstMatch(fileName)?[1];

  /// True when a description represents an active EMI principal installment
  /// (e.g., `P:03`, `MER EMI` without `INT NBR`, or `EMI`).
  static bool isEmiInstallmentMerchant(String merchant) {
    final upper = merchant.toUpperCase();
    // Interest lines are flagged as Fees & Interest instead of principal installments.
    if (upper.contains('INT NBR') ||
        upper.contains('INT:') ||
        upper.contains('EMI INT') ||
        upper.contains('PROCESSING FEE')) {
      return false;
    }
    if (RegExp(r'\bP:\d{2}\b').hasMatch(upper)) return true;
    if (upper.contains('MER EMI')) return true;
    if (RegExp(r'\bEMI\b').hasMatch(upper) &&
        !upper.contains('IGST') &&
        !upper.contains('CGST') &&
        !upper.contains('SGST')) {
      return true;
    }
    return false;
  }

  /// True when a description represents a credit card bill payment received.
  static bool isBillPaymentMerchant(String merchant) {
    final lower = merchant.toLowerCase();
    return lower.contains('bppy pymt') ||
        lower.contains('bppy credit') ||
        lower.contains('bbps') ||
        lower.contains('payment received') ||
        lower.contains('autopay payment');
  }

  /// Checks whether a transaction description strongly represents a card fee
  /// or interest/GST penalty charge.
  static String? matchFeeReason(String merchant) {
    final lower = merchant.toLowerCase();
    final upper = merchant.toUpperCase();

    if (RegExp(r'^GST\b(?:\s*$|\s+ON\b)', caseSensitive: false).hasMatch(merchant)) {
      return 'GST on charges/EMI interest';
    }
    if (upper.contains('FUEL SURCHARGE')) return 'Fuel surcharge';
    if (upper.contains('MER EMI') && upper.contains('INT NBR')) {
      return 'EMI interest charge';
    }
    if (upper.contains('INT NBR:') || upper.contains('EMI INT')) {
      return 'EMI interest charge';
    }
    if (upper.startsWith('IGST-') ||
        upper.startsWith('CGST-') ||
        upper.startsWith('SGST-') ||
        RegExp(r'\b(IGST|CGST|SGST)-').hasMatch(upper)) {
      return 'GST on charges/EMI interest';
    }
    if (lower.contains('late payment') || lower.contains('late fee')) {
      return 'Late payment fee';
    }
    if (lower.contains('overlimit') || lower.contains('over limit')) {
      return 'Overlimit fee';
    }
    if (lower.contains('forex') ||
        lower.contains('currency conversion') ||
        lower.contains('cross currency') ||
        lower.contains('markup fee') ||
        lower.contains('fc markup')) {
      return 'Forex markup charge';
    }
    if (lower.contains('finance charge') ||
        lower.contains('interest charge') ||
        lower.contains('revolving interest')) {
      return 'Finance / interest charge';
    }
    if (RegExp(r'\b(igst|cgst|sgst|gst)\b').hasMatch(lower) &&
        (lower.contains('interest') ||
            lower.contains('finance') ||
            lower.contains('fee') ||
            lower.contains('markup') ||
            lower.contains('emi') ||
            lower.contains('charge') ||
            lower.contains('gst @') ||
            lower.contains('tax on'))) {
      return 'GST on charges/EMI interest';
    }
    if (lower.contains('annual fee') ||
        lower.contains('renewal fee') ||
        lower.contains('joining fee') ||
        lower.contains('membership fee')) {
      return 'Annual / membership fee';
    }
    if (lower.contains('cash advance fee') ||
        lower.contains('cash withdrawal fee')) {
      return 'Cash advance fee';
    }
    if (lower.contains('processing fee') && lower.contains('emi')) {
      return 'EMI processing fee';
    }
    return null;
  }

  static String? inferCategoryOverride(ParsedTransaction tx) {
    if (tx.isFlaggedFee) return StatementCategories.feesInterest;
    return null;
  }
}
