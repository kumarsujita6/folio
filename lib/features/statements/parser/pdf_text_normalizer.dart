/// Normalizes extracted Indian credit card PDF text before header and
/// transaction regex matching.
///
/// Key fix for modern HDFC (and similar Indian issuer) statements:
/// Embedded legacy Rupee fonts decode the Rupee symbol as `C`, `c`, or `` ` ``
/// right before currency amounts (e.g., `C5,117.00`, `C 91.26`, `+ C 5,117.00`,
/// `C89,000`). Strict non-alphanumeric lookbehind ensures codes like
/// `HDFC1234.00` or `REF100.00` are never mutated.
abstract final class PdfTextNormalizer {
  // Matches standalone C / c / backtick immediately preceding a currency number:
  // - Formatted with commas: e.g., `C5,117.00`, `C89,000`, `C 1,24,500`
  // - Decimal amount: e.g., `C 91.26`, `C0.00`
  static final RegExp _legacyRupeeGlyph = RegExp(
    r'(?<![A-Za-z0-9])[Cc`](?=\s*(?:\d{1,3}(?:,\d{2,3})+(?:\.\d{1,2})?|\d+(?:\.\d{2}))\b)',
  );

  static final RegExp _rsVariant = RegExp(
    r'(?<![A-Za-z0-9])(?:Rs\.?|INR)(?=\s*[\d+-])',
    caseSensitive: false,
  );

  static final RegExp _pipeSpaces = RegExp(r'\s*\|\s*');
  static final RegExp _plusCurrencySpacing = RegExp(r'\+\s*\u20B9\s*');

  static String normalize(String input) {
    var s = input
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll('\u00A0', ' ')
        .replaceAll('\u202F', ' ')
        .replaceAll('\u200B', '')
        .replaceAll('\uFFFD', ' ');

    // Normalize `C` / `c` / `` ` `` rupee glyph safely without touching alphanumeric IDs.
    s = s.replaceAll(_legacyRupeeGlyph, '\u20B9');

    // Normalize `Rs.` / `INR` variants to `\u20B9`.
    s = s.replaceAll(_rsVariant, '\u20B9');

    // Normalize pipe spacing in timestamps like `19/11/2026| 00:00` -> `19/11/2026 | 00:00`.
    s = s.replaceAllMapped(_pipeSpaces, (m) => ' | ');

    // Preserve explicit leading credit marker `+ \u20B9 `.
    s = s.replaceAll(_plusCurrencySpacing, '+ \u20B9 ');

    // Collapse excessive horizontal whitespace line-by-line while keeping column alignment readable.
    final lines = s.split('\n').map((line) {
      return line.replaceAll(RegExp(r'[ \t]{2,}'), '  ').trimRight();
    });

    return lines.join('\n');
  }
}
