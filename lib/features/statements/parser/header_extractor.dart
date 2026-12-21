import 'pdf_text_normalizer.dart';
import 'statement_models.dart';
import 'statement_text_utils.dart';

/// Resilient regex-based header extractor tailored for Indian credit card
/// statements (modern & legacy HDFC, Axis, SBI, ICICI, Kotak, IDFC, Amex).
///
/// Explicitly ignores Past Dues aging strip rows (`OVER LIMIT`, `1 MONTH`,
/// `2 MONTHS`, `3 MONTHS+`, `CURRENT DUES`, `MINIMUM DUES`) when resolving
/// `totalDue` and `minDue`.
abstract final class StatementHeaderExtractor {
  static const String _dateGroup =
      r'(\d{4}[-/]\d{1,2}[-/]\d{1,2}|\d{1,2}[-/.]\d{1,2}[-/.]\d{2,4}|\d{1,2}[\s-]+[A-Za-z]{3,9},?[\s-]+\d{2,4}|[A-Za-z]{3,9}\s+\d{1,2},?\s+\d{2,4})';
  static const String _amtGroup =
      r'(?:\u20B9|INR|Rs\.?)?[ \t]*([0-9][0-9,]*(?:\.\d{1,2})?)';

  static final RegExp _pastDuesLine = RegExp(
    r'\b(?:OVER\s*LIMIT|1\s*MONTH|2\s*MONTHS?|3\s*MONTHS?\+?|CURRENT\s+DUES|MINIMUM\s+DUES)\b',
    caseSensitive: false,
  );

  static ParsedStatementHeader extract(String text) {
    final normalized = PdfTextNormalizer.normalize(text);
    final bank = StatementTextUtils.detectBank(normalized);
    final last4 = StatementTextUtils.extractLast4(normalized);

    // Filter out Past Dues aging strip lines for main due amount lookups.
    final filteredForDues = normalized
        .split('\n')
        .where((line) => !_pastDuesLine.hasMatch(line))
        .join('\n');

    final statementDate = _findDate(
      normalized,
      [
        RegExp(
          r'statement\s*(?:generation\s*)?date[^\n\dA-Za-z]{0,16}' + _dateGroup,
          caseSensitive: false,
        ),
        RegExp(
          r'bill\s*date[^\n\dA-Za-z]{0,16}' + _dateGroup,
          caseSensitive: false,
        ),
        RegExp(
          r'closing\s*date[^\n\dA-Za-z]{0,16}' + _dateGroup,
          caseSensitive: false,
        ),
      ],
    );

    final periodMatch = RegExp(
      r'(?:billing|statement)\s*period[^\n\dA-Za-z]{0,16}' +
          _dateGroup +
          r'[ \t]*(?:-|to)[ \t]*' +
          _dateGroup,
      caseSensitive: false,
    ).firstMatch(normalized);
    final periodStart = periodMatch != null
        ? StatementTextUtils.parseDate(periodMatch.group(1))
        : null;
    final periodEnd = periodMatch != null
        ? StatementTextUtils.parseDate(periodMatch.group(2))
        : null;

    final dueDate = _findDate(
      normalized,
      [
        RegExp(
          r'payment\s*due\s*date[^\n\dA-Za-z]{0,16}' + _dateGroup,
          caseSensitive: false,
        ),
        RegExp(
          r'due\s*date[^\n\dA-Za-z]{0,16}' + _dateGroup,
          caseSensitive: false,
        ),
        RegExp(
          r'pay\s*by[^\n\dA-Za-z]{0,16}' + _dateGroup,
          caseSensitive: false,
        ),
      ],
    );

    // Inline lookups first, explicitly ignoring Past Dues aging strip lines.
    final totalDue = _findAmount(
      filteredForDues,
      [
        RegExp(
          r'total[ \t]+amount[ \t]+due[ \t]*[:=-]?[ \t]*' + _amtGroup,
          caseSensitive: false,
        ),
        RegExp(
          r'total[ \t]+payment[ \t]+due[ \t]*[:=-]?[ \t]*' + _amtGroup,
          caseSensitive: false,
        ),
        RegExp(
          r'total[ \t]+dues?[ \t]*[:=-]?[ \t]*' + _amtGroup,
          caseSensitive: false,
        ),
        RegExp(
          r'closing[ \t]+balance[ \t]*[:=-]?[ \t]*' + _amtGroup,
          caseSensitive: false,
        ),
        RegExp(
          r'new[ \t]+balance[ \t]*[:=-]?[ \t]*' + _amtGroup,
          caseSensitive: false,
        ),
      ],
    );

    final minDue = _findAmount(
      filteredForDues,
      [
        RegExp(
          r'minimum[ \t]+amount[ \t]+due[ \t]*[:=-]?[ \t]*' + _amtGroup,
          caseSensitive: false,
        ),
        RegExp(
          r'minimum[ \t]+due\b[ \t]*[:=-]?[ \t]*' + _amtGroup,
          caseSensitive: false,
        ),
        RegExp(
          r'min\.?[ \t]*(?:amt\.?|amount)?[ \t]*due[ \t]*[:=-]?[ \t]*' +
              _amtGroup,
          caseSensitive: false,
        ),
        RegExp(
          r'minimum[ \t]+payment[ \t]+due[ \t]*[:=-]?[ \t]*' + _amtGroup,
          caseSensitive: false,
        ),
      ],
    );

    final creditLimit = _findAmount(
      normalized,
      [
        RegExp(
          r'total[ \t]+credit[ \t]+limit(?:[ \t]*\([^)]*\))?[ \t]*[:=-]?[ \t]*' +
              _amtGroup,
          caseSensitive: false,
        ),
        RegExp(
          r'credit[ \t]+limit(?:[ \t]*\([^)]*\))?[ \t]*[:=-]?[ \t]*' +
              _amtGroup,
          caseSensitive: false,
        ),
      ],
    );

    final availableCreditLimit = _findAmount(
      normalized,
      [
        RegExp(
          r'available[ \t]+credit[ \t]+limit[ \t]*[:=-]?[ \t]*' + _amtGroup,
          caseSensitive: false,
        ),
      ],
    );

    final availableCashLimit = _findAmount(
      normalized,
      [
        RegExp(
          r'available[ \t]+cash[ \t]+limit[ \t]*[:=-]?[ \t]*' + _amtGroup,
          caseSensitive: false,
        ),
      ],
    );

    final previousDues = _findAmount(
      normalized,
      [
        RegExp(
          r'previous[ \t]+(?:statement[ \t]+)?dues?[ \t]*[:=-]?[ \t]*' +
              _amtGroup,
          caseSensitive: false,
        ),
        RegExp(
          r'opening[ \t]+balance[ \t]*[:=-]?[ \t]*' + _amtGroup,
          caseSensitive: false,
        ),
      ],
    );

    final paymentsCredits = _findAmount(
      normalized,
      [
        RegExp(
          r'payments?\s*/\s*credits?[ \t]+received[ \t]*[:=-]?[ \t]*' +
              _amtGroup,
          caseSensitive: false,
        ),
      ],
    );

    final purchasesDebit = _findAmount(
      normalized,
      [
        RegExp(
          r'purchases?\s*/\s*debits?(?:[ \t]*\([^)]*\))?[ \t]*[:=-]?[ \t]*' +
              _amtGroup,
          caseSensitive: false,
        ),
      ],
    );

    final financeCharges = _findAmount(
      normalized,
      [
        RegExp(
          r'finance[ \t]+charges?[ \t]*[:=-]?[ \t]*' + _amtGroup,
          caseSensitive: false,
        ),
      ],
    );

    final rewardMatch = RegExp(
      r'reward[ \t]+points?(?:[ \t]+balance)?[ \t]*[:=-]?[ \t]*([0-9][0-9,]*)',
      caseSensitive: false,
    ).firstMatch(normalized);
    final rewardPoints = rewardMatch != null
        ? int.tryParse(rewardMatch.group(1)!.replaceAll(',', ''))
        : null;

    // Tabular header fallbacks (stacked label row directly above value row).
    final tableFallback = _extractFromTabularHeader(filteredForDues);
    final summaryBoxFallback = _extractHdfcSummaryColumns(normalized);

    final resolvedStmtDate =
        statementDate ?? periodEnd ?? tableFallback.statementDate;
    final resolvedDueDate = dueDate ?? tableFallback.dueDate;
    final resolvedTotalDue =
        totalDue ?? tableFallback.totalDue ?? summaryBoxFallback.totalDue;
    final resolvedMinDue = minDue ?? tableFallback.minDue;
    final resolvedPrev = previousDues ?? summaryBoxFallback.previousDues;
    final resolvedPayments =
        paymentsCredits ?? summaryBoxFallback.paymentsCredits;
    final resolvedPurchases =
        purchasesDebit ?? summaryBoxFallback.purchasesDebit;
    final resolvedFinance =
        financeCharges ?? summaryBoxFallback.financeCharges;

    final billingMonth = resolvedStmtDate != null
        ? StatementTextUtils.billingMonthOf(resolvedStmtDate)
        : (resolvedDueDate != null
            ? StatementTextUtils.billingMonthOf(
                DateTime(resolvedDueDate.year, resolvedDueDate.month - 1, 1),
              )
            : null);

    return ParsedStatementHeader(
      detectedBank: bank,
      last4: last4,
      statementDate: resolvedStmtDate,
      dueDate: resolvedDueDate,
      billingPeriodStart: periodStart,
      billingPeriodEnd: periodEnd,
      totalDue: resolvedTotalDue,
      minDue: resolvedMinDue,
      creditLimit: creditLimit,
      previousDues: resolvedPrev,
      paymentsCredits: resolvedPayments,
      purchasesDebit: resolvedPurchases,
      financeCharges: resolvedFinance,
      availableCreditLimit: availableCreditLimit,
      availableCashLimit: availableCashLimit,
      rewardPoints: rewardPoints,
      billingMonth: billingMonth,
    );
  }

  static DateTime? _findDate(String text, List<RegExp> patterns) {
    for (final p in patterns) {
      final m = p.firstMatch(text);
      if (m != null) {
        final parsed = StatementTextUtils.parseDate(m.group(1));
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  static double? _findAmount(String text, List<RegExp> patterns) {
    for (final p in patterns) {
      final m = p.firstMatch(text);
      if (m != null) {
        final parsed = StatementTextUtils.parseAmount(m.group(1));
        if (parsed != null && parsed >= 0) return parsed;
      }
    }
    return null;
  }

  /// Extracts values from the line directly beneath a tabular header line
  /// such as `Payment Due Date   Total Amount Due   Minimum Amount Due`.
  static ({
    DateTime? statementDate,
    DateTime? dueDate,
    double? totalDue,
    double? minDue,
  }) _extractFromTabularHeader(String text) {
    final lines = text.split('\n');
    for (var i = 0; i < lines.length - 1; i++) {
      final headerLine = lines[i].toLowerCase();
      final hasDueHeader = headerLine.contains('payment due date') ||
          headerLine.contains('due date');
      final hasTotalHeader = headerLine.contains('total due') ||
          headerLine.contains('total amount due') ||
          headerLine.contains('total dues');
      if (!hasDueHeader || !hasTotalHeader) continue;

      final valueLine = lines[i + 1].trim();
      final dateMatch = RegExp(_dateGroup).firstMatch(valueLine);
      final dueDate = dateMatch != null
          ? StatementTextUtils.parseDate(dateMatch.group(1))
          : null;

      final remainder =
          dateMatch != null ? valueLine.substring(dateMatch.end) : valueLine;
      final amounts = RegExp(r'[0-9][0-9,]*(?:\.\d{1,2})?')
          .allMatches(remainder)
          .map((m) => StatementTextUtils.parseAmount(m.group(0)))
          .whereType<double>()
          .toList();

      return (
        statementDate: null,
        dueDate: dueDate,
        totalDue: amounts.isNotEmpty ? amounts.first : null,
        minDue: amounts.length >= 2 ? amounts[1] : null,
      );
    }
    return (statementDate: null, dueDate: null, totalDue: null, minDue: null);
  }

  /// Handles columnar HDFC summary boxes where labels sit on one line and
  /// currency values sit 1-2 lines underneath (e.g., Previous, Payments,
  /// Purchases/Debit, Finance Charges, Total Amount Due).
  static ({
    double? previousDues,
    double? paymentsCredits,
    double? purchasesDebit,
    double? financeCharges,
    double? totalDue,
  }) _extractHdfcSummaryColumns(String text) {
    final lines = text.split('\n');
    for (var i = 0; i < lines.length - 1; i++) {
      final upper = lines[i].toUpperCase();
      if (!(upper.contains('PREVIOUS') &&
          upper.contains('PAYMENTS') &&
          upper.contains('PURCHASES'))) {
        continue;
      }
      // Look up to 2 lines below for the numeric row (skip optional "(Current Billing Cycle)").
      for (var j = i + 1; j <= i + 2 && j < lines.length; j++) {
        final amounts = RegExp(r'\u20B9?\s*([0-9][0-9,]*\.\d{2})')
            .allMatches(lines[j])
            .map((m) => StatementTextUtils.parseAmount(m.group(1)))
            .whereType<double>()
            .toList();
        if (amounts.length >= 4) {
          return (
            previousDues: amounts[0],
            paymentsCredits: amounts[1],
            purchasesDebit: amounts[2],
            financeCharges: amounts[3],
            totalDue: amounts.length >= 5 ? amounts[4] : null,
          );
        }
      }
    }
    return (
      previousDues: null,
      paymentsCredits: null,
      purchasesDebit: null,
      financeCharges: null,
      totalDue: null,
    );
  }
}
