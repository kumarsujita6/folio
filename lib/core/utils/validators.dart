/// Strict input validators enforcing Folio's "Last 4 Digits Only" guardrail.
abstract final class FolioValidators {
  static final RegExp _fourDigits = RegExp(r'^\d{4}$');

  /// Validates that only the last 4 digits are entered. Rejects empty values,
  /// non-digits, and anything longer than 4 digits (e.g. full card numbers).
  static String? last4(String? value, {String label = 'Last 4 digits'}) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return 'Enter $label';
    if (trimmed.length > 4) {
      return 'Security rule: enter last 4 digits only';
    }
    if (!_fourDigits.hasMatch(trimmed)) {
      return 'Enter exactly 4 numeric digits';
    }
    return null;
  }

  /// Validates day of month (1..31).
  static String? dayOfMonth(String? value, {String label = 'Day'}) {
    final trimmed = (value ?? '').trim();
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 1 || parsed > 31) {
      return '$label must be between 1 and 31';
    }
    return null;
  }

  /// Validates non-negative monetary amounts.
  static String? amount(
    String? value, {
    String label = 'Amount',
    bool allowZero = true,
  }) {
    final cleaned = (value ?? '')
        .replaceAll(',', '')
        .replaceAll('\u20B9', '')
        .trim();
    if (cleaned.isEmpty) {
      return allowZero ? null : 'Enter $label';
    }
    if (!RegExp(r'^(?:\d+|\d*\.\d{1,2})$').hasMatch(cleaned)) {
      return 'Use up to two decimal places';
    }
    final parsed = double.tryParse(cleaned);
    if (parsed == null || parsed.isNaN || parsed.isInfinite) {
      return 'Enter a valid $label';
    }
    if (allowZero ? parsed < 0 : parsed <= 0) {
      return allowZero
          ? '$label cannot be negative'
          : '$label must be greater than 0';
    }
    return null;
  }

  /// Parses sanitized currency string safely to double.
  static double parseAmount(String? value) {
    final cleaned = (value ?? '')
        .replaceAll(',', '')
        .replaceAll('\u20B9', '')
        .trim();
    if (cleaned.isEmpty) return 0.0;
    return double.tryParse(cleaned) ?? 0.0;
  }

  /// Validates required text field.
  static String? requiredText(String? value, {String label = 'Value'}) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return 'Enter $label';
    return null;
  }

  /// Validates integer EMI count (> 0).
  static String? positiveInt(String? value, {String label = 'Value'}) {
    final parsed = int.tryParse((value ?? '').trim());
    if (parsed == null || parsed <= 0) {
      return '$label must be at least 1';
    }
    return null;
  }

  /// Validates backup encryption passphrase.
  static String? passphrase(String? value) {
    final v = value ?? '';
    if (v.length < 6) {
      return 'Use at least 6 characters for strong encryption';
    }
    return null;
  }
}
