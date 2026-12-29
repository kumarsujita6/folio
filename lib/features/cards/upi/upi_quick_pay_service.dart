import '../../../core/services/platform_channel_service.dart';

/// Offline UPI Quick-Pay helper & strict last-4-only issuer VPA template builder.
/// Never asks for or stores full 16-digit card numbers.
class UpiQuickPayService {
  UpiQuickPayService({required this._platform});

  final PlatformChannelService _platform;

  static final RegExp _vpaRegex = RegExp(r'^[a-zA-Z0-9._-]+@[a-zA-Z0-9.-]+$');
  static final RegExp _tenDigits = RegExp(r'^\d{10}$');

  /// Validates a UPI Virtual Payment Address (`name@bank`).
  static String? validateVpa(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return null; // Optional field
    if (!_vpaRegex.hasMatch(trimmed)) {
      return 'Enter a valid UPI ID (e.g. bank@handle)';
    }
    return null;
  }

  /// Returns an optional editable VPA template ONLY for Indian issuers whose
  /// published bill-pay formats use last-4 digits + registered mobile number.
  /// Returns `null` for issuers requiring full PAN (SBI, IDFC, Amex) or without
  /// a published VPA format (HDFC).
  static String? suggestLast4Template({
    required String bankName,
    required String last4,
    required String mobile10Digits,
  }) {
    final mobile = mobile10Digits.trim();
    if (!_tenDigits.hasMatch(mobile) || last4.length != 4) return null;
    final b = bankName.toLowerCase();
    if (b.contains('axis')) {
      return 'CC.91$mobile$last4@axisbank';
    }
    if (b.contains('icici')) {
      return 'ccpay.$last4$mobile@icici';
    }
    return null;
  }

  /// Returns a helpful advisory note explaining whether auto-template exists.
  static String issuerTemplateNote(String bankName) {
    final b = bankName.toLowerCase();
    if (b.contains('axis')) {
      return 'Axis supports last-4 bill-pay VPA (verify recipient shows Axis Bank inside your UPI app before entering PIN).';
    }
    if (b.contains('icici')) {
      return 'ICICI supports last-4 bill-pay VPA (verify recipient shows ICICI Bank inside your UPI app before entering PIN).';
    }
    if (b.contains('hdfc')) {
      return 'HDFC has no universal last-4 VPA template. Leave blank to use Copy \u20B9 + BBPS, or paste a verified VPA.';
    }
    if (b.contains('sbi') || b.contains('idfc') || b.contains('amex')) {
      return 'This issuer typically requires full card details on VPA formats, so Folio never builds one automatically. Use Copy \u20B9 + BBPS, or paste a verified VPA.';
    }
    return 'Paste a verified bill-pay VPA for your card issuer, or leave blank to use Copy \u20B9 & open your UPI app.';
  }

  /// Builds a standards-compliant `upi://pay` URI with exact remaining INR due.
  static Uri buildUpiUri({
    required String vpa,
    required String payeeName,
    required double amount,
    required String last4,
  }) {
    if(vpa.trim().isEmpty || validateVpa(vpa)!=null || !RegExp(r'^\d{4}$').hasMatch(last4) ||
      !amount.isFinite || amount<0.01 || ((amount*100).round()-amount*100).abs()>0.00001){
      throw ArgumentError('Invalid payment details');
    }
    final formattedAm=amount.toStringAsFixed(2);
    final safePayee = payeeName.trim().isEmpty ? 'Card Bill' : payeeName.trim();
    final uri=Uri(
      scheme: 'upi',
      host: 'pay',
      queryParameters: {
        'pa': vpa.trim(),
        'pn': safePayee,
        'am': formattedAm,
        'cu': 'INR',
        'tn': 'Card Bill $last4',
      },
    );
    return Uri.parse(uri.toString().replaceAll('+','%20'));
  }

  Future<List<UpiAppInfo>> getInstalledApps() => _platform.getInstalledUpiApps();

  Future<bool> launchPay({
    required String vpa,
    required String bankName,
    required double amount,
    required String last4,
    String? packageName,
  }) {
    final uri = buildUpiUri(
      vpa: vpa,
      payeeName: bankName,
      amount: amount,
      last4: last4,
    );
    return _platform.launchUpiIntent(
      uri: uri.toString(),
      packageName: packageName,
    );
  }

  Future<bool> launchAppOnly({String? packageName}) {
    return _platform.launchUpiAppOnly(packageName: packageName);
  }
}
