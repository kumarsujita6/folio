import 'statement_text_utils.dart';

/// Reads contiguous payment cells in either row-major or column-major order.
/// Each value consumes the next pending header of the same type.
class PaymentSummary {
  double? total;
  double? minimum;
  DateTime? start;
  DateTime? end;
  DateTime? due;
  DateTime? generated;

  static const _label =
      r'\b(?:total\s+(?:payment|amount)\s+due|minimum\s+(?:payment|amount)\s+due|'
      r'statement\s+period|payment\s+due\s+date|statement\s+(?:generation\s+)?date)\b';
  static const _date = r'\d{1,2}/\d{1,2}/\d{4}';
  static const _money = r'([\d,]+\.\d{2})(?:\s*(Dr|Cr)\b)?';
  static final _merchantRow = RegExp(
    r'[ \t]+(?:\|\s*\d{2}:\d{2}|[A-Za-z].*[\d,]+\.\d{2})',
  );
  static final _labels = RegExp(_label, caseSensitive: false);
  static final _cell = RegExp(
    r'[\s|:*\u20B9()-]*(?:(' +
        _label +
        r')|(' +
        _date +
        r')\s*(?:-|\u2013|to)\s*(' +
        _date +
        r')|(' +
        _date +
        r')|' +
        _money +
        r')',
    caseSensitive: false,
  );

  static double? _payable(String? amount, String? suffix) =>
      suffix?.toLowerCase() == 'cr'
      ? 0.0
      : StatementTextUtils.parseAmount(amount);

  static PaymentSummary? parse(String text) {
    final heading = RegExp(
      r'\bpayment\s+summary\b',
      caseSensitive: false,
    ).firstMatch(text);
    for (final first in _labels.allMatches(text, heading?.end ?? 0)) {
      final result = PaymentSummary();
      final amounts = <String>[];
      final dates = <String>[];
      var hasPeriod = false;
      var offset = first.start;
      // Five labels and five values at most. Stop on unrelated content.
      for (var i = 0; i < 10; i++) {
        final cell = _cell.matchAsPrefix(text, offset);
        if (cell == null) break;
        offset = cell.end;
        final label = cell[1]?.toLowerCase();
        if (label != null) {
          if (label.startsWith('total') || label.startsWith('minimum')) {
            amounts.add(label);
          } else if (label.endsWith('period')) {
            hasPeriod = true;
          } else {
            dates.add(label);
          }
        } else if (cell[2] != null && hasPeriod) {
          result.start = StatementTextUtils.parseDate(cell[2]);
          result.end = StatementTextUtils.parseDate(cell[3]);
        } else if (cell[4] != null && dates.isNotEmpty) {
          // A dated merchant row cannot supply a missing generation date.
          if (_merchantRow.matchAsPrefix(text, offset) != null) break;
          final date = StatementTextUtils.parseDate(cell[4]);
          if (dates.removeAt(0).startsWith('payment')) {
            result.due = date;
          } else {
            result.generated = date;
          }
        } else if (cell[5] != null && amounts.isNotEmpty) {
          final value = _payable(cell[5], cell[6]);
          if (amounts.removeAt(0).startsWith('total')) {
            result.total = value;
          } else {
            result.minimum = value;
          }
        } else {
          break;
        }
      }
      if (hasPeriod &&
          result.end != null &&
          result.total != null &&
          result.minimum != null) {
        return result;
      }
    }
    return null;
  }

  // Require all seven adjacent amounts so a partial equation cannot borrow
  // a transaction amount or return the opening balance.
  static final _equation = RegExp(
    r'\baccount\s+summary\s*:?\s*previous\s+balance\b[\s\S]{0,350}?'
    r'total\s+payment\s+due\b'
    r'(?:[\s|:=+\u20B9()-]*[\d,]+\.\d{2}(?:\s*(?:Dr|Cr)\b)?){6}'
    r'[\s|:=+\u20B9()-]*'
    '$_money',
    caseSensitive: false,
  );

  static double? equationTotal(String text) {
    final match = _equation.firstMatch(text);
    return match == null ? null : _payable(match[1], match[2]);
  }
}
