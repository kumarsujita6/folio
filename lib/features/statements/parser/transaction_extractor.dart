import 'statement_models.dart';
import 'statement_text_utils.dart';

/// Parses line-item transactions from extracted Indian credit card statement
/// text (`date`, `merchant`, `amount`, `isCredit`, `rawLine`).
abstract final class StatementTransactionExtractor {
  static final RegExp _lineStartDate = RegExp(
    r'^\s*(\d{1,2}[-/.]\d{1,2}[-/.]\d{2,4}|\d{1,2}[\s-]+[A-Za-z]{3,9}(?:[\s-]+\d{2,4})?|[A-Za-z]{3,9}\s+\d{1,2}(?:,?\s+\d{2,4})?)(?:\s+\d{2}:\d{2}(?::\d{2})?)?\s+(.+?)\s+(?:(?:' '\u20B9' r'|INR|Rs\.?)\s*)?(-?[0-9][0-9,]*\.\d{2})\s*(CR|Cr|cr|DR|Dr|dr)?\s*$',
  );

  // Fallback for whole-rupee statements without decimals (rare but possible).
  static final RegExp _lineWholeAmount = RegExp(
    r'^\s*(\d{1,2}[-/.]\d{1,2}[-/.]\d{2,4}|\d{1,2}[\s-]+[A-Za-z]{3,9}[\s-]+\d{2,4})\s+(.+?)\s+(?:' '\u20B9' r'|INR|Rs\.?)\s*([0-9][0-9,]+)\s*(CR|Cr|cr|DR|Dr|dr)?\s*$',
  );

  static final List<RegExp> _skipPatterns = [
    RegExp(r'\b(?:opening|closing|previous)\s+balance\b', caseSensitive: false),
    RegExp(r'\b(?:total\s+(?:amount\s+)?due|minimum\s+(?:amount\s+)?due)\b',
        caseSensitive: false),
    RegExp(r'\b(?:statement\s+date|payment\s+due\s+date|credit\s+limit|available\s+limit)\b',
        caseSensitive: false),
    RegExp(r'\breward\s+points?\b', caseSensitive: false),
    RegExp(r'^\s*page\s+\d+', caseSensitive: false),
  ];

  static List<ParsedTransaction> extract(
    String text, {
    int? fallbackYear,
  }) {
    final lines = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n').split('\n');
    final results = <ParsedTransaction>[];

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.length < 10) continue;
      if (_shouldSkip(line)) continue;

      final match = _lineStartDate.firstMatch(line) ?? _lineWholeAmount.firstMatch(line);
      if (match == null) continue;

      final date = StatementTextUtils.parseDate(
        match.group(1),
        fallbackYear: fallbackYear,
      );
      if (date == null) continue;

      final rawMerchant = match.group(2)?.trim() ?? '';
      final merchant = _cleanMerchant(rawMerchant);
      // Skip numeric-only rows such as tabular summary rows ("02 Jan 2027  26,800.50  1,340.00").
      if (merchant.length < 2 || !RegExp(r'[A-Za-z]').hasMatch(merchant)) {
        continue;
      }

      final rawAmount = match.group(3) ?? '';
      final parsedAmount = StatementTextUtils.parseAmount(rawAmount);
      if (parsedAmount == null || parsedAmount <= 0) continue;

      final suffix = (match.group(4) ?? '').toUpperCase();
      final merchantLower = merchant.toLowerCase();
      final isCredit = suffix == 'CR' ||
          rawAmount.startsWith('-') ||
          merchantLower.contains('payment received') ||
          merchantLower.contains('autopay payment') ||
          merchantLower.contains('bppy credit') ||
          merchantLower.contains('cred club') && suffix == 'CR' ||
          merchantLower.contains('refund') ||
          merchantLower.contains('cashback credit') ||
          merchantLower.contains('reversal');

      results.add(
        ParsedTransaction(
          date: date,
          merchant: merchant,
          amount: parsedAmount,
          isCredit: isCredit,
          rawLine: line,
        ),
      );
    }

    return results;
  }

  static bool _shouldSkip(String line) {
    for (final pattern in _skipPatterns) {
      if (pattern.hasMatch(line)) return true;
    }
    return false;
  }

  static String _cleanMerchant(String input) {
    var s = input
        // Remove trailing reference codes (e.g., HDFC/ICICI numeric ref columns)
        .replaceAll(RegExp(r'\s{2,}(?:Ref#?|Txn|Serial)?\s*\d{6,}\s*$', caseSensitive: false), '')
        // Remove trailing standalone reward points column (e.g., "  +120" or "  45")
        .replaceAll(RegExp(r'\s{2,}\+?\d{1,5}\s*$'), '')
        // Remove standalone trailing "INR" or currency noise
        .replaceAll(RegExp(r'\s+(?:INR|Rs\.?)\s*$', caseSensitive: false), '')
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .trim();

    if (s.length > 180) {
      s = s.substring(0, 180).trim();
    }
    return s;
  }
}
