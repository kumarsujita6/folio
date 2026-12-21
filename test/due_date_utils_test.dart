import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/utils/due_date_utils.dart';

void main() {
  group('DueDateUtils', () {
    test('clamps day 31 in shorter months and February (non-leap & leap)', () {
      expect(DueDateUtils.clampDay(2026, 2, 31), 28);
      expect(DueDateUtils.clampDay(2024, 2, 31), 29);
      expect(DueDateUtils.clampDay(2026, 4, 31), 30);
      expect(DueDateUtils.clampDay(2026, 12, 31), 31);
    });

    test('computes nextDueDate across month and year boundaries', () {
      final dec20 = DateTime(2026, 12, 20);
      expect(DueDateUtils.nextDueDate(25, now: dec20), DateTime(2026, 12, 25));
      expect(DueDateUtils.nextDueDate(20, now: dec20), DateTime(2026, 12, 20));
      expect(DueDateUtils.nextDueDate(5, now: dec20), DateTime(2027, 1, 5));

      final jan30 = DateTime(2026, 1, 30);
      expect(DueDateUtils.nextDueDate(29, now: jan30), DateTime(2026, 2, 28));
    });

    test('classifies urgency accurately (Paid=green, <=3 red, <=7 amber, >7 normal)', () {
      final now = DateTime(2026, 12, 10);

      expect(
        DueDateUtils.urgencyFor(dueDay: 11, isPaid: true, now: now),
        DueUrgency.paid,
      );
      // Today (0 days) and 3 days out -> critical
      expect(
        DueDateUtils.urgencyFor(dueDay: 10, isPaid: false, now: now),
        DueUrgency.critical,
      );
      expect(
        DueDateUtils.urgencyFor(dueDay: 13, isPaid: false, now: now),
        DueUrgency.critical,
      );
      // 4 to 7 days -> warning
      expect(
        DueDateUtils.urgencyFor(dueDay: 14, isPaid: false, now: now),
        DueUrgency.warning,
      );
      expect(
        DueDateUtils.urgencyFor(dueDay: 17, isPaid: false, now: now),
        DueUrgency.warning,
      );
      // 8+ days -> normal
      expect(
        DueDateUtils.urgencyFor(dueDay: 18, isPaid: false, now: now),
        DueUrgency.normal,
      );
    });

    test('generates readable status labels', () {
      final now = DateTime(2026, 12, 10);
      expect(
        DueDateUtils.cardStatusLabel(
          dueDay: 15,
          isPaid: true,
          remainingDue: 0,
          now: now,
        ),
        'Paid',
      );
      expect(
        DueDateUtils.cardStatusLabel(
          dueDay: 10,
          isPaid: false,
          remainingDue: 1200,
          now: now,
        ),
        'Due today',
      );
      expect(
        DueDateUtils.cardStatusLabel(
          dueDay: 11,
          isPaid: false,
          remainingDue: 1200,
          now: now,
        ),
        'Due tomorrow',
      );
      expect(
        DueDateUtils.cardStatusLabel(
          dueDay: 15,
          isPaid: false,
          remainingDue: 1200,
          now: now,
        ),
        'Statement due in 5 days',
      );
    });

    test('schedules reminders at 5 days before, 2 days before, and 9 AM due date', () {
      final now = DateTime(2026, 12, 10, 8, 0);
      final slots = DueDateUtils.buildReminderSlots(dueDay: 20, now: now);

      expect(slots.length, 3);
      expect(slots[0].scheduledAt, DateTime(2026, 12, 15, 9, 0));
      expect(slots[1].scheduledAt, DateTime(2026, 12, 18, 9, 0));
      expect(slots[2].scheduledAt, DateTime(2026, 12, 20, 9, 0));

      // When only 2 days remain at 10:00 AM, only the due-date 9 AM slot is future.
      final lateNow = DateTime(2026, 12, 18, 10, 0);
      final lateSlots = DueDateUtils.buildReminderSlots(dueDay: 20, now: lateNow);
      expect(lateSlots.length, 1);
      expect(lateSlots.single.scheduledAt, DateTime(2026, 12, 20, 9, 0));
    });
  });
}
