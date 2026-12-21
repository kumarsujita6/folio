import 'statement_models.dart';
import 'statement_text_utils.dart';

/// Resilient regex-based header extractor tailored for Indian credit card
/// statements (HDFC, Axis, SBI, ICICI, Kotak, IDFC, Amex + generic fallback).
abstract final class StatementHeaderExtractor {
  static const String _dateGroup =
      r'(\d{4}[-/]\d{1,2}[-/]\d{1,2}|\d{1,2}[-/.]\d{1,2}[-/.]\d{2,4}|\d{1,2}[\s-]+[A-Za-z]{3,9},?[\s-]+\d{2,4}|[A-Za-z]{3,9}\s+\d{1,2},?\s+\d{2,4})';
  static const String _amtGroup =
      r'(?:' '\u20B9' r'|INR|Rs\.?)?[ \t]*([0-9][0-9,]*(?:\.\d{1,2})?)';

  static ParsedStatementHeader extract(String text) {
    final normalized = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final bank = StatementTextUtils.detectBank(normalized);
    final last4 = StatementTextUtils.extractLast4(normalized);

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
        RegExp(
          r'statement\s*period[^\n]{0,30}(?:to|-)\s*' + _dateGroup,
          caseSensitive: false,
        ),
      ],
    );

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

    final totalDue = _findAmount(
      normalized,
      [
        RegExp(
          r'total[ \t]*(?:amount[ \t]*)?due[ \t]*[:=-]?[ \t]*' + _amtGroup,
          caseSensitive: false,
        ),
        RegExp(
          r'total[ \t]*payment[ \t]*due[ \t]*[:=-]?[ \t]*' + _amtGroup,
          caseSensitive: false,
        ),
        RegExp(
          r'closing[ \t]*balance[ \t]*[:=-]?[ \t]*' + _amtGroup,
          caseSensitive: false,
        ),
        RegExp(
          r'new[ \t]*balance[ \t]*[:=-]?[ \t]*' + _amtGroup,
          caseSensitive: false,
        ),
      ],
    );

    final minDue = _findAmount(
      normalized,
      [
        RegExp(
          r'minimum[ \t]*(?:amount[ \t]*)?due[ \t]*[:=-]?[ \t]*' + _amtGroup,
          caseSensitive: false,
        ),
        RegExp(
          r'min\.?[ \t]*(?:amt\.?|amount)?[ \t]*due[ \t]*[:=-]?[ \t]*' +
              _amtGroup,
          caseSensitive: false,
        ),
        RegExp(
          r'minimum[ \t]*payment[ \t]*due[ \t]*[:=-]?[ \t]*' + _amtGroup,
          caseSensitive: false,
        ),
      ],
    );

    final creditLimit = _findAmount(
      normalized,
      [
        RegExp(
          r'total[ \t]*credit[ \t]*limit[ \t]*[:=-]?[ \t]*' + _amtGroup,
          caseSensitive: false,
        ),
        RegExp(
          r'credit[ \t]*limit[ \t]*[:=-]?[ \t]*' + _amtGroup,
          caseSensitive: false,
        ),
      ],
    );

    // Handle stacked column-header layouts (common in HDFC/ICICI PDFs):
    // e.g.:
    //   Payment Due Date    Total Dues    Minimum Due
    //   05/01/2027          48,250.00     2,410.00
    final tableFallback = _extractFromTabularHeader(normalized);

    final resolvedDueDate = dueDate ?? tableFallback.dueDate;
    final resolvedTotalDue = totalDue ?? tableFallback.totalDue;
    final resolvedMinDue = minDue ?? tableFallback.minDue;
    final resolvedStmtDate = statementDate ?? tableFallback.statementDate;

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
      totalDue: resolvedTotalDue,
      minDue: resolvedMinDue,
      creditLimit: creditLimit,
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
  /// such as `Payment Due Date   Total Dues   Minimum Due`.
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
      final dueDate =
          dateMatch != null ? StatementTextUtils.parseDate(dateMatch.group(1)) : null;

      final remainder = dateMatch != null
          ? valueLine.substring(dateMatch.end)
          : valueLine;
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
}
