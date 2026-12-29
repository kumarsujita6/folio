import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/network/network_policy_guard.dart';
import '../../core/services/backup_crypto_service.dart';
import '../../core/services/biometric_lock_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/platform_channel_service.dart';
import '../../core/services/settings_service.dart';
import '../../core/utils/cash_flow_utils.dart';
import '../../features/cards/nfc/nfc_card_reader_service.dart';
import '../../features/cards/upi/upi_quick_pay_service.dart';
import '../../features/imap/imap_sync_service.dart';
import '../../features/banks/domain/bank_balance_engine.dart';
import '../../features/sms/domain/sms_apply_service.dart';
import '../../features/sms/domain/sms_payment_guard.dart';
import '../../features/sms/parser/sms_models.dart';
import '../../features/sms/parser/sms_parser.dart';
import '../../features/updates/app_update_service.dart';
import '../db/app_database.dart';
import '../repositories/folio_repository.dart';

/// Overridden in `main.dart` after opening the SQLCipher encrypted vault.
final demoModeProvider = Provider<bool>((ref) => false);

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('appDatabaseProvider must be overridden at launch');
});

final platformChannelProvider = Provider<PlatformChannelService>(
  (ref) => PlatformChannelService(),
);

final settingsServiceProvider = Provider<SettingsService>(
  (ref) => SettingsService(),
);

final biometricLockServiceProvider = Provider<BiometricLockService>(
  (ref) => BiometricLockService(),
);

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(),
);

final backupCryptoServiceProvider = Provider<BackupCryptoService>(
  (ref) => BackupCryptoService(),
);

final nfcCardReaderServiceProvider = Provider<NfcCardReaderService>(
  (ref) => NfcCardReaderService(platform: ref.watch(platformChannelProvider)),
);

final upiQuickPayServiceProvider = Provider<UpiQuickPayService>(
  (ref) => UpiQuickPayService(platform: ref.watch(platformChannelProvider)),
);

final networkPolicyGuardProvider = Provider<NetworkPolicyGuard>(
  (ref) => NetworkPolicyGuard(),
);

final imapSyncServiceProvider = Provider<ImapSyncService>(
  (ref) => ImapSyncService(policyGuard: ref.watch(networkPolicyGuardProvider)),
);

final appUpdateServiceProvider = Provider<AppUpdateService>(
  (ref) => AppUpdateService(policyGuard: ref.watch(networkPolicyGuardProvider)),
);

final folioRepositoryProvider = Provider<FolioRepository>((ref) {
  return FolioRepository(
    db: ref.watch(appDatabaseProvider),
    notifications: ref.watch(notificationServiceProvider),
  );
});

// --- Reactive Database Streams ---

final creditCardsProvider = StreamProvider<List<CreditCardEntry>>((ref) {
  return ref.watch(folioRepositoryProvider).watchCards();
});

final loansProvider = StreamProvider<List<LoanEntry>>((ref) {
  return ref.watch(folioRepositoryProvider).watchLoans();
});

final bankAccountsProvider = StreamProvider<List<BankAccountEntry>>((ref) {
  return ref.watch(folioRepositoryProvider).watchBankAccounts();
});

final bankTransactionsProvider =
    StreamProvider.family<List<BankTransactionEntry>, int>((ref, accountId) {
      return ref
          .watch(folioRepositoryProvider)
          .watchBankTransactions(accountId);
    });

typedef HistoryKey = ({String entityType, int entityId});

final paymentHistoryProvider =
    StreamProvider.family<List<PaymentHistoryEntry>, HistoryKey>((ref, key) {
      return ref
          .watch(folioRepositoryProvider)
          .watchPaymentHistory(
            entityType: key.entityType,
            entityId: key.entityId,
          );
    });

final allPaymentHistoryProvider = StreamProvider<List<PaymentHistoryEntry>>((
  ref,
) {
  return ref.watch(folioRepositoryProvider).watchPaymentHistory();
});

// --- Statements (Schema v2) ---

final latestStatementsByCardProvider = StreamProvider<Map<int, StatementEntry>>(
  (ref) {
    return ref.watch(folioRepositoryProvider).watchLatestStatementsByCard();
  },
);

final cardStatementsProvider = StreamProvider.family<List<StatementEntry>, int>(
  (ref, cardId) {
    return ref.watch(folioRepositoryProvider).watchStatementsForCard(cardId);
  },
);

final statementTransactionsProvider =
    StreamProvider.family<List<StatementTransactionEntry>, int>((
      ref,
      statementId,
    ) {
      return ref
          .watch(folioRepositoryProvider)
          .watchTransactionsForStatement(statementId);
    });

// --- Unified Card Transactions (Schema v4: Unbilled + Billed) ---

final unbilledTransactionsProvider = StreamProvider<List<CardTransactionEntry>>(
  (ref) {
    return ref.watch(folioRepositoryProvider).watchUnbilledTransactions();
  },
);

final cardTransactionsProvider =
    StreamProvider.family<List<CardTransactionEntry>, int>((ref, cardId) {
      return ref.watch(folioRepositoryProvider).watchCardTransactions(cardId);
    });

// --- Derived Cash-Flow Summary ---

final cashFlowSummaryProvider = Provider<CashFlowSummary>((ref) {
  final cards = ref.watch(creditCardsProvider).value ?? const [];
  final loans = ref.watch(loansProvider).value ?? const [];
  final banks = ref.watch(bankAccountsProvider).value ?? const [];

  return CashFlowSummary.compute(
    cards: cards.map(
      (c) => (
        totalDue: c.totalDue,
        paidAmount: c.paidAmount,
        isPaid: c.isPaidThisCycle,
      ),
    ),
    loans: loans.map(
      (l) => (
        emiAmount: l.emiAmount,
        isPaid: l.isPaidThisMonth,
        paidEmis: l.paidEmis,
        totalEmis: l.totalEmis,
      ),
    ),
    bankBalances: banks.map((b) => b.currentBalance),
  );
});

// --- Settings State (Riverpod 3.x Notifier) ---

class AppSettingsState {
  const AppSettingsState({
    this.themeMode = ThemeMode.dark,
    this.biometricEnabled = true,
    this.allowScreenshots = false,
    this.remindersEnabled = true,
    this.smsSyncEnabled = false,
    this.smsAutoScanOnOpen = false,
    this.smsAutoApplyUpdates = false,
    this.imapEnabled = false,
    this.imapHost = SettingsService.defaultImapHost,
    this.hasImapCredentials = false,
    this.imapEmailMasked,
    this.imapLastSyncAt,
    this.loaded = false,
  });

  final ThemeMode themeMode;
  final bool biometricEnabled;
  final bool allowScreenshots;
  final bool remindersEnabled;
  final bool smsSyncEnabled;
  final bool smsAutoScanOnOpen;
  final bool smsAutoApplyUpdates;
  final bool imapEnabled;
  final String imapHost;
  final bool hasImapCredentials;
  final String? imapEmailMasked;
  final DateTime? imapLastSyncAt;
  final bool loaded;

  AppSettingsState copyWith({
    ThemeMode? themeMode,
    bool? biometricEnabled,
    bool? allowScreenshots,
    bool? remindersEnabled,
    bool? smsSyncEnabled,
    bool? smsAutoScanOnOpen,
    bool? smsAutoApplyUpdates,
    bool? imapEnabled,
    String? imapHost,
    bool? hasImapCredentials,
    String? imapEmailMasked,
    DateTime? imapLastSyncAt,
    bool? loaded,
  }) {
    return AppSettingsState(
      themeMode: themeMode ?? this.themeMode,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      allowScreenshots: allowScreenshots ?? this.allowScreenshots,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      smsSyncEnabled: smsSyncEnabled ?? this.smsSyncEnabled,
      smsAutoScanOnOpen: smsAutoScanOnOpen ?? this.smsAutoScanOnOpen,
      smsAutoApplyUpdates: smsAutoApplyUpdates ?? this.smsAutoApplyUpdates,
      imapEnabled: imapEnabled ?? this.imapEnabled,
      imapHost: imapHost ?? this.imapHost,
      hasImapCredentials: hasImapCredentials ?? this.hasImapCredentials,
      imapEmailMasked: imapEmailMasked ?? this.imapEmailMasked,
      imapLastSyncAt: imapLastSyncAt ?? this.imapLastSyncAt,
      loaded: loaded ?? this.loaded,
    );
  }
}

class AppSettingsNotifier extends Notifier<AppSettingsState> {
  @override
  AppSettingsState build() {
    Future.microtask(_load);
    return const AppSettingsState();
  }

  static String? _maskEmail(String? email) {
    if (email == null || !email.contains('@')) return null;
    final parts = email.split('@');
    final local = parts.first;
    final shown = local.length <= 2 ? local : local.substring(0, 2);
    return '$shown\u2022\u2022\u2022@${parts.last}';
  }

  Future<void> _load() async {
    final settings = ref.read(settingsServiceProvider);
    final platform = ref.read(platformChannelProvider);
    final themeMode = await settings.readThemeMode();
    final biometricEnabled = await settings.readBiometricEnabled();
    final remindersEnabled = await settings.readRemindersEnabled();
    final allowScreenshots = await platform.getAllowScreenshots();
    final smsSyncEnabled = await settings.readSmsSyncEnabled();
    final smsAutoScanOnOpen = await settings.readSmsAutoScanOnOpen();
    final smsAutoApplyUpdates = await settings.readSmsAutoApplyUpdates();
    final imapEnabled = await settings.readImapEnabled();
    final imapHost = await settings.readImapHost();
    final imapEmail = await settings.readImapEmail();
    final imapPass = await settings.readImapAppPassword();
    final imapLastSyncAt = await settings.readImapLastSyncAt();
    state = AppSettingsState(
      themeMode: themeMode,
      biometricEnabled: biometricEnabled,
      allowScreenshots: allowScreenshots,
      remindersEnabled: remindersEnabled,
      smsSyncEnabled: smsSyncEnabled,
      smsAutoScanOnOpen: smsAutoScanOnOpen,
      smsAutoApplyUpdates: smsAutoApplyUpdates,
      imapEnabled: imapEnabled,
      imapHost: imapHost,
      hasImapCredentials: imapEmail != null && imapPass != null,
      imapEmailMasked: _maskEmail(imapEmail),
      imapLastSyncAt: imapLastSyncAt,
      loaded: true,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await ref.read(settingsServiceProvider).writeThemeMode(mode);
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    state = state.copyWith(biometricEnabled: enabled);
    await ref.read(settingsServiceProvider).writeBiometricEnabled(enabled);
  }

  Future<void> setAllowScreenshots(bool allow) async {
    final applied = await ref
        .read(platformChannelProvider)
        .setAllowScreenshots(allow);
    state = state.copyWith(allowScreenshots: applied);
  }

  Future<void> setRemindersEnabled(bool enabled) async {
    if (enabled) {
      await ref.read(notificationServiceProvider).requestPermission();
    }
    state = state.copyWith(remindersEnabled: enabled);
    await ref.read(settingsServiceProvider).writeRemindersEnabled(enabled);
    await ref.read(folioRepositoryProvider).syncReminders(enabled: enabled);
  }

  Future<void> setSmsSyncEnabled(bool enabled) async {
    state = state.copyWith(smsSyncEnabled: enabled);
    await ref.read(settingsServiceProvider).writeSmsSyncEnabled(enabled);
  }

  Future<void> setSmsAutoScanOnOpen(bool enabled) async {
    state = state.copyWith(smsAutoScanOnOpen: enabled);
    await ref.read(settingsServiceProvider).writeSmsAutoScanOnOpen(enabled);
  }

  Future<void> setSmsAutoApplyUpdates(bool enabled) async {
    state = state.copyWith(smsAutoApplyUpdates: enabled);
    await ref.read(settingsServiceProvider).writeSmsAutoApplyUpdates(enabled);
  }

  Future<void> setImapEnabled(bool enabled) async {
    state = state.copyWith(imapEnabled: enabled);
    await ref.read(settingsServiceProvider).writeImapEnabled(enabled);
  }

  Future<void> setImapHost(String host) async {
    final clean = host.trim().isEmpty
        ? SettingsService.defaultImapHost
        : host.trim();
    state = state.copyWith(imapHost: clean);
    await ref.read(settingsServiceProvider).writeImapHost(clean);
  }

  Future<void> setImapCredentials({
    required String email,
    required String appPassword,
  }) async {
    final settings = ref.read(settingsServiceProvider);
    await settings.writeImapEmail(email);
    await settings.writeImapAppPassword(appPassword);
    state = state.copyWith(
      hasImapCredentials:
          email.trim().isNotEmpty && appPassword.replaceAll(' ', '').isNotEmpty,
      imapEmailMasked: _maskEmail(email.trim()),
    );
  }

  Future<void> deleteImapCredentials() async {
    await ref.read(settingsServiceProvider).deleteImapCredentials();
    state = state.copyWith(
      imapEnabled: false,
      hasImapCredentials: false,
      imapEmailMasked: null,
    );
    await ref.read(settingsServiceProvider).writeImapEnabled(false);
  }

  Future<void> recordImapSync(DateTime dt) async {
    await ref.read(settingsServiceProvider).writeImapLastSyncAt(dt);
    state = state.copyWith(imapLastSyncAt: dt);
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsNotifier, AppSettingsState>(
      AppSettingsNotifier.new,
    );

// --- Pending In-Memory SMS Updates (Zero Raw SMS Storage) ---

class PendingSmsScanResult {
  const PendingSmsScanResult({
    required this.pendingCount,
    this.autoAppliedMessage,
  });

  final int pendingCount;
  final String? autoAppliedMessage;
}

class PendingSmsUpdatesState {
  const PendingSmsUpdatesState({
    this.updates = const [],
    this.latestDateMs = 0,
    this.latestId = 0,
    this.scanning = false,
  });

  final List<SmsParsedUpdate> updates;
  final int latestDateMs;
  final int latestId;
  final bool scanning;
}

class PendingSmsUpdatesNotifier extends Notifier<PendingSmsUpdatesState> {
  @override
  PendingSmsUpdatesState build() {
    Future.microtask(_restore);
    return const PendingSmsUpdatesState();
  }

  Future<void> _restore() async {
    if (!ref.mounted) return;
    final db = ref.read(appDatabaseProvider);
    final rows = await db.select(db.syncReviewItems).get();
    if (!ref.mounted || rows.isEmpty) return;
    await queueExternalUpdates(
      rows
          .map((r) => SmsParsedUpdate.fromReview(jsonDecode(r.payload)))
          .toList(),
    );
  }

  Future<void> _persist(List<SmsParsedUpdate> updates) async {
    final db = ref.read(appDatabaseProvider);
    if (updates.isEmpty) return;
    final entries = [
      for (final u in updates)
        ReviewEntry(
          digest: await SmsPaymentGuard.dedupeKeyForUpdate(u),
          payload: jsonEncode(u.toReview()),
        ),
    ];
    await db.batch(
      (b) => b.insertAllOnConflictUpdate(db.syncReviewItems, entries),
    );
  }

  Future<int> scanInbox() async {
    final result = await scanInboxWithResult(forceManual: true);
    return result.pendingCount;
  }

  Future<PendingSmsScanResult> scanInboxWithResult({
    bool forceManual = false,
  }) async {
    final settingsService = ref.read(settingsServiceProvider);
    final enabled = ref.read(appSettingsProvider).loaded
        ? ref.read(appSettingsProvider).smsSyncEnabled
        : await settingsService.readSmsSyncEnabled();
    if (!enabled) {
      return const PendingSmsScanResult(pendingCount: 0);
    }

    if (!forceManual) {
      final autoScan = ref.read(appSettingsProvider).loaded
          ? ref.read(appSettingsProvider).smsAutoScanOnOpen
          : await settingsService.readSmsAutoScanOnOpen();
      if (!autoScan) {
        return const PendingSmsScanResult(pendingCount: 0);
      }
    }

    final autoApply = ref.read(appSettingsProvider).loaded
        ? ref.read(appSettingsProvider).smsAutoApplyUpdates
        : await settingsService.readSmsAutoApplyUpdates();
    final reminders = ref.read(appSettingsProvider).loaded
        ? ref.read(appSettingsProvider).remindersEnabled
        : await settingsService.readRemindersEnabled();

    final platform = ref.read(platformChannelProvider);
    final hasPerm = await platform.hasSmsPermission();
    if (!hasPerm) return const PendingSmsScanResult(pendingCount: 0);

    if (state.scanning) {
      return PendingSmsScanResult(pendingCount: state.updates.length);
    }
    state = PendingSmsUpdatesState(
      updates: state.updates,
      latestDateMs: state.latestDateMs,
      latestId: state.latestId,
      scanning: true,
    );

    try {
      final repo = ref.read(folioRepositoryProvider);
      final scanStartedMs = DateTime.now().millisecondsSinceEpoch;
      final checkpoint = await repo.getSmsCheckpoint();
      final envelopes = <RawSmsEnvelope>[];
      var date = checkpoint.lastDateMs, id = checkpoint.lastId;
      for (var page = 0; page < 12; page++) {
        final batch = await platform.readInboxSmsSince(
          lastDateMs: date,
          lastId: id,
        );
        if (batch.isEmpty) break;
        final last = batch.last;
        if (last.dateMs < date || (last.dateMs == date && last.id <= id)) break;
        envelopes.addAll(batch);
        date = last.dateMs;
        id = last.id;
        if (batch.length < 250) break;
      }
      // Persist scan timestamp monotonically after every scan (manual or auto).
      await settingsService.writeLastSmsScanTimestamp(scanStartedMs);

      if (envelopes.isEmpty) {
        state = PendingSmsUpdatesState(
          updates: state.updates,
          latestDateMs: checkpoint.lastDateMs,
          latestId: checkpoint.lastId,
          scanning: false,
        );
        return PendingSmsScanResult(pendingCount: state.updates.length);
      }

      var maxDate = checkpoint.lastDateMs;
      var maxId = checkpoint.lastId;
      final parsed = <SmsParsedUpdate>[];

      for (final env in envelopes) {
        if (env.dateMs > maxDate || (env.dateMs == maxDate && env.id > maxId)) {
          maxDate = env.dateMs;
          maxId = env.id;
        }
        final u = BankSmsParser.parse(
          id: env.id,
          sender: env.sender,
          body: env.body,
          dateMs: env.dateMs,
        );
        if (u != null) parsed.add(u);
      }

      // Raw SMS bodies go out of scope immediately above and are never stored.
      if (parsed.isEmpty) {
        await repo.saveSmsCheckpoint(lastDateMs: maxDate, lastId: maxId);
        state = PendingSmsUpdatesState(
          updates: state.updates,
          latestDateMs: maxDate,
          latestId: maxId,
          scanning: false,
        );
        return PendingSmsScanResult(pendingCount: state.updates.length);
      }

      final db = ref.read(appDatabaseProvider);
      final cards = await db.select(db.creditCards).get();
      final banks = await db.select(db.bankAccounts).get();
      final processedStatuses = await repo.getProcessedSmsKeyStatuses();

      // Partition parsed alerts strictly:
      // - CC Payment confirmations are NEVER silently auto-applied even when
      //   Auto-Apply Updates is ON; only eligible payments queue for review.
      // - Pre-statement, pre-manual-edit, reverted/dismissed, or missing-last4
      //   payments are dropped immediately and never queued or applied.
      final autoEligible = <SmsParsedUpdate>[];
      final queuedPayments = <SmsParsedUpdate>[];
      final queuedNonPayments = <SmsParsedUpdate>[];

      for (final u in parsed) {
        if (u.type == SmsUpdateType.paymentConfirmation) {
          final key = await SmsPaymentGuard.dedupeKeyForUpdate(u);
          final eval = SmsPaymentGuard.evaluatePayment(
            update: u,
            dedupeKey: key,
            cards: cards,
            processedStatuses: processedStatuses,
          );
          if (eval.allowed) {
            queuedPayments.add(u);
          }
          continue;
        }
        if (u.type == SmsUpdateType.cardBillDue) {
          final matchedCard = BankBalanceEngine.matchCreditCard(
            cards,
            bankName: u.bankName,
            last4: u.last4,
            requireExactLast4: true,
          );
          final smsDate = DateTime.fromMillisecondsSinceEpoch(u.smsDateMs);
          if (matchedCard == null || u.last4 == null) continue;
          if (matchedCard.manualBillAnchorAt != null &&
              !smsDate.isAfter(matchedCard.manualBillAnchorAt!)) {
            continue;
          }
        }
        if (autoApply && u.type != SmsUpdateType.cardBillDue) {
          autoEligible.add(u);
        } else {
          queuedNonPayments.add(u);
        }
      }

      if (autoApply) {
        final applyResult = await SmsApplyService.applyUpdates(
          repo: repo,
          updates: autoEligible,
          cards: cards,
          banks: banks,
          remindersEnabled: reminders,
        );
        final mergedPending = await _dedupePending([
          ...state.updates,
          ...queuedNonPayments,
          ...queuedPayments,
        ]);
        await _persist(mergedPending);
        await repo.saveSmsCheckpoint(lastDateMs: maxDate, lastId: maxId);
        state = PendingSmsUpdatesState(
          updates: mergedPending,
          latestDateMs: maxDate,
          latestId: maxId,
          scanning: false,
        );
        return PendingSmsScanResult(
          pendingCount: mergedPending.length,
          autoAppliedMessage: applyResult.totalApplied > 0
              ? applyResult.toToastMessage()
              : null,
        );
      }

      final combined = await _dedupePending([
        ...state.updates,
        ...queuedNonPayments,
        ...queuedPayments,
      ]);
      await _persist(combined);
      await repo.saveSmsCheckpoint(lastDateMs: maxDate, lastId: maxId);
      state = PendingSmsUpdatesState(
        updates: combined,
        latestDateMs: maxDate,
        latestId: maxId,
        scanning: false,
      );
      return PendingSmsScanResult(pendingCount: combined.length);
    } catch (_) {
      state = PendingSmsUpdatesState(
        updates: state.updates,
        latestDateMs: state.latestDateMs,
        latestId: state.latestId,
        scanning: false,
      );
      return const PendingSmsScanResult(pendingCount: 0);
    }
  }

  static Future<List<SmsParsedUpdate>> _dedupePending(
    List<SmsParsedUpdate> updates,
  ) async {
    final seen = <String>{};
    final out = <SmsParsedUpdate>[];
    for (final u in updates) {
      final k = await SmsPaymentGuard.dedupeKeyForUpdate(u);
      if (seen.add(k)) out.add(u);
    }
    return out;
  }

  Future<void> queueExternalUpdates(List<SmsParsedUpdate> incoming) async {
    if (incoming.isEmpty) return;
    final repo = ref.read(folioRepositoryProvider);
    final db = ref.read(appDatabaseProvider);
    final cards = await db.select(db.creditCards).get();
    final processedStatuses = await repo.getProcessedSmsKeyStatuses();

    final filtered = <SmsParsedUpdate>[];
    for (final u in incoming) {
      if (u.type == SmsUpdateType.paymentConfirmation) {
        final key = await SmsPaymentGuard.dedupeKeyForUpdate(u);
        final eval = SmsPaymentGuard.evaluatePayment(
          update: u,
          dedupeKey: key,
          cards: cards,
          processedStatuses: processedStatuses,
        );
        if (!eval.allowed) continue;
      }
      filtered.add(u);
    }
    if (filtered.isEmpty) return;
    await _persist(filtered);
    final merged = await _dedupePending([...state.updates, ...filtered]);
    state = PendingSmsUpdatesState(
      updates: merged,
      latestDateMs: state.latestDateMs,
      latestId: state.latestId,
      scanning: false,
    );
  }

  Future<void> dismissAllAndAdvanceCheckpoint({
    bool persistDismissedKeys = true,
  }) async {
    final repo = ref.read(folioRepositoryProvider);
    if (persistDismissedKeys && state.updates.isNotEmpty) {
      final db = ref.read(appDatabaseProvider);
      final cards = await db.select(db.creditCards).get();
      for (final u in state.updates) {
        if (u.type == SmsUpdateType.paymentConfirmation) {
          final key = await SmsPaymentGuard.dedupeKeyForUpdate(u);
          final matchedCard = BankBalanceEngine.matchCreditCard(
            cards,
            bankName: u.bankName,
            last4: u.last4,
            requireExactLast4: true,
          );
          await repo.upsertProcessedSmsKey(
            dedupeKey: key,
            cardId: matchedCard?.id,
            status: 'dismissed',
            smsDateMs: u.smsDateMs,
          );
        }
      }
    }
    if (state.latestDateMs > 0 || state.latestId > 0) {
      await repo.saveSmsCheckpoint(
        lastDateMs: state.latestDateMs,
        lastId: state.latestId,
      );
    }
    final db = ref.read(appDatabaseProvider);
    await db.delete(db.syncReviewItems).go();
    state = const PendingSmsUpdatesState();
  }
}

final pendingSmsUpdatesProvider =
    NotifierProvider<PendingSmsUpdatesNotifier, PendingSmsUpdatesState>(
      PendingSmsUpdatesNotifier.new,
    );

// --- Selected Tab Index ---

class SelectedTabNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void setTab(int index) => state = index;
}

final selectedTabProvider = NotifierProvider<SelectedTabNotifier, int>(
  SelectedTabNotifier.new,
);

// --- Active Card Deck Filter & Selected Card ---

enum CardsFilterMode { totalDue, unbilledSpends, allAccounts }

class CardsFilterNotifier extends Notifier<CardsFilterMode> {
  @override
  CardsFilterMode build() => CardsFilterMode.totalDue;
  void setMode(CardsFilterMode mode) => state = mode;
}

final cardsFilterProvider =
    NotifierProvider<CardsFilterNotifier, CardsFilterMode>(
      CardsFilterNotifier.new,
    );

class SelectedCardIdNotifier extends Notifier<int?> {
  @override
  int? build() => null;
  void select(int? id) => state = id;
}

final selectedCardIdProvider = NotifierProvider<SelectedCardIdNotifier, int?>(
  SelectedCardIdNotifier.new,
);

// --- Wallet Cascade Stack Progress (0.0 focused -> 1.0 expanded) ---

class WalletCascadeProgressNotifier extends Notifier<double> {
  @override
  double build() => 0.0;
  void setProgress(double value) {
    final next = value.clamp(0.0, 1.0);
    if ((next - state).abs() > 0.005 || next == 0.0 || next == 1.0) {
      state = next;
    }
  }
}

final walletCascadeProgressProvider =
    NotifierProvider<WalletCascadeProgressNotifier, double>(
      WalletCascadeProgressNotifier.new,
    );
