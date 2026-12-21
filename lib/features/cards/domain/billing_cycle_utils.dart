/// Billing cycle date calculator handling short months (Feb 28/29, 30-day
/// months) safely from a card's configured `statementDay` and `dueDay`.
class BillingCycleInfo {
  const BillingCycleInfo({
    required this.previousStatementDate,
    required this.lastStatementDate,
    required this.nextStatementDate,
    required this.nextDueDate,
    required this.unbilledStartDate,
    required this.daysUntilNextStatement,
  });

  final DateTime previousStatementDate;
  final DateTime lastStatementDate;
  final DateTime nextStatementDate;
  final DateTime nextDueDate;
  final DateTime unbilledStartDate;
  final int daysUntilNextStatement;

  /// Returns true when [txDate] falls inside the open unbilled cycle
  /// (`lastStatementDate + 1 day` through `nextStatementDate`).
  bool isUnbilledDate(DateTime txDate) {
    final day = DateTime(txDate.year, txDate.month, txDate.day);
    return !day.isBefore(unbilledStartDate) && !day.isAfter(nextStatementDate);
  }
}

abstract final class BillingCycleUtils {
  /// Returns a valid local calendar date clamping [day] to the last day of
  /// ([year], [month]) (e.g., day 31 in Feb 2027 -> Feb 28; Feb 2028 -> Feb 29).
  static DateTime clampDay(int year, int month, int day) {
    final normalizedMonth = DateTime(year, month, 1);
    final lastDay = DateTime(normalizedMonth.year, normalizedMonth.month + 1, 0).day;
    final clamped = day.clamp(1, lastDay);
    return DateTime(normalizedMonth.year, normalizedMonth.month, clamped);
  }

  /// Computes the closed statement cycle and open unbilled cycle relative to [now].
  static BillingCycleInfo compute({
    required int statementDay,
    required int dueDay,
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final safeStmtDay = statementDay.clamp(1, 31);
    final safeDueDay = dueDay.clamp(1, 31);

    final thisMonthStmt = clampDay(today.year, today.month, safeStmtDay);
    final DateTime lastStmt;
    final DateTime prevStmt;
    final DateTime nextStmt;

    if (!today.isBefore(thisMonthStmt)) {
      lastStmt = thisMonthStmt;
      prevStmt = clampDay(today.year, today.month - 1, safeStmtDay);
      nextStmt = clampDay(today.year, today.month + 1, safeStmtDay);
    } else {
      lastStmt = clampDay(today.year, today.month - 1, safeStmtDay);
      prevStmt = clampDay(today.year, today.month - 2, safeStmtDay);
      nextStmt = thisMonthStmt;
    }

    // Next due date relative to today (closest upcoming dueDay >= today).
    final thisMonthDue = clampDay(today.year, today.month, safeDueDay);
    final nextDue = !today.isAfter(thisMonthDue)
        ? thisMonthDue
        : clampDay(today.year, today.month + 1, safeDueDay);

    final unbilledStart = lastStmt.add(const Duration(days: 1));
    final daysUntilNext = nextStmt.difference(today).inDays;

    return BillingCycleInfo(
      previousStatementDate: prevStmt,
      lastStatementDate: lastStmt,
      nextStatementDate: nextStmt,
      nextDueDate: nextDue,
      unbilledStartDate: unbilledStart,
      daysUntilNextStatement: daysUntilNext < 0 ? 0 : daysUntilNext,
    );
  }
}
