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

  /// Extracts a plausible masked last-4 card suffix from statement headers.
  /// Supports `00001111XXXX9999`, `4375 XXXX XXXX 4682`, `**** 8823`, and `XX5510`.
  static String? extractLast4(String text) {
    final patterns = <RegExp>[
      RegExp(
        r'Credit\s+Card\s+No\.?\s*(?:[:\-]\s*)?[0-9Xx*\u2022 ]*?(\d{4})\b',
        caseSensitive: false,
      ),
      RegExp(
        r'card\s*(?:no\.?|number|ending(?:\s+in)?)[^\n]{0,20}?[xX*\u2022]{2,12}[\s-]?(\d{4})\b',
        caseSensitive: false,
      ),
      RegExp(
        r'\b(?:\d{4}[\s-]?){0,2}[xX*\u2022]{4,12}[\s-]?(\d{4})\b',
      ),
      RegExp(
        r'\b[xX*\u2022]{2,6}[\s-]?(\d{4})\b',
      ),
    ];
    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        return match.group(1);
      }
    }
    return null;
  }

  /// Extracts masked last-4 digits from a statement PDF filename such as
  /// `4111XXXXXXXX1234_000000_Retail_NORM.pdf` -> `1234`.
  static String? extractLast4FromFileName(String? fileName) {
    if (fileName == null || fileName.trim().isEmpty) return null;
    final match = RegExp(
      r'(?:\d{4}[xX*\u2022_-]{4,12}|[xX*\u2022]{4,12})(\d{4})(?=[_\s.\-]|$)',
    ).firstMatch(fileName);
    return match?.group(1);
  }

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
