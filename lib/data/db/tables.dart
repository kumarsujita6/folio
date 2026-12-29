import 'package:drift/drift.dart';

/// Credit cards table -- strictly stores last 4 digits only.
/// Never stores full card numbers, CVVs, PINs, or expiry dates.
///
/// `pdfPassword` (schema v2), `billPayVpa`, `preferredUpiPackage` (schema v3),
/// and live `availableLimit` / `cashLimit` / `limitUpdatedAt` (schema v4) live
/// exclusively inside the SQLCipher AES-256 encrypted vault.
@DataClassName('CreditCardEntry')
class CreditCards extends Table {
  IntColumn get fundingBankId => integer().nullable().references(
    BankAccounts,
    #id,
    onDelete: KeyAction.setNull,
  )();
  @override
  String get tableName => 'credit_cards';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get bankName => text().withLength(min: 1, max: 80)();
  TextColumn get cardName => text().withLength(min: 1, max: 80)();
  TextColumn get network => text().withDefault(const Constant('Visa'))();
  TextColumn get last4 => text().withLength(min: 4, max: 4)();
  IntColumn get creditLimit =>
      integer().withDefault(const Constant(0)).map(const PaiseConverter())();
  IntColumn get availableLimit =>
      integer().nullable().map(const PaiseConverter())();
  IntColumn get cashLimit => integer().nullable().map(const PaiseConverter())();
  DateTimeColumn get limitUpdatedAt => dateTime().nullable()();
  IntColumn get statementDay => integer()();
  IntColumn get dueDay => integer()();
  IntColumn get totalDue =>
      integer().withDefault(const Constant(0)).map(const PaiseConverter())();
  IntColumn get minDue =>
      integer().withDefault(const Constant(0)).map(const PaiseConverter())();
  IntColumn get paidAmount =>
      integer().withDefault(const Constant(0)).map(const PaiseConverter())();
  BoolColumn get isPaidThisCycle =>
      boolean().withDefault(const Constant(false))();
  TextColumn get skinId =>
      text().withDefault(const Constant('midnight_cyber'))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get pdfPassword => text().nullable()();
  TextColumn get billPayVpa => text().nullable()();
  TextColumn get preferredUpiPackage => text().nullable()();
  DateTimeColumn get activeStatementDate => dateTime().nullable()();
  DateTimeColumn get activeDueDate => dateTime().nullable()();
  TextColumn get billSource => text().withDefault(
    const Constant('none'),
  )(); // 'pdf' | 'sms' | 'manual' | 'none'
  DateTimeColumn get lastPaidCycleDate => dateTime().nullable()();
  DateTimeColumn get manualBillAnchorAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Bank accounts table -- strictly stores last 4 digits only.
@DataClassName('BankAccountEntry')
class BankAccounts extends Table {
  BoolColumn get balanceKnown => boolean().nullable()();
  @override
  String get tableName => 'bank_accounts';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get bankName => text().withLength(min: 1, max: 80)();
  TextColumn get accountNickname => text().withLength(min: 1, max: 80)();
  TextColumn get accountType => text().withDefault(const Constant('Savings'))();
  TextColumn get last4 => text().withLength(min: 4, max: 4)();
  IntColumn get currentBalance =>
      integer().withDefault(const Constant(0)).map(const PaiseConverter())();
  DateTimeColumn get balanceUpdatedAt =>
      dateTime().withDefault(currentDateAndTime)();
  TextColumn get lastBalanceSource => text().withDefault(
    const Constant('manual'),
  )(); // 'manual' | 'sms_snapshot' | 'sms_delta' | 'imap'
  TextColumn get skinId =>
      text().withDefault(const Constant('oceanic_slate'))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Auditable per-account bank transaction ledger (schema v6) preventing
/// double-counting across SMS snapshots, deltas, IMAP alerts, and manual edits.
@DataClassName('BankTransactionEntry')
class BankTransactions extends Table {
  @override
  String get tableName => 'bank_transactions';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get accountId =>
      integer().references(BankAccounts, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get txDate => dateTime()();
  IntColumn get amount => integer().map(const PaiseConverter())();
  TextColumn get direction => text()(); // 'debit' | 'credit'
  TextColumn get counterparty => text().withDefault(const Constant(''))();
  TextColumn get paymentMode => text().withDefault(
    const Constant('OTHER'),
  )(); // 'UPI' | 'IMPS' | 'NEFT' | 'ATM' | 'CARD' | 'OTHER'
  TextColumn get referenceId => text().nullable()();
  IntColumn get balanceAfter =>
      integer().nullable().map(const PaiseConverter())();
  TextColumn get source =>
      text().withDefault(const Constant('sms'))(); // 'sms' | 'manual' | 'imap'
  TextColumn get transferTag =>
      text().nullable()(); // 'Transfer' | 'CC Bill Settlement'
  TextColumn get dedupeKey => text().unique()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Loans and EMIs table with optional foreign key to [BankAccounts].
@DataClassName('LoanEntry')
class Loans extends Table {
  DateTimeColumn get firstTrackedMonth => dateTime().nullable()();
  @override
  String get tableName => 'loans';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get lenderName => text().withLength(min: 1, max: 80)();
  TextColumn get loanName => text().withLength(min: 1, max: 80)();
  TextColumn get loanType => text().withDefault(const Constant('Personal'))();
  IntColumn get emiAmount =>
      integer().withDefault(const Constant(0)).map(const PaiseConverter())();
  IntColumn get emiDay => integer()();
  IntColumn get totalEmis => integer()();
  IntColumn get paidEmis => integer().withDefault(const Constant(0))();
  IntColumn get linkedBankAccountId => integer().nullable().references(
    BankAccounts,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get paidMonth => integer().nullable()();
  BoolColumn get isPaidThisMonth =>
      boolean().withDefault(const Constant(false))();
  TextColumn get skinId =>
      text().withDefault(const Constant('brushed_obsidian'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Local payment history ledger for credit cards and loans/EMIs.
@DataClassName('PaymentHistoryEntry')
class PaymentHistory extends Table {
  TextColumn get referenceHash => text().nullable()();
  BoolColumn get ownsDebit => boolean().nullable()();
  @override
  String get tableName => 'payment_history';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text()(); // 'card' or 'loan'
  IntColumn get entityId => integer()();
  IntColumn get amount => integer().map(const PaiseConverter())();
  DateTimeColumn get paidAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get sourceSmsKey => text().nullable()();
  DateTimeColumn get cycleAt => dateTime().nullable()();
  IntColumn get bankTxId => integer().nullable().references(
    BankTransactions,
    #id,
    onDelete: KeyAction.setNull,
  )();
  BoolColumn get isReverted => boolean().withDefault(const Constant(false))();
}

/// Parsed credit card statement headers (schema v2, extended summary fields v4).
/// Raw PDFs are never stored.
@DataClassName('StatementEntry')
class Statements extends Table {
  @override
  String get tableName => 'statements';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get cardId =>
      integer().references(CreditCards, #id, onDelete: KeyAction.cascade)();
  TextColumn get fingerprint => text().nullable()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  TextColumn get billingMonth => text().withLength(min: 7, max: 7)(); // YYYY-MM
  DateTimeColumn get statementDate => dateTime()();
  DateTimeColumn get dueDate => dateTime()();
  DateTimeColumn get billingPeriodStart => dateTime().nullable()();
  DateTimeColumn get billingPeriodEnd => dateTime().nullable()();
  IntColumn get totalDue =>
      integer().withDefault(const Constant(0)).map(const PaiseConverter())();
  IntColumn get minDue =>
      integer().withDefault(const Constant(0)).map(const PaiseConverter())();
  IntColumn get totalSpend =>
      integer().withDefault(const Constant(0)).map(const PaiseConverter())();
  IntColumn get totalCredits =>
      integer().withDefault(const Constant(0)).map(const PaiseConverter())();
  IntColumn get totalFees =>
      integer().withDefault(const Constant(0)).map(const PaiseConverter())();
  IntColumn get previousDues =>
      integer().nullable().map(const PaiseConverter())();
  IntColumn get paymentsCredits =>
      integer().nullable().map(const PaiseConverter())();
  IntColumn get purchasesDebit =>
      integer().nullable().map(const PaiseConverter())();
  IntColumn get financeCharges =>
      integer().nullable().map(const PaiseConverter())();
  IntColumn get availableCreditLimit =>
      integer().nullable().map(const PaiseConverter())();
  IntColumn get availableCashLimit =>
      integer().nullable().map(const PaiseConverter())();
  IntColumn get rewardPoints => integer().nullable()();
  DateTimeColumn get parsedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Parsed line-item transactions belonging to a [Statements] record (schema v2).
@DataClassName('StatementTransactionEntry')
class StatementTransactions extends Table {
  IntColumn get ledgerId => integer().nullable()();
  @override
  String get tableName => 'statement_transactions';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get statementId =>
      integer().references(Statements, #id, onDelete: KeyAction.cascade)();
  IntColumn get cardId =>
      integer().references(CreditCards, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get txDate => dateTime()();
  TextColumn get merchant => text().withLength(min: 1, max: 200)();
  IntColumn get amount => integer().map(const PaiseConverter())();
  BoolColumn get isCredit => boolean().withDefault(const Constant(false))();
  TextColumn get category => text().withDefault(const Constant('Other'))();
  BoolColumn get isFlaggedFee => boolean().withDefault(const Constant(false))();
  TextColumn get flagReason => text().withDefault(const Constant(''))();
}

/// Unified credit card ledger supporting both Unbilled (`statementId == null`)
/// and Billed (`statementId != null`) transactions across SMS, IMAP, PDF &
/// manual quick-log entries (schema v4).
@DataClassName('CardTransactionEntry')
class CardTransactions extends Table {
  @override
  String get tableName => 'card_transactions';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get cardId =>
      integer().references(CreditCards, #id, onDelete: KeyAction.cascade)();
  IntColumn get statementId => integer().nullable().references(
    Statements,
    #id,
    onDelete: KeyAction.setNull,
  )();
  DateTimeColumn get txDate => dateTime()();
  TextColumn get merchant => text().withLength(min: 1, max: 200)();
  IntColumn get amount => integer().map(const PaiseConverter())();
  BoolColumn get isCredit => boolean().withDefault(const Constant(false))();
  TextColumn get category => text().withDefault(const Constant('Other'))();
  TextColumn get source => text().withDefault(
    const Constant('manual'),
  )(); // 'sms' | 'imap' | 'pdf' | 'manual'
  BoolColumn get isFlaggedFee => boolean().withDefault(const Constant(false))();
  TextColumn get flagReason => text().withDefault(const Constant(''))();
  TextColumn get eventKey => text().nullable()();
  BoolColumn get isEmiInstallment =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Incremental checkpoint for on-device SMS sync (schema v3).
/// Stores ONLY `(lastSmsDateMs, lastSmsId)` -- NEVER raw SMS message bodies.
@DataClassName('SmsSyncCheckpointEntry')
class SmsSyncCheckpoints extends Table {
  @override
  String get tableName => 'sms_sync_checkpoints';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get lastSmsDateMs => integer().withDefault(const Constant(0))();
  IntColumn get lastSmsId => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Persistent ledger of processed/reverted/dismissed SMS payment hashes
/// (schema v7). Stores deterministic SHA-256 hex keys only -- NEVER raw SMS text.
@DataClassName('ProcessedSmsKeyEntry')
class ProcessedSmsKeys extends Table {
  @override
  String get tableName => 'processed_sms_keys';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get dedupeKey => text().unique()();
  IntColumn get cardId => integer().nullable().references(
    CreditCards,
    #id,
    onDelete: KeyAction.cascade,
  )();
  DateTimeColumn get cycleDate => dateTime().nullable()();
  TextColumn get status => text()(); // 'applied' | 'reverted' | 'dismissed'
  IntColumn get smsDateMs => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Scope is the SHA-256 digest of the mailbox identity and UIDVALIDITY.
@DataClassName('ProcessedImapUidEntry')
class ProcessedImapUids extends Table {
  @override
  String get tableName => 'processed_imap_uids';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get scopeHash => text().withLength(min: 64, max: 64)();
  IntColumn get uid => integer()();
  TextColumn get status => text()(); // 'imported' | 'dismissed'
  DateTimeColumn get processedAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {scopeHash, uid},
  ];
}

/// One issuer closing balance per cycle. Previous totals are never added
/// to a subsequent closing balance (it may already carry them forward).
@DataClassName('BillingEntry')
class CardBillingCycles extends Table {
  IntColumn get cardId =>
      integer().references(CreditCards, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get statementDate => dateTime()();
  DateTimeColumn get dueDate => dateTime()();
  IntColumn get billedPaise => integer()();
  IntColumn get minimumPaise => integer()();
  TextColumn get source => text()();
  BoolColumn get needsReview => boolean().withDefault(const Constant(false))();
  @override
  Set<Column> get primaryKey => {cardId, statementDate};
}

/// Only parsed structured fields, never SMS or MIME bodies.
@DataClassName('ReviewEntry')
class SyncReviewItems extends Table {
  TextColumn get digest => text()();
  TextColumn get payload => text()();
  @override
  Set<Column> get primaryKey => {digest};
}

/// SQL stores integer paise. Existing form and backup APIs accept rupees.
class PaiseConverter extends TypeConverter<double, int> {
  const PaiseConverter();
  @override
  double fromSql(int value) => value / 100;
  @override
  int toSql(double value) {
    if (!value.isFinite || value.abs() > 9000000000000) {
      throw const FormatException('Invalid money amount');
    }
    // Decimal ties round away from zero, including binary representations of 1.005.
    return (double.parse((value * 100).toStringAsFixed(6))).round();
  }
}

@DataClassName('StandardRow')
class StandardRecords extends Table {
  TextColumn get kind => text()();
  TextColumn get token => text()();
  TextColumn get owner => text().withDefault(const Constant(''))();
  DateTimeColumn get at => dateTime()();
  IntColumn get paise => integer().nullable()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  TextColumn get payload => text().withDefault(const Constant('{}'))();
  @override
  Set<Column> get primaryKey => {kind, token};
}
