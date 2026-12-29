import 'pdf_text_normalizer.dart';
import 'statement_models.dart';
import 'statement_text_utils.dart';

/// Parses line-item transactions from extracted Indian credit card statement
/// text (`date`, `merchant`, `amount`, `isCredit`, `rawLine`).
///
/// When `Domestic Transactions` / `International Transactions` section markers
/// exist, extraction is scoped strictly to those blocks and stops before ads,
/// offers, rewards, and footer sections.
abstract final class StatementTransactionExtractor {
  static final RegExp _sectionStart = RegExp(
    r'^\s*(?:domestic|international)\s+transactions?\b',
    caseSensitive: false,
  );
  static final RegExp _sectionStop = RegExp(
    r'^\s*(?:page\s+\d+\s+of\s+\d+|offers\s+on\s+your\s+card|rewards\s+program|important\s+information|terms\s*(?:&|and)\s*conditions|how\s+to\s+pay|payment\s+summary)\b',
    caseSensitive: false,
  );

  // Supports:
  // - `19/11/2026 | 00:00  IGST-VPS... (Ref# ...)  \u20B9 91.26 l`
  // - `02/12/2026 | 07:39  BPPY PYMT ...  + \u20B9 5,117.00 l`
  // - `01/12/2026  SWIGGY BANGALORE  645.00`
  // - `09 Dec 2026  AMAZON REFUND  1,200.00 CR`
  // - `07/12/2026  CASHBACK CREDIT  -250.00`
  static final RegExp _lineStartDate = RegExp(
    r'^\s*(\d{1,2}[-/.]\d{1,2}[-/.]\d{2,4}|\d{1,2}[\s-]+[A-Za-z]{3,9}(?:[\s-]+\d{2,4})?|[A-Za-z]{3,9}\s+\d{1,2}(?:,?\s+\d{2,4})?)(?:\s*\|\s*\d{2}:\d{2}(?::\d{2})?|\s+\d{2}:\d{2}(?::\d{2})?)?\s+(.+?)\s+(\+\s*)?(?:\u20B9|INR|Rs\.?)?\s*(-?[0-9][0-9,]*\.\d{2})(?:\s+(CR|Cr|cr|DR|Dr|dr))?(?:\s+[l\u2022\u25CFo])?\s*$',
  );

  // Fallback for whole-rupee statements with explicit currency prefix.
  static final RegExp _lineWholeAmount = RegExp(
    r'^\s*(\d{1,2}[-/.]\d{1,2}[-/.]\d{2,4}|\d{1,2}[\s-]+[A-Za-z]{3,9}[\s-]+\d{2,4})(?:\s*\|\s*\d{2}:\d{2}(?::\d{2})?|\s+\d{2}:\d{2}(?::\d{2})?)?\s+(.+?)\s+(\+\s*)?(?:\u20B9|INR|Rs\.?)\s*([0-9][0-9,]+)(?:\s+(CR|Cr|cr|DR|Dr|dr))?(?:\s+[l\u2022\u25CFo])?\s*$',
  );

  static final List<RegExp> _skipPatterns = [
    RegExp(
      r'\b(?:opening|closing|previous)\s+(?:balance|statement\s+dues?)\b',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(?:total\s+(?:amount\s+)?due|minimum\s+(?:amount\s+)?due)\b',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(?:statement\s+date|payment\s+due\s+date|credit\s+limit|available\s+(?:credit|cash)?\s*limit)\b',
      caseSensitive: false,
    ),
    RegExp(r'\breward\s+points?\b', caseSensitive: false),
    RegExp(r'\bckyc\s*id\b', caseSensitive: false),
    RegExp(
      r'\bdate\s*&\s*time\b.*\btransaction\s+description\b',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(?:instant\s+cashback|smartbuy|get\s+up\s+to|offers?\s+on\s+your\s+card)\b',
      caseSensitive: false,
    ),
    RegExp(r'^\s*page\s+\d+', caseSensitive: false),
  ];

  static List<ParsedTransaction> extract(String text, {int? fallbackYear}) {
    final normalized = PdfTextNormalizer.normalize(text);
    final rawLines = normalized.split('\n');
    final scopedLines = _scopeTransactionLines(rawLines);
    final results = <ParsedTransaction>[];

    for (final rawLine in scopedLines) {
      final line = rawLine.trim();
      if (line.length < 10) continue;
      if (_shouldSkip(line)) continue;

      final match =
          _lineStartDate.firstMatch(line) ?? _lineWholeAmount.firstMatch(line);
      if (match == null) continue;

      final date = StatementTextUtils.parseDate(
        match.group(1),
        fallbackYear: fallbackYear,
      );
      if (date == null) continue;

      final rawMerchant = match.group(2)?.trim() ?? '';
      // Never treat a foreign quote alone as an INR posting.
      if (RegExp(
        r'(?:\b(?:USD|EUR|GBP|JPY|AED|SGD|AUD|CAD|CHF|CNY|HKD)|[$\u20AC\u00A3])\s*$',
        caseSensitive: false,
      ).hasMatch(rawMerchant)) {
        continue;
      }
      final merchant = _cleanMerchant(rawMerchant);
      if (merchant.length < 2 || !RegExp(r'[A-Za-z]').hasMatch(merchant)) {
        continue;
      }

      final leadingPlus = (match.group(3) ?? '').trim();
      final rawAmount = match.group(4) ?? '';
      final parsedAmount = StatementTextUtils.parseAmount(rawAmount);
      if (parsedAmount == null || parsedAmount <= 0) continue;

      final suffix = (match.group(5) ?? '').toUpperCase();
      final merchantLower = merchant.toLowerCase();
      final isCredit =
          leadingPlus.startsWith('+') ||
          suffix == 'CR' ||
          rawAmount.startsWith('-') ||
          StatementTextUtils.isBillPaymentMerchant(merchant) ||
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
          isEmiInstallment:
              !isCredit &&
              StatementTextUtils.isEmiInstallmentMerchant(merchant),
        ),
      );
    }

    return results;
  }

  /// If the statement contains `Domestic Transactions` or
  /// `International Transactions` headings, keep only lines inside those
  /// sections and stop at footer/offer markers. Otherwise return all lines so
  /// simpler bank templates continue to parse cleanly.
  static List<String> _scopeTransactionLines(List<String> lines) {
    final hasAnySectionHeader = lines.any((l) => _sectionStart.hasMatch(l));
    if (!hasAnySectionHeader) return lines;

    final scoped = <String>[];
    var inside = false;
    for (final line in lines) {
      if (_sectionStart.hasMatch(line)) {
        inside = true;
        continue;
      }
      if (inside && _sectionStop.hasMatch(line)) {
        inside = false;
        continue;
      }
      if (inside) {
        scoped.add(line);
      }
    }
    return scoped;
  }

  static bool _shouldSkip(String line) {
    for (final pattern in _skipPatterns) {
      if (pattern.hasMatch(line)) return true;
    }
    return false;
  }

  static String _cleanMerchant(String input) {
    var s = input
        .replaceAll(r'\(', '(')
        .replaceAll(r'\)', ')')
        .replaceAll(
          RegExp(
            r'\s{2,}(?:Ref#?|Txn|Serial)?\s*\d{6,}\s*$',
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(RegExp(r'\s{2,}\+?\d{1,5}\s*$'), '')
        .replaceAll(RegExp(r'\s+(?:INR|Rs\.?)\s*$', caseSensitive: false), '')
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .trim();

    if (s.length > 180) {
      s = s.substring(0, 180).trim();
    }
    return s;
  }
}
