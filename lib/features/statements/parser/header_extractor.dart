import 'pdf_text_normalizer.dart';
import 'statement_models.dart';
import 'statement_text_utils.dart';

/// Resilient regex-based header extractor tailored for Indian credit card
/// statements (modern multi-line HDFC Millennia/Regalia/Infinia, legacy HDFC,
/// Axis, SBI, ICICI, Kotak, IDFC, Amex).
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
    r'\b(?:OVER\s*LIMIT|1\s*MONTH|2\s*MONTHS?|3\s*MONTHS?\+?|CURRENT\s+DUES|MINIMUM\s+DUES|PAST\s+DUES)\b',
    caseSensitive: false,
  );

  static ParsedStatementHeader extract(String text, {String? fileName}) {
    final normalized = PdfTextNormalizer.normalize(text);
    final bank = StatementTextUtils.detectBank(normalized);
    final last4 = StatementTextUtils.extractLast4(normalized) ??
        StatementTextUtils.extractLast4FromFileName(fileName);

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

    // Multi-line grouped HDFC blocks + legacy tabular header fallbacks.
    final summaryBox = _extractHdfcSummaryEquationBlock(normalized);
    final limitsBox = _extractHdfcLimitsAndDueBlock(filteredForDues);
    final tableFallback = _extractFromTabularHeader(filteredForDues);
    final twoLineDateFallback = _extractTwoLineLabeledDates(filteredForDues);

    final resolvedStmtDate = statementDate ??
        twoLineDateFallback.statementDate ??
        periodEnd ??
        tableFallback.statementDate;
    final candidateDueDate = dueDate ??
        twoLineDateFallback.dueDate ??
        limitsBox.dueDate ??
        tableFallback.dueDate;
    // Sanity guard: reject stale or far-future dates (>60 days after statementDate
    // or earlier than statementDate), preventing EMI/offer/history date leaks.
    final DateTime? resolvedDueDate = (candidateDueDate != null &&
            resolvedStmtDate != null &&
            (candidateDueDate.isBefore(resolvedStmtDate) ||
                candidateDueDate.difference(resolvedStmtDate).inDays > 60))
        ? null
        : candidateDueDate;
    final resolvedTotalDue =
        summaryBox.totalDue ?? totalDue ?? tableFallback.totalDue;
    final resolvedMinDue =
        minDue ?? limitsBox.minDue ?? tableFallback.minDue;
    final resolvedCreditLimit = creditLimit ?? limitsBox.creditLimit;
    final resolvedAvlCredit =
        availableCreditLimit ?? limitsBox.availableCreditLimit;
    final resolvedAvlCash =
        availableCashLimit ?? limitsBox.availableCashLimit;
    final resolvedPrev = previousDues ?? summaryBox.previousDues;
    final resolvedPayments = paymentsCredits ?? summaryBox.paymentsCredits;
    final resolvedPurchases = purchasesDebit ?? summaryBox.purchasesDebit;
    final resolvedFinance = financeCharges ?? summaryBox.financeCharges;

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
      creditLimit: resolvedCreditLimit,
      previousDues: resolvedPrev,
      paymentsCredits: resolvedPayments,
      purchasesDebit: resolvedPurchases,
      financeCharges: resolvedFinance,
      availableCreditLimit: resolvedAvlCredit,
      availableCashLimit: resolvedAvlCash,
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

  /// Matches the modern 3-to-4-line HDFC equation summary block:
  /// ```text
  /// PREVIOUS STATEMENT DUES  PAYMENTS/CREDITS  PURCHASES/DEBIT  FINANCE CHARGES  TOTAL AMOUNT DUE
  /// RECEIVED  (Current Billing Cycle)
  /// _  + +  =  ₹2,896.00
  /// ₹5,116.76 ₹5,117.00 ₹2,896.26 ₹0.00
  /// ```
  static ({
    double? previousDues,
    double? paymentsCredits,
    double? purchasesDebit,
    double? financeCharges,
    double? totalDue,
  }) _extractHdfcSummaryEquationBlock(String text) {
    final lines = text.split('\n');
    final eqPattern = RegExp(r'=\s*(?:\u20B9|Rs\.?|INR)?\s*([\d,]+\.\d{2})');
    final fourAmtPattern = RegExp(r'(?:\u20B9|Rs\.?|INR)?\s*([\d,]+\.\d{2})');

    for (var i = 0; i < lines.length; i++) {
      final upper = lines[i].toUpperCase();
      final isEquationHeader =
          upper.contains('PREVIOUS STATEMENT DUES') &&
          (upper.contains('TOTAL AMOUNT DUE') ||
              upper.contains('PURCHASES'));
      if (!isEquationHeader) continue;

      double? totalDue;
      double? prevDues;
      double? payments;
      double? purchases;
      double? finance;

      for (var j = i + 1; j <= i + 4 && j < lines.length; j++) {
        final candidate = lines[j];
        if (totalDue == null) {
          final eqMatch = eqPattern.firstMatch(candidate);
          if (eqMatch != null) {
            totalDue = StatementTextUtils.parseAmount(eqMatch.group(1));
            continue;
          }
        }
        final amounts = fourAmtPattern
            .allMatches(candidate)
            .map((m) => StatementTextUtils.parseAmount(m.group(1)))
            .whereType<double>()
            .toList();
        if (amounts.length >= 4 && prevDues == null) {
          prevDues = amounts[0];
          payments = amounts[1];
          purchases = amounts[2];
          finance = amounts[3];
          if (totalDue == null && amounts.length >= 5) {
            totalDue = amounts[4];
          }
        }
      }

      if (totalDue != null || prevDues != null) {
        return (
          previousDues: prevDues,
          paymentsCredits: payments,
          purchasesDebit: purchases,
          financeCharges: finance,
          totalDue: totalDue,
        );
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

  /// Matches the modern multi-line HDFC limits + minimum due + due date block:
  /// ```text
  /// TOTAL CREDIT LIMIT  AVAILABLE CREDIT LIMIT AVAILABLE CASH LIMIT
  /// (Including Cash)  MINIMUM DUE  DUE DATE
  /// ₹89,000 ₹52,997 ₹35,600  ₹2,034.00  08 Jan, 2027
  /// ```
  static ({
    double? creditLimit,
    double? availableCreditLimit,
    double? availableCashLimit,
    double? minDue,
    DateTime? dueDate,
  }) _extractHdfcLimitsAndDueBlock(String text) {
    final lines = text.split('\n');
    final currencyValPattern =
        RegExp(r'(?:\u20B9|Rs\.?|INR)\s*([\d,]+(?:\.\d{2})?)');
    final dateRegex = RegExp(_dateGroup);

    for (var i = 0; i < lines.length - 1; i++) {
      final upper = lines[i].toUpperCase();
      final hasMinAndDue =
          upper.contains('MINIMUM DUE') && upper.contains('DUE DATE');
      final prevHasLimits = i > 0 &&
          lines[i - 1].toUpperCase().contains('TOTAL CREDIT LIMIT') &&
          lines[i - 1].toUpperCase().contains('AVAILABLE CREDIT LIMIT');
      final hasLimitsHere = upper.contains('TOTAL CREDIT LIMIT') &&
          upper.contains('AVAILABLE CREDIT LIMIT');

      if (!hasMinAndDue && !hasLimitsHere) continue;
      // When the current line is the limits header and the next line is `(Including Cash) MINIMUM DUE DUE DATE`,
      // let the next iteration consume the value row right beneath it.
      if (hasLimitsHere &&
          !hasMinAndDue &&
          i + 1 < lines.length &&
          lines[i + 1].toUpperCase().contains('MINIMUM DUE')) {
        continue;
      }

      final valueLine = lines[i + 1].trim();
      final dateMatch = dateRegex.firstMatch(valueLine);
      final beforeDate = dateMatch != null
          ? valueLine.substring(0, dateMatch.start)
          : valueLine;
      final dueDate = dateMatch != null
          ? StatementTextUtils.parseDate(dateMatch.group(1))
          : null;

      final values = currencyValPattern
          .allMatches(beforeDate)
          .map((m) => StatementTextUtils.parseAmount(m.group(1)))
          .whereType<double>()
          .toList();

      if (values.isEmpty && dueDate == null) continue;

      if (values.length >= 4 && (hasLimitsHere || prevHasLimits || hasMinAndDue)) {
        return (
          creditLimit: values[0],
          availableCreditLimit: values[1],
          availableCashLimit: values[2],
          minDue: values[3],
          dueDate: dueDate,
        );
      }

      if (hasMinAndDue && values.isNotEmpty) {
        return (
          creditLimit: null,
          availableCreditLimit: null,
          availableCashLimit: null,
          minDue: values.last,
          dueDate: dueDate,
        );
      }
    }

    return (
      creditLimit: null,
      availableCreditLimit: null,
      availableCashLimit: null,
      minDue: null,
      dueDate: null,
    );
  }

  /// Strict 2-line label-anchored date extractor for columnar headers where
  /// `STATEMENT DATE` or `PAYMENT DUE DATE` sits on one line and the value
  /// sits on the immediately following line. Never scans arbitrary body dates.
  static ({DateTime? statementDate, DateTime? dueDate})
      _extractTwoLineLabeledDates(String text) {
    final lines = text.split('\n');
    final dateRegex = RegExp(_dateGroup);
    DateTime? stmtDate;
    DateTime? dueDate;

    for (var i = 0; i < lines.length - 1; i++) {
      final headerUpper = lines[i].toUpperCase();
      final nextLine = lines[i + 1].trim();
      if (nextLine.isEmpty) continue;

      if (stmtDate == null &&
          RegExp(r'\bSTATEMENT\s+(?:GENERATION\s+)?DATE\b')
              .hasMatch(headerUpper) &&
          !dateRegex.hasMatch(lines[i])) {
        final m = dateRegex.firstMatch(nextLine);
        if (m != null) {
          stmtDate = StatementTextUtils.parseDate(m.group(1));
        }
      }

      if (dueDate == null &&
          RegExp(r'\b(?:PAYMENT\s+)?DUE\s+DATE\b').hasMatch(headerUpper) &&
          !dateRegex.hasMatch(lines[i])) {
        // Match the date on the next line corresponding to due date.
        final matches = dateRegex.allMatches(nextLine).toList();
        if (matches.isNotEmpty) {
          final picked = headerUpper.contains('STATEMENT') &&
                  matches.length >= 2 &&
                  headerUpper.indexOf('DUE DATE') >
                      headerUpper.indexOf('STATEMENT')
              ? matches[1]
              : matches.first;
          dueDate = StatementTextUtils.parseDate(picked.group(1));
        }
      }
    }

    return (statementDate: stmtDate, dueDate: dueDate);
  }
}
