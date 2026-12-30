import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../data/db/app_database.dart';
import '../../features/cards/domain/billing_cycle_utils.dart';
import '../utils/due_date_utils.dart';
import 'settings_service.dart';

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
  final target = ValueNotifier<String?>(null);
  List<int> days = const [5, 2, 0];
  final failedSlots = <int>{};
  final scheduled = <int, DateTime>{};
  DateTime? lastScheduledAt;
  int lastAttemptedSlots = 0;
  DateTime? get next =>
      (scheduled.values.where((t) => t.isAfter(DateTime.now())).toList()
            ..sort())
          .firstOrNull;
  void open(NotificationResponse event) {
    final raw = event.payload;
    if (raw != null && RegExp(r'^(loan|card):[1-9][0-9]*$').hasMatch(raw)) {
      target.value = raw;
    }
  }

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
      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: open,
      );
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp == true &&
          launch?.notificationResponse != null) {
        open(launch!.notificationResponse!);
      }
      days = await SettingsService().reminderDays();

      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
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

  Future<bool> available() async {
    try {
      final host = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (await host?.areNotificationsEnabled() != true) return false;
      final channels = await host?.getNotificationChannels();
      return channels == null ||
          channels.any(
            (c) => c.id == _channelId && c.importance != Importance.none,
          );
    } catch (_) {
      return false;
    }
  }

  Future<void> testAlert() => _plugin.show(
    id: 42,
    title: 'Folio reminder',
    body: 'Test alert',
    notificationDetails: _notificationDetails(),
  );

  Future<bool> requestPermission() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    try {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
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
  }) => (isLoan ? 200000 : 100000) + (entityId * 10) + slotIndex;

  Future<void> syncAll({
    required List<CreditCardEntry> cards,
    required List<LoanEntry> loans,
    List<({String key, DateTime dueDate})> planned = const [],
    required bool enabled,
  }) async {
    await initialize();
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _plugin.cancelAll();
      scheduled.clear();
      failedSlots.clear();
      lastAttemptedSlots = 0;
      if (!enabled) return;
      for (final card in cards) {
        await scheduleCard(card, enabled: true);
      }
      for (final loan in loans) {
        await scheduleLoan(loan, enabled: true);
      }
      for (final item in planned) {
        await schedulePlannedBill(
          token: item.key,
          dueDate: item.dueDate,
          enabled: true,
        );
      }
      lastScheduledAt = DateTime.now();
    } catch (_) {
      // Ignore on unsupported runtimes.
    }
  }

  /// Deterministic notification ID space for recurring/planned obligations.
  static int plannedNotificationId(String token, int slotIndex) {
    var hash = 0;
    for (final code in token.codeUnits) {
      hash = (hash * 31 + code) & 0x0FFFFFFF;
    }
    return 300000 + (hash % 600000) * 3 + slotIndex.clamp(0, 2);
  }

  Future<void> schedulePlannedBill({
    required String token,
    required DateTime dueDate,
    required bool enabled,
  }) async {
    await initialize();
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    for (var s = 0; s < 3; s++) {
      final id = plannedNotificationId(token, s);
      scheduled.remove(id);
      try {
        await _plugin.cancel(id: id);
      } catch (_) {}
    }
    if (!enabled) return;
    final now = DateTime.now();
    final slots = DueDateUtils.buildReminderSlotsForDate(
      days: days,
      dueDate: dueDate,
      now: now,
    );
    final details = _notificationDetails();
    for (final slot in slots) {
      final id = plannedNotificationId(token, slot.slotIndex);
      lastAttemptedSlots++;
      final localTime = tz.TZDateTime.from(slot.scheduledAt, tz.local);
      try {
        await _plugin.zonedSchedule(
          id: id,
          title: 'Folio reminder',
          body: 'Open Folio to review an upcoming payment.',
          scheduledDate: localTime,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
        scheduled[id] = slot.scheduledAt;
        failedSlots.remove(id);
      } catch (_) {
        failedSlots.add(id);
      }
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
      days: days,
      dueDate: cycle.dueDate,
      now: now,
    );
    final details = _notificationDetails();

    for (final slot in slots) {
      final localTime = tz.TZDateTime.from(slot.scheduledAt, tz.local);
      try {
        await _plugin.zonedSchedule(
          id: notificationId(
            isLoan: false,
            entityId: card.id,
            slotIndex: slot.slotIndex,
          ),
          title: 'Folio reminder',
          body: 'Open Folio to review an upcoming payment.',
          scheduledDate: localTime,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: 'card:${card.id}',
        );
        scheduled[notificationId(
              isLoan: false,
              entityId: card.id,
              slotIndex: slot.slotIndex,
            )] =
            slot.scheduledAt;
        failedSlots.remove(notificationId(isLoan:false,entityId:card.id,slotIndex:slot.slotIndex));
      } catch (_) {
        failedSlots.add(notificationId(isLoan:false,entityId:card.id,slotIndex:slot.slotIndex));
      }
    }
  }

  Future<void> scheduleLoan(LoanEntry loan, {required bool enabled}) async {
    await initialize();
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    await cancelLoan(loan.id);
    if (!enabled) return;

    final completed = loan.paidEmis >= loan.totalEmis && loan.totalEmis > 0;
    if (completed || loan.emiAmount <= 0) return;

    final now = DateTime.now();
    final slots = DueDateUtils.buildReminderSlotsForDate(
      days: days,
      dueDate: DueDateUtils.emiDate(
        loan.emiDay,
        paid:
            loan.isPaidThisMonth &&
            (loan.paidMonth == null ||
                loan.paidMonth == now.year * 100 + now.month),
        now: now,
      ),
      now: now,
    );
    final details = _notificationDetails();

    for (final slot in slots) {
      final localTime = tz.TZDateTime.from(slot.scheduledAt, tz.local);
      try {
        await _plugin.zonedSchedule(
          id: notificationId(
            isLoan: true,
            entityId: loan.id,
            slotIndex: slot.slotIndex,
          ),
          title: 'Folio reminder',
          body: 'Open Folio to review an upcoming payment.',
          scheduledDate: localTime,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: 'loan:${loan.id}',
        );
        scheduled[notificationId(
              isLoan: true,
              entityId: loan.id,
              slotIndex: slot.slotIndex,
            )] =
            slot.scheduledAt;
        failedSlots.remove(notificationId(isLoan:true,entityId:loan.id,slotIndex:slot.slotIndex));
      } catch (_) {
        failedSlots.add(notificationId(isLoan:true,entityId:loan.id,slotIndex:slot.slotIndex));
      }
    }
  }

  Future<void> cancelCard(int cardId) async {
    for (int i = 0; i < 3; i++) {
      scheduled.remove(
        notificationId(isLoan: false, entityId: cardId, slotIndex: i),
      );
    }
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
    for (int i = 0; i < 3; i++) {
      scheduled.remove(
        notificationId(isLoan: true, entityId: loanId, slotIndex: i),
      );
    }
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
        visibility:
            NotificationVisibility.private, // Hide balances on lock screen
      ),
    );
  }
}
