/// Supported card networks in canonical display order.
enum CardNetwork {
  visa('Visa'),
  mastercard('Mastercard'),
  rupay('RuPay'),
  dinersClub('Diners Club'),
  amex('Amex'),
  other('Other');

  const CardNetwork(this.displayName);

  final String displayName;

  /// Normalizes stored or parsed aliases (including legacy `diners` / `diners_club`).
  static CardNetwork parse(String? raw) {
    final norm = (raw ?? '').trim().toLowerCase().replaceAll(RegExp(r'[\s_-]+'), '');
    return switch (norm) {
      'visa' => CardNetwork.visa,
      'mastercard' || 'mc' || 'master' => CardNetwork.mastercard,
      'rupay' => CardNetwork.rupay,
      'diners' || 'dinersclub' || 'dinersclubinternational' => CardNetwork.dinersClub,
      'amex' || 'americanexpress' => CardNetwork.amex,
      _ => CardNetwork.other,
    };
  }

  static String normalizeLabel(String? raw) => parse(raw).displayName;
}

/// Ordered display list for dropdowns and chip selectors.
const List<String> kCardNetworks = [
  'Visa',
  'Mastercard',
  'RuPay',
  'Diners Club',
  'Amex',
  'Other',
];
