import 'package:folio/features/cards/upi/upi_quick_pay_service.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/services/notification_service.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:folio/data/repositories/folio_repository.dart';
import 'package:folio/features/cards/domain/billing_cycle_utils.dart';

void main() {
  late AppDatabase db;
  late FolioRepository repo;
  final today = BillingCycleUtils.dayOnly(DateTime.now());
  final cycle = BillingCycleUtils.compute(
    statementDay: 20,
    dueDay: 7,
    now: today,
  );

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = FolioRepository(db: db, notifications: NotificationService());
  });
  tearDown(() => db.close());

  Future<int> addCard() => db
      .into(db.creditCards)
      .insert(
        CreditCardsCompanion.insert(
          bankName: 'HDFC',
          cardName: 'Synthetic',
          last4: '4821',
          statementDay: 20,
          dueDay: 7,
          totalDue: const Value(5000),
          minDue: const Value(250),
          activeStatementDate: Value(cycle.lastStatementDate),
          activeDueDate: Value(cycle.activeCycleDueDate),
          billSource: const Value('pdf'),
        ),
      );

  test('payment, bank debit and reversal are atomic and idempotent', () async {
    final id = await addCard();
    final bank = await db
        .into(db.bankAccounts)
        .insert(
          BankAccountsCompanion.insert(
            bankName: 'Synthetic',
            accountNickname: 'Test',
            last4: '0001',
            currentBalance: const Value(6000),
          ),
        );
    Future<double> balance() async =>
        (await db.select(db.bankAccounts).getSingle()).currentBalance;
    final card = (await repo.getCardById(id))!;
    Future<bool> record() => repo.recordPayment(
      card,
      amount: 4999.99,
      bankId: bank,
      remindersEnabled: false,
    );
    expect(await Future.wait([record(), record()]), [true, false]);
    expect(await balance(), 1000.01);
    expect((await repo.getCardById(id))!.isPaidThisCycle, isFalse);
    final row = await db.select(db.paymentHistory).getSingle();
    expect(row.bankTxId, isNotNull);
    expect(
      await repo.revertCardPayment(row.id, remindersEnabled: false),
      isTrue,
    );
    expect(
      await repo.revertCardPayment(row.id, remindersEnabled: false),
      isFalse,
    );
    expect(await balance(), 6000);
    expect((await repo.getCardById(id))!.paidAmount, 0);
    await expectLater(
      repo.recordPayment(
        card,
        amount: 100,
        bankId: 999,
        remindersEnabled: false,
      ),
      throwsStateError,
    );
    expect((await repo.getCardById(id))!.paidAmount, 0);
  });

  test('transfer, reconciliation, EMI undo and month boundary',()async{
    Future<int> bank(String tail)=>db.into(db.bankAccounts).insert(BankAccountsCompanion.insert(bankName:'Synthetic',accountNickname:'Test',last4:tail,currentBalance:const Value(100)));
    final a=await bank('0001'),b=await bank('0002');
    Future<double> balance()async=>(await db.select(db.bankAccounts).get()).first.currentBalance;
    await repo.transfer(a,b,20.35);
    expect(await balance(),79.65);
    await repo.updateBankBalance(a,90);
    expect(await balance(),90);
    final id=await repo.saveLoan(lenderName:'Test',loanName:'Test',loanType:'Personal',emiAmount:10.25,emiDay:31,
      totalEmis:3,paidEmis:0,linkedBankAccountId:a,isPaidThisMonth:false,skinId:'test',remindersEnabled:false);
    Future<LoanEntry> loan()async=>(await repo.watchLoans().first).single;
    expect((await loan()).id,id);
    for(final paid in [true,true,false,true]){
      await repo.toggleLoanPaid(await loan(),markPaid:paid,deduct:true,remindersEnabled:false);
      expect(await balance(),paid?79.75:90);
    }
    await repo.refreshLoanMonth(DateTime(today.year,today.month+1),remindersEnabled:false);
    expect((await loan()).isPaidThisMonth,false);
    expect((await loan()).paidEmis,1);
  });

  test('UPI encodes names and rejects invalid or fractional paise', () {
    Uri build(double amount, [String vpa = 'demo@test']) =>
        UpiQuickPayService.buildUpiUri(
          vpa: vpa,
          payeeName: 'Test & Bank',
          amount: amount,
          last4: '0001',
        );
    expect(build(1.01).queryParameters['pn'], 'Test & Bank');
    expect(build(1.01).toString(), contains('%20'));
    for (final a in [0.0, -1.0, double.nan, 1.001]) {
      expect(() => build(a), throwsArgumentError);
    }
    expect(() => build(1, 'bad'), throwsArgumentError);
  });
}
