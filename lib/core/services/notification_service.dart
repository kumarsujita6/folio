import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../data/db/app_database.dart';
import '../../features/cards/domain/billing_cycle_utils.dart';
import '../utils/currency_formatter.dart';
import '../utils/due_date_utils.dart';

/// Offline local reminder scheduler for credit cards and loan EMIs.
///
/// Schedules notifications at **5 days before**, **2 days before**, and
/// **9:00 AM on the due date** for every unpaid item, cancelling them
/// automatically when marked paid or deleted.
class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String _channelId = 'folio_due_reminders';
  static const String _channelName = 'Due Date Reminders';
  static const String _channelDesc =
      'Offline alerts 5 days, 2 days, and 9:00 AM on card and EMI due dates.';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      _initialized = true;
      return;
    }
    try {
      tz_data.initializeTimeZones();
      _configureLocalTimezone();

      const settings = InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_folio'),
      );
      await _plugin.initialize(settings: settings);

      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDesc,
          importance: Importance.high,
        ),
      );
      _initialized = true;
    } catch (_) {
      // Gracefully no-op in headless/test environments.
    }
  }

  /// Picks a timezone matching the device's current UTC offset (no network).
  void _configureLocalTimezone() {
    try {
      final now = DateTime.now();
      final offset = now.timeZoneOffset;
      // Prefer Asia/Kolkata when offset is +05:30; otherwise match by offset.
      if (offset == const Duration(hours: 5, minutes: 30)) {
        tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
        return;
      }
      for (final entry in tz.timeZoneDatabase.locations.entries) {
        final loc = entry.value;
        final sample = tz.TZDateTime.from(now.toUtc(), loc);
        if (sample.timeZoneOffset == offset) {
          tz.setLocalLocation(loc);
          return;
        }
      }
      tz.setLocalLocation(tz.UTC);
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
  }

  Future<bool> requestPermission() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    try {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return (await androidPlugin?.requestNotificationsPermission()) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Deterministic notification ID space:
  /// - Credit cards: 100000 + (id * 10) + slotIndex (0..2)
  /// - Loans / EMIs: 200000 + (id * 10) + slotIndex (0..2)
  static int notificationId({
    required bool isLoan,
    required int entityId,
    required int slotIndex,
  }) =>
      (isLoan ? 200000 : 100000) + (entityId * 10) + slotIndex;

  Future<void> syncAll({
    required List<CreditCardEntry> cards,
    required List<LoanEntry> loans,
    required bool enabled,
  }) async {
    await initialize();
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _plugin.cancelAll();
      if (!enabled) return;
      for (final card in cards) {
        await scheduleCard(card, enabled: true);
      }
      for (final loan in loans) {
        await scheduleLoan(loan, enabled: true);
      }
    } catch (_) {
      // Ignore on unsupported runtimes.
    }
  }

  Future<void> scheduleCard(
    CreditCardEntry card, {
    required bool enabled,
  }) async {
    await initialize();
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    await cancelCard(card.id);
    if (!enabled) return;

    final remaining = card.isPaidThisCycle
        ? 0.0
        : (card.totalDue - card.paidAmount).clamp(0.0, double.infinity);
    if (remaining <= 0) return;

    final now = DateTime.now();
    final cycle = BillingCycleUtils.resolveCardCycle(card, now: now);
    final slots = DueDateUtils.buildReminderSlotsForDate(
      dueDate: cycle.dueDate,
      now: now,
    );
    final amountStr = CurrencyFormatter.formatInr(remaining);
    final details = _notificationDetails();

    for (final slot in slots) {
      final scheduled = tz.TZDateTime.from(slot.scheduledAt, tz.local);
      final dueLabel = DueDateUtils.formatShort(slot.dueDate);
      try {
        await _plugin.zonedSchedule(
          id: notificationId(
            isLoan: false,
            entityId: card.id,
            slotIndex: slot.slotIndex,
          ),
          title: '${card.bankName} ${card.cardName} \u00B7 ${slot.label}',
          body: '$amountStr due on $dueLabel (card \u2022\u2022 ${card.last4}).',
          scheduledDate: scheduled,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: 'card:${card.id}',
        );
      } catch (_) {}
    }
  }

  Future<void> scheduleLoan(
    LoanEntry loan, {
    required bool enabled,
  }) async {
    await initialize();
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    await cancelLoan(loan.id);
    if (!enabled) return;

    final completed = loan.paidEmis >= loan.totalEmis && loan.totalEmis > 0;
    if (loan.isPaidThisMonth || completed || loan.emiAmount <= 0) return;

    final now = DateTime.now();
    final slots = DueDateUtils.buildReminderSlots(
      dueDay: loan.emiDay,
      now: now,
    );
    final amountStr = CurrencyFormatter.formatInr(loan.emiAmount);
    final details = _notificationDetails();

    for (final slot in slots) {
      final scheduled = tz.TZDateTime.from(slot.scheduledAt, tz.local);
      final dueLabel = DueDateUtils.formatShort(slot.dueDate);
      try {
        await _plugin.zonedSchedule(
          id: notificationId(
            isLoan: true,
            entityId: loan.id,
            slotIndex: slot.slotIndex,
          ),
          title: '${loan.loanName} EMI \u00B7 ${slot.label}',
          body: '$amountStr debit from ${loan.lenderName} due on $dueLabel.',
          scheduledDate: scheduled,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: 'loan:${loan.id}',
        );
      } catch (_) {}
    }
  }

  Future<void> cancelCard(int cardId) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    for (var slot = 0; slot < 3; slot++) {
      try {
        await _plugin.cancel(
          id: notificationId(isLoan: false, entityId: cardId, slotIndex: slot),
        );
      } catch (_) {}
    }
  }

  Future<void> cancelLoan(int loanId) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    for (var slot = 0; slot < 3; slot++) {
      try {
        await _plugin.cancel(
          id: notificationId(isLoan: true, entityId: loanId, slotIndex: slot),
        );
      } catch (_) {}
    }
  }

  Future<void> cancelAll() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  NotificationDetails _notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.high,
        priority: Priority.high,
        visibility: NotificationVisibility.private, // Hide balances on lock screen
      ),
    );
  }
}
