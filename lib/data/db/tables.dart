import 'package:drift/drift.dart';

/// Credit cards table -- strictly stores last 4 digits only.
/// Never stores full card numbers, CVVs, PINs, or expiry dates.
///
/// `pdfPassword` (schema v2), `billPayVpa`, and `preferredUpiPackage` (schema v3)
/// live exclusively inside the SQLCipher AES-256 encrypted vault.
@DataClassName('CreditCardEntry')
class CreditCards extends Table {
  @override
  String get tableName => 'credit_cards';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get bankName => text().withLength(min: 1, max: 80)();
  TextColumn get cardName => text().withLength(min: 1, max: 80)();
  TextColumn get network => text().withDefault(const Constant('Visa'))();
  TextColumn get last4 => text().withLength(min: 4, max: 4)();
  RealColumn get creditLimit => real().withDefault(const Constant(0))();
  IntColumn get statementDay => integer()();
  IntColumn get dueDay => integer()();
  RealColumn get totalDue => real().withDefault(const Constant(0))();
  RealColumn get minDue => real().withDefault(const Constant(0))();
  RealColumn get paidAmount => real().withDefault(const Constant(0))();
  BoolColumn get isPaidThisCycle =>
      boolean().withDefault(const Constant(false))();
  TextColumn get skinId =>
      text().withDefault(const Constant('midnight_cyber'))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get pdfPassword => text().nullable()();
  TextColumn get billPayVpa => text().nullable()();
  TextColumn get preferredUpiPackage => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Bank accounts table -- strictly stores last 4 digits only.
@DataClassName('BankAccountEntry')
class BankAccounts extends Table {
  @override
  String get tableName => 'bank_accounts';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get bankName => text().withLength(min: 1, max: 80)();
  TextColumn get accountNickname => text().withLength(min: 1, max: 80)();
  TextColumn get accountType =>
      text().withDefault(const Constant('Savings'))();
  TextColumn get last4 => text().withLength(min: 4, max: 4)();
  RealColumn get currentBalance => real().withDefault(const Constant(0))();
  TextColumn get skinId =>
      text().withDefault(const Constant('oceanic_slate'))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Loans and EMIs table with optional foreign key to [BankAccounts].
@DataClassName('LoanEntry')
class Loans extends Table {
  @override
  String get tableName => 'loans';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get lenderName => text().withLength(min: 1, max: 80)();
  TextColumn get loanName => text().withLength(min: 1, max: 80)();
  TextColumn get loanType => text().withDefault(const Constant('Personal'))();
  RealColumn get emiAmount => real().withDefault(const Constant(0))();
  IntColumn get emiDay => integer()();
  IntColumn get totalEmis => integer()();
  IntColumn get paidEmis => integer().withDefault(const Constant(0))();
  IntColumn get linkedBankAccountId => integer()
      .nullable()
      .references(BankAccounts, #id, onDelete: KeyAction.setNull)();
  BoolColumn get isPaidThisMonth =>
      boolean().withDefault(const Constant(false))();
  TextColumn get skinId =>
      text().withDefault(const Constant('brushed_obsidian'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Local payment history ledger for credit cards and loans/EMIs.
@DataClassName('PaymentHistoryEntry')
class PaymentHistory extends Table {
  @override
  String get tableName => 'payment_history';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text()(); // 'card' or 'loan'
  IntColumn get entityId => integer()();
  RealColumn get amount => real()();
  DateTimeColumn get paidAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get note => text().withDefault(const Constant(''))();
}

/// Parsed credit card statement headers (schema v2). Raw PDFs are never stored.
@DataClassName('StatementEntry')
class Statements extends Table {
  @override
  String get tableName => 'statements';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get cardId =>
      integer().references(CreditCards, #id, onDelete: KeyAction.cascade)();
  TextColumn get billingMonth => text().withLength(min: 7, max: 7)(); // YYYY-MM
  DateTimeColumn get statementDate => dateTime()();
  DateTimeColumn get dueDate => dateTime()();
  RealColumn get totalDue => real().withDefault(const Constant(0))();
  RealColumn get minDue => real().withDefault(const Constant(0))();
  RealColumn get totalSpend => real().withDefault(const Constant(0))();
  RealColumn get totalCredits => real().withDefault(const Constant(0))();
  RealColumn get totalFees => real().withDefault(const Constant(0))();
  DateTimeColumn get parsedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Parsed line-item transactions belonging to a [Statements] record (schema v2).
@DataClassName('StatementTransactionEntry')
class StatementTransactions extends Table {
  @override
  String get tableName => 'statement_transactions';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get statementId =>
      integer().references(Statements, #id, onDelete: KeyAction.cascade)();
  IntColumn get cardId =>
      integer().references(CreditCards, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get txDate => dateTime()();
  TextColumn get merchant => text().withLength(min: 1, max: 200)();
  RealColumn get amount => real()();
  BoolColumn get isCredit => boolean().withDefault(const Constant(false))();
  TextColumn get category => text().withDefault(const Constant('Other'))();
  BoolColumn get isFlaggedFee => boolean().withDefault(const Constant(false))();
  TextColumn get flagReason => text().withDefault(const Constant(''))();
}

/// Optional encrypted chat history for the BYOK Gemini AI assistant (schema v3).
@DataClassName('AiMessageEntry')
class AiMessages extends Table {
  @override
  String get tableName => 'ai_messages';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get role => text()(); // 'user' or 'model'
  TextColumn get content => text()();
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
