import 'package:intl/intl.dart';

/// Color-coded urgency bucket for upcoming bills and EMIs.
enum DueUrgency {
  /// Bill or EMI is already marked paid for the current cycle.
  paid,

  /// Due in 3 days or fewer (including today or overdue).
  critical,

  /// Due in 4 to 7 days.
  warning,

  /// Due in more than 7 days.
  normal,
}

/// Pure, testable due-date math and urgency classification.
abstract final class DueDateUtils {
  static final DateFormat _shortDate = DateFormat('d MMM');
  static final DateFormat _fullDate = DateFormat('d MMM yyyy');

  /// Clamps a day-of-month (1-31) to the last valid day of [year]/[month].
  static int clampDay(int year, int month, int day) {
    final clampedInput = day.clamp(1, 31);
    final lastDay = DateTime(year, month + 1, 0).day;
    return clampedInput > lastDay ? lastDay : clampedInput;
  }

  /// Returns the next occurrence of [dueDay] (1-31) relative to [reference].
  ///
  /// If [dueDay] in the current month is today or in the future, returns that
  /// date. Otherwise returns [dueDay] in the following month (clamped for
  /// shorter months such as February).
  static DateTime nextDueDate(int dueDay, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final thisMonthDay = clampDay(today.year, today.month, dueDay);
    final candidate = DateTime(today.year, today.month, thisMonthDay);
    if (!candidate.isBefore(today)) {
      return candidate;
    }
    final nextMonth = DateTime(today.year, today.month + 1, 1);
    final nextMonthDay = clampDay(nextMonth.year, nextMonth.month, dueDay);
    return DateTime(nextMonth.year, nextMonth.month, nextMonthDay);
  }

  /// Returns the next upcoming statement date for a card.
  static DateTime nextStatementDate(int statementDay, {DateTime? now}) =>
      nextDueDate(statementDay, now: now);

  /// Calendar days from [now] (truncated to local midnight) until the next
  /// occurrence of [dueDay]. Returns 0 if due today.
  static int daysUntilDue(int dueDay, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final target = nextDueDate(dueDay, now: today);
    return target.difference(today).inDays;
  }

  /// Urgency classification per Folio spec:
  /// - Green = Paid
  /// - Red <= 3 days
  /// - Amber <= 7 days
  /// - Neutral/Normal > 7 days
  static DueUrgency urgencyFor({
    required int dueDay,
    required bool isPaid,
    DateTime? now,
  }) {
    if (isPaid) return DueUrgency.paid;
    final days = daysUntilDue(dueDay, now: now);
    if (days <= 3) return DueUrgency.critical;
    if (days <= 7) return DueUrgency.warning;
    return DueUrgency.normal;
  }

  /// Human-readable pill text for credit cards.
  static String cardStatusLabel({
    required int dueDay,
    required bool isPaid,
    double remainingDue = 0,
    DateTime? now,
  }) {
    if (isPaid || remainingDue <= 0) return 'Paid';
    final days = daysUntilDue(dueDay, now: now);
    if (days == 0) return 'Due today';
    if (days == 1) return 'Due tomorrow';
    return 'Statement due in $days days';
  }

  /// Human-readable pill text for loans / EMIs.
  static DateTime emiDate(int day, {required bool paid, DateTime? now}) {
    final date = now ?? DateTime.now();
    final month = date.month + (paid ? 1 : 0);
    return DateTime(date.year, month, clampDay(date.year, month, day));
  }

  static String loanStatusLabel({
    required int emiDay,
    required bool isPaid,
    DateTime? now,
  }) {
    if (isPaid) return 'Paid this month';
    final date = now ?? DateTime.now();
    final days = emiDate(
      emiDay,
      paid: false,
      now: date,
    ).difference(DateTime(date.year, date.month, date.day)).inDays;
    if (days < 0) return 'EMI overdue by ${-days}d';
    if (days == 0) return 'EMI due today';
    if (days == 1) return 'EMI due tomorrow';
    return 'EMI due in $days days';
  }

  /// Exact reminder timestamps (5 days before, 2 days before, 9:00 AM due day)
  /// for the upcoming cycle, filtering out any instants already in the past.
  static List<ScheduledReminderSlot> buildReminderSlots({
    required int dueDay,
    required DateTime now,
  }) {
    final dueDate = nextDueDate(dueDay, now: now);
    return buildReminderSlotsForDate(dueDate: dueDate, now: now);
  }

  /// Exact reminder timestamps (5 days before, 2 days before, 9:00 AM due day)
  /// anchored to an explicit [dueDate], filtering out instants already past.
  static List<ScheduledReminderSlot> buildReminderSlotsForDate({
    required DateTime dueDate,
    required DateTime now,
    List<int> days = const [5, 2, 0],
  }) {
    final offsets = [
      for (int i = 0; i < days.length; i++)
        (
          slotIndex: i,
          daysBefore: days[i],
          label: days[i] == 0 ? 'Due today' : 'Due in ${days[i]} days',
        ),
    ];
    final result = <ScheduledReminderSlot>[];
    for (final offset in offsets) {
      final fireAt = DateTime(
        dueDate.year,
        dueDate.month,
        dueDate.day - offset.daysBefore,
        9, // 9:00 AM local time
        0,
      );
      if (fireAt.isAfter(now)) {
        result.add(
          ScheduledReminderSlot(
            slotIndex: offset.slotIndex,
            daysBefore: offset.daysBefore,
            label: offset.label,
            scheduledAt: fireAt,
            dueDate: dueDate,
          ),
        );
      }
    }
    return result;
  }

  static String formatShort(DateTime date) => _shortDate.format(date);
  static String formatFull(DateTime date) => _fullDate.format(date);
}

class ScheduledReminderSlot {
  const ScheduledReminderSlot({
    required this.slotIndex,
    required this.daysBefore,
    required this.label,
    required this.scheduledAt,
    required this.dueDate,
  });

  final int slotIndex;
  final int daysBefore;
  final String label;
  final DateTime scheduledAt;
  final DateTime dueDate;
}
