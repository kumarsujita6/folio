import 'package:drift/drift.dart';

/// Credit cards table — strictly stores last 4 digits only.
/// Never stores full card numbers, CVVs, PINs, or expiry dates.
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
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Bank accounts table — strictly stores last 4 digits only.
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
