import 'package:intl/intl.dart';

/// Indian Rupee currency formatting helpers.
abstract final class CurrencyFormatter {
  static final NumberFormat _inrWhole = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '\u20B9',
    decimalDigits: 0,
  );

  static final NumberFormat _inrDecimal = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '\u20B9',
    decimalDigits: 2,
  );

  /// Formats an amount as INR 1,24,500 (omitting .00 for clean whole rupees).
  static String formatInr(double amount, {bool forceDecimals = false}) {
    final safe = amount.isNaN || amount.isInfinite ? 0.0 : amount;
    final hasPaise = (safe - safe.truncateToDouble()).abs() >= 0.005;
    if (forceDecimals || hasPaise) {
      return _inrDecimal.format(safe);
    }
    return _inrWhole.format(safe.round());
  }

  /// Plain numeric value suitable for copying into UPI / banking apps.
  static String formatForClipboard(double amount) {
    final safe = (amount.isNaN || amount.isInfinite) ? 0.0 : amount;
    if (safe <= 0) return '0';
    final hasPaise = (safe - safe.truncateToDouble()).abs() >= 0.005;
    return hasPaise ? safe.toStringAsFixed(2) : safe.round().toString();
  }

  /// Compact INR notation for small chips (e.g., INR 1.2L, INR 45K).
  static String formatCompact(double amount) {
    final abs = amount.abs();
    final sign = amount < 0 ? '-' : '';
    if (abs >= 10000000) {
      return '$sign\u20B9${(abs / 10000000).toStringAsFixed(abs >= 100000000 ? 1 : 2)}Cr';
    }
    if (abs >= 100000) {
      return '$sign\u20B9${(abs / 100000).toStringAsFixed(abs >= 1000000 ? 1 : 2)}L';
    }
    if (abs >= 1000) {
      final k = abs / 1000;
      return '$sign\u20B9${k % 1 == 0 ? k.toStringAsFixed(0) : k.toStringAsFixed(1)}K';
    }
    return formatInr(amount);
  }
}
