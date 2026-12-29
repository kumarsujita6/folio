import '../../../core/utils/due_date_utils.dart';
import '../../../core/utils/money.dart';
import '../../../data/db/app_database.dart';

/// Priority rank decision returned by [BillingCycleUtils.evaluateBillUpdate].
enum BillUpdateDecision {
  /// New billing cycle (`newStatementDate > activeStatementDate + 10 days`):
  /// opens a new bill and resets `paidAmount` / `isPaidThisCycle`.
  openNewCycle,

  /// Initial bill or same-cycle update from an equal-or-higher priority source.
  updateCurrentCycle,

  /// Same cycle from a lower-priority source (e.g. reminder SMS vs PDF).
  blockedLowerPriority,

  /// Same cycle already marked Paid; SMS must not flip it back to unpaid.
  blockedAlreadyPaid,

  /// Incoming statement date is older than the active statement date.
  blockedOlderCycle,
}

/// Resolved display & urgency state for a credit card's active billing cycle.
class CardCycleStatus {
  const CardCycleStatus({
    required this.statementDate,
    required this.dueDate,
    required this.nextStatementDate,
    required this.daysUntilNextStatement,
    required this.remainingDue,
    required this.isPaid,
    required this.isOverdue,
    required this.daysOverdue,
    required this.daysUntilDue,
    required this.urgency,
    required this.statusLabel,
    required this.badgeLabel,
    required this.billSource,
  });

  final DateTime statementDate;
  final DateTime dueDate;
  final DateTime nextStatementDate;
  final int daysUntilNextStatement;
  final double remainingDue;
  final bool isPaid;
  final bool isOverdue;
  final int daysOverdue;
  final int daysUntilDue;
  final DueUrgency urgency;
  final String statusLabel;
  final String? badgeLabel;
  final String billSource;

  String get nextBillLabel =>
      'Next bill in $daysUntilNextStatement day${daysUntilNextStatement == 1 ? '' : 's'}';
}

/// Billing cycle date calculator handling short months (Feb 28/29, 30-day
/// months) safely from a card's configured `statementDay` and `dueDay`.
class BillingCycleInfo {
  const BillingCycleInfo({
    required this.previousStatementDate,
    required this.lastStatementDate,
    required this.nextStatementDate,
    required this.activeCycleDueDate,
    required this.nextDueDate,
    required this.unbilledStartDate,
    required this.daysUntilNextStatement,
  });

  final DateTime previousStatementDate;
  final DateTime lastStatementDate;
  final DateTime nextStatementDate;

  /// Due date anchored directly to [lastStatementDate] (e.g., statement on
  /// 20 Dec 2026 + dueDay 7 => 07 Jan 2027; statement on 5 Dec 2026 + dueDay 25
  /// => 25 Dec 2026).
  final DateTime activeCycleDueDate;

  /// Closest upcoming occurrence of `dueDay >= today`.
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
  /// Strict source priority:
  /// PDF Statement (3) > Verified Bill SMS (2) > Manual Edit (1) > Estimate (0).
  static int billSourceRank(String source) {
    return switch (source.toLowerCase()) {
      'pdf' => 3,
      'sms' => 2,
      'manual' => 1,
      _ => 0,
    };
  }

  static DateTime dayOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  /// Evaluates whether an incoming bill update may modify a card's active cycle.
  static BillUpdateDecision evaluateBillUpdate({
    required DateTime? currentActiveStatementDate,
    required String currentBillSource,
    required bool currentIsPaid,
    required DateTime? newStatementDate,
    required String incomingSource,
  }) {
    final currentRank = billSourceRank(currentBillSource);
    final incomingRank = billSourceRank(incomingSource);

    if (currentActiveStatementDate == null) {
      if (currentIsPaid &&
          incomingSource == 'sms' &&
          currentRank >= incomingRank) {
        return BillUpdateDecision.blockedAlreadyPaid;
      }
      return BillUpdateDecision.openNewCycle;
    }

    if (newStatementDate == null) {
      if (incomingRank < currentRank) {
        return BillUpdateDecision.blockedLowerPriority;
      }
      if (currentIsPaid && incomingSource == 'sms') {
        return BillUpdateDecision.blockedAlreadyPaid;
      }
      return BillUpdateDecision.updateCurrentCycle;
    }

    final diffDays = dayOnly(newStatementDate)
        .difference(dayOnly(currentActiveStatementDate))
        .inDays;

    if (diffDays > 10) {
      return BillUpdateDecision.openNewCycle;
    }
    if (diffDays < -4) {
      return BillUpdateDecision.blockedOlderCycle;
    }
    // Same cycle (+/-4 days) or transitional window (5..10 days)
    if (incomingRank < currentRank) {
      return BillUpdateDecision.blockedLowerPriority;
    }
    if (currentIsPaid && incomingSource == 'sms' && diffDays.abs() <= 4) {
      return BillUpdateDecision.blockedAlreadyPaid;
    }
    return BillUpdateDecision.updateCurrentCycle;
  }

  /// Infers the statement date associated with a bill's [dueDate] from the
  /// card's configured `statementDay` and `dueDay`.
  static DateTime inferStatementDateFromDueDate({
    required DateTime dueDate,
    required int statementDay,
    required int dueDay,
  }) {
    final safeStmtDay = statementDay.clamp(1, 31);
    final safeDueDay = dueDay.clamp(1, 31);
    final monthOffset = safeDueDay < safeStmtDay ? -1 : 0;
    return clampDay(dueDate.year, dueDate.month + monthOffset, safeStmtDay);
  }

  /// Resolves the authoritative billing cycle status for UI display, reminders,
  /// and unbilled classification.
  ///
  /// - Unpaid bills with `activeStatementDate` & `activeDueDate` keep those
  ///   **exact** dates even after passing due date, surfacing `Overdue by X days`.
  /// - Paid bills show the closed statement date, `Paid`, and `Next bill in X days`.
  static CardCycleStatus resolveCardCycle(
    CreditCardEntry card, {
    StatementEntry? latestStatement,
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final today = dayOnly(ref);
    final schedule = compute(
      statementDay: card.statementDay,
      dueDay: card.dueDay,
      now: today,
    );

    final remaining = card.isPaidThisCycle
        ? 0.0
        : Money.remaining(card.totalDue, card.paidAmount);
    final noBill = card.totalDue <= 0 && card.billSource == 'none';
    final isPaid = !noBill && (card.isPaidThisCycle || remaining <= 0);

    final hasStoredCycle =
        card.activeStatementDate != null && card.activeDueDate != null;
    final hasValidStmt =
        latestStatement != null &&
        !latestStatement.dueDate.isBefore(latestStatement.statementDate) &&
        latestStatement.dueDate
                .difference(latestStatement.statementDate)
                .inDays <=
            60;

    final DateTime stmtDate;
    final DateTime dueDate;
    if (hasStoredCycle) {
      stmtDate = dayOnly(card.activeStatementDate!);
      dueDate = dayOnly(card.activeDueDate!);
    } else if (hasValidStmt) {
      stmtDate = dayOnly(latestStatement.statementDate);
      dueDate = dayOnly(latestStatement.dueDate);
    } else {
      stmtDate = schedule.lastStatementDate;
      dueDate = schedule.activeCycleDueDate;
    }

    final diffDays = dueDate.difference(today).inDays;
    final isOverdue = !noBill && !isPaid && diffDays < 0;
    final daysOverdue = isOverdue ? -diffDays : 0;

    final DueUrgency urgency;
    final String statusLabel;
    final String? badgeLabel;

    if (noBill) {
      urgency = DueUrgency.normal;
      statusLabel = card.activeStatementDate == null
          ? 'No active bill'
          : 'Awaiting statement';
      badgeLabel = null;
    } else if (isPaid) {
      urgency = DueUrgency.paid;
      statusLabel = 'Paid';
      badgeLabel = 'PAID';
    } else if (isOverdue) {
      urgency = DueUrgency.critical;
      statusLabel = 'Overdue by $daysOverdue day${daysOverdue == 1 ? '' : 's'}';
      badgeLabel = 'OVERDUE';
    } else if (diffDays == 0) {
      urgency = DueUrgency.critical;
      statusLabel = 'Due today';
      badgeLabel = 'DUE TODAY';
    } else if (diffDays == 1) {
      urgency = DueUrgency.critical;
      statusLabel = 'Due tomorrow';
      badgeLabel = '1D LEFT';
    } else if (diffDays <= 3) {
      urgency = DueUrgency.critical;
      statusLabel = 'Statement due in $diffDays days';
      badgeLabel = '${diffDays}D LEFT';
    } else if (diffDays <= 7) {
      urgency = DueUrgency.warning;
      statusLabel = 'Statement due in $diffDays days';
      badgeLabel = '${diffDays}D LEFT';
    } else {
      urgency = DueUrgency.normal;
      statusLabel = 'Statement due in $diffDays days';
      badgeLabel = null;
    }

    return CardCycleStatus(
      statementDate: stmtDate,
      dueDate: dueDate,
      nextStatementDate: schedule.nextStatementDate,
      daysUntilNextStatement: schedule.daysUntilNextStatement,
      remainingDue: remaining,
      isPaid: isPaid,
      isOverdue: isOverdue,
      daysOverdue: daysOverdue,
      daysUntilDue: diffDays,
      urgency: urgency,
      statusLabel: !isPaid && remaining > 0 && card.paidAmount > 0
          ? 'Partially paid \u00B7 $statusLabel'
          : statusLabel,
      badgeLabel: badgeLabel,
      billSource: card.billSource,
    );
  }

  /// Returns true when a parsed statement PDF represents an older/historical
  /// billing cycle that should default strictly to Archive Only rather than
  /// mutating the card's current active bill.
  static bool isHistoricalStatement({
    required DateTime parsedStatementDate,
    DateTime? parsedDueDate,
    required CreditCardEntry card,
    DateTime? now,
  }) {
    final today = dayOnly(now ?? DateTime.now());
    final stmtDay = dayOnly(parsedStatementDate);
    final activeStmt = card.activeStatementDate != null
        ? dayOnly(card.activeStatementDate!)
        : lastStatementDate(card.statementDay, today);

    // Strictly older than the card's active cycle (or scheduled cycle) by > 4 days.
    if (stmtDay.difference(activeStmt).inDays < -4) {
      return true;
    }

    // Past due date while the card tracks a newer cycle or was manually updated
    // more recently than this statement date.
    if (parsedDueDate != null && dayOnly(parsedDueDate).isBefore(today)) {
      final tracksNewerCycle =
          card.activeStatementDate != null &&
          dayOnly(card.activeStatementDate!).isAfter(stmtDay);
      final manuallyUpdatedMoreRecently =
          card.manualBillAnchorAt != null &&
          card.manualBillAnchorAt!.isAfter(stmtDay);
      if (tracksNewerCycle ||
          manuallyUpdatedMoreRecently ||
          activeStmt.isAfter(stmtDay)) {
        return true;
      }
    }

    return false;
  }

  /// Returns payments applied strictly to the card's current billing cycle
  /// (on or after `startOfDay(activeStatementDate ?? lastStatementDate)`).
  static List<PaymentHistoryEntry> paymentsForCurrentCycle(
    CreditCardEntry card,
    List<PaymentHistoryEntry> allCardPayments, {
    DateTime? now,
  }) {
    final cycleStart = dayOnly(
      card.activeStatementDate ?? lastStatementDate(card.statementDay, now),
    );
    return allCardPayments
        .where(
          (p) =>
              !p.isReverted &&
              p.entityType == 'card' &&
              p.entityId == card.id &&
              (p.cycleAt == null
                  ? !dayOnly(p.paidAt).isBefore(cycleStart)
                  : dayOnly(p.cycleAt!) == cycleStart),
        )
        .toList();
  }

  /// True when a credit card spend dated [txDate] occurred strictly after the
  /// card's current closed statement date and belongs in **Unbilled**.
  static bool isUnbilledSpendDate(
    CreditCardEntry card,
    DateTime txDate, {
    StatementEntry? latestStatement,
    DateTime? now,
  }) {
    final cutoff =
        card.activeStatementDate ??
        latestStatement?.statementDate ??
        lastStatementDate(card.statementDay, now);
    return dayOnly(txDate).isAfter(dayOnly(cutoff));
  }

  /// Returns a valid local calendar date clamping [day] to the last day of
  /// ([year], [month]) (e.g., day 31 in Feb 2027 -> Feb 28; Feb 2028 -> Feb 29).
  static DateTime clampDay(int year, int month, int day) {
    final normalizedMonth = DateTime(year, month, 1);
    final lastDay = DateTime(
      normalizedMonth.year,
      normalizedMonth.month + 1,
      0,
    ).day;
    final clamped = day.clamp(1, lastDay);
    return DateTime(normalizedMonth.year, normalizedMonth.month, clamped);
  }

  /// Computes the payment due date anchored to a specific [statementDate].
  /// - If `dueDay < statementDay` (e.g., 20th stmt, 7th due), due falls in the
  ///   **following month**.
  /// - If `dueDay >= statementDay` (e.g., 5th stmt, 25th due), due falls in the
  ///   **same month**.
  static DateTime dueDateForStatement({
    required DateTime statementDate,
    required int statementDay,
    required int dueDay,
  }) {
    final safeStmtDay = statementDay.clamp(1, 31);
    final safeDueDay = dueDay.clamp(1, 31);
    final targetMonthOffset = safeDueDay < safeStmtDay ? 1 : 0;
    return clampDay(
      statementDate.year,
      statementDate.month + targetMonthOffset,
      safeDueDay,
    );
  }

  /// Convenience returning the current/most recent closed statement date.
  static DateTime lastStatementDate(int statementDay, [DateTime? now]) {
    return compute(
      statementDay: statementDay,
      dueDay: 1,
      now: now,
    ).lastStatementDate;
  }

  /// Convenience returning the next upcoming statement generation date.
  static DateTime nextStatementDate(int statementDay, [DateTime? now]) {
    return compute(
      statementDay: statementDay,
      dueDay: 1,
      now: now,
    ).nextStatementDate;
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

    final activeDue = dueDateForStatement(
      statementDate: lastStmt,
      statementDay: safeStmtDay,
      dueDay: safeDueDay,
    );

    // Closest upcoming due date relative to today.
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
      activeCycleDueDate: activeDue,
      nextDueDate: nextDue,
      unbilledStartDate: unbilledStart,
      daysUntilNextStatement: daysUntilNext < 0 ? 0 : daysUntilNext,
    );
  }
}
