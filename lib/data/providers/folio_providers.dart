import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/backup_crypto_service.dart';
import '../../core/services/biometric_lock_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/platform_channel_service.dart';
import '../../core/services/settings_service.dart';
import '../../core/utils/cash_flow_utils.dart';
import '../db/app_database.dart';
import '../repositories/folio_repository.dart';

/// Overridden in `main.dart` after opening the SQLCipher encrypted vault.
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

typedef HistoryKey = ({String entityType, int entityId});

final paymentHistoryProvider =
    StreamProvider.family<List<PaymentHistoryEntry>, HistoryKey>((ref, key) {
  return ref
      .watch(folioRepositoryProvider)
      .watchPaymentHistory(entityType: key.entityType, entityId: key.entityId);
});

final allPaymentHistoryProvider =
    StreamProvider<List<PaymentHistoryEntry>>((ref) {
  return ref.watch(folioRepositoryProvider).watchPaymentHistory();
});

// --- Statements (Schema v2) ---

final latestStatementsByCardProvider =
    StreamProvider<Map<int, StatementEntry>>((ref) {
  return ref.watch(folioRepositoryProvider).watchLatestStatementsByCard();
});

final cardStatementsProvider =
    StreamProvider.family<List<StatementEntry>, int>((ref, cardId) {
  return ref.watch(folioRepositoryProvider).watchStatementsForCard(cardId);
});

final statementTransactionsProvider =
    StreamProvider.family<List<StatementTransactionEntry>, int>(
  (ref, statementId) {
    return ref
        .watch(folioRepositoryProvider)
        .watchTransactionsForStatement(statementId);
  },
);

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
    this.loaded = false,
  });

  final ThemeMode themeMode;
  final bool biometricEnabled;
  final bool allowScreenshots;
  final bool remindersEnabled;
  final bool loaded;

  AppSettingsState copyWith({
    ThemeMode? themeMode,
    bool? biometricEnabled,
    bool? allowScreenshots,
    bool? remindersEnabled,
    bool? loaded,
  }) {
    return AppSettingsState(
      themeMode: themeMode ?? this.themeMode,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      allowScreenshots: allowScreenshots ?? this.allowScreenshots,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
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

  Future<void> _load() async {
    final settings = ref.read(settingsServiceProvider);
    final platform = ref.read(platformChannelProvider);
    final themeMode = await settings.readThemeMode();
    final biometricEnabled = await settings.readBiometricEnabled();
    final remindersEnabled = await settings.readRemindersEnabled();
    final allowScreenshots = await platform.getAllowScreenshots();
    state = AppSettingsState(
      themeMode: themeMode,
      biometricEnabled: biometricEnabled,
      allowScreenshots: allowScreenshots,
      remindersEnabled: remindersEnabled,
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
    final applied =
        await ref.read(platformChannelProvider).setAllowScreenshots(allow);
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
}

final appSettingsProvider =
    NotifierProvider<AppSettingsNotifier, AppSettingsState>(
  AppSettingsNotifier.new,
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

enum CardsFilterMode { totalDue, allAccounts }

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

final selectedCardIdProvider =
    NotifierProvider<SelectedCardIdNotifier, int?>(
  SelectedCardIdNotifier.new,
);
