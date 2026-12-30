import 'dart:convert';
import 'package:drift/drift.dart';
import '../../data/db/app_database.dart';
import '../banks/domain/bank_balance_engine.dart';
import '../sms/domain/sms_payment_guard.dart';
import '../sms/parser/sms_models.dart';

class ReviewTools {
  const ReviewTools(this.db);
  final AppDatabase db;
  Stream<List<StandardRow>> suggestions() =>
      (db.select(db.standardRecords)..where((r)=>r.kind.equals('hint4') &
        r.status.equals('review'))..orderBy([(r)=>OrderingTerm.desc(r.at)])).watch();

  /// The caller must show a preview. This action never changes the bank balance.
  /// An alert is a single occurrence. Recurrence needs separate confirmation.
  Future<void> accept(StandardRow row,DateTime date,int amount,int? account,{String? category}) =>
    db.transaction(() async {
      if (row.kind != 'hint4' ||
          row.status != 'review' ||
          amount <= 0 ||
          amount > 900000000000000 ||
          !canPlan(row)) {
        throw const FormatException();
      }
      final label=category??row.owner;
      if(!categories.contains(label))throw const FormatException();
      if(account!=null) {
        await (db.select(db.bankAccounts)..where((b)=>b.id.equals(account))).getSingle();
      }
      final changed=await (db.update(db.standardRecords)..where((r)=>
          r.kind.equals('hint4') & r.token.equals(row.token) & r.status.equals('review') &
          r.payload.equals(row.payload) & r.owner.equals(row.owner)))
          .write(const StandardRecordsCompanion(status:Value('accepted')));
      if(changed!=1) throw StateError('Alert changed');
      final at=DateTime(date.year,date.month,date.day);
      final duplicate=await (db.select(db.standardRecords)..where((r)=>
          r.kind.equals('recurring') & r.at.equals(at) &
          r.paise.equals(amount) & r.payload.equals(label) & r.status.equals('active'))).get();
      if(duplicate.isNotEmpty) throw StateError('Possible duplicate');
      await db.into(db.standardRecords).insert(StandardRecordsCompanion.insert(
        kind:'recurring',token:'hint-${row.token}',owner:Value(account?.toString()??''),
        at:at,paise:Value(amount),payload:Value(label)));
    });

  bool canPlan(StandardRow row) => const {'Electricity','Telecom','Subscription',
      'Insurance','Household','Investment'}.contains(row.owner) &&
      jsonDecode(row.payload)['reason']=='Expected payment';

  static const categories=['Electricity','Telecom','Insurance','Investment','Subscription','Household'];

  Stream<List<StandardRow>> rules() => (db.select(db.standardRecords)
      ..where((r)=>r.kind.equals('billerRule4'))).watch();
  Future<void> remember(StandardRow row,String category) async {
    if(!canPlan(row) || !categories.contains(category))throw const FormatException();
    final scope=jsonDecode(row.payload)['scope'] as String;
    if(!RegExp(r'^[a-zA-Z0-9_-]{43}=$').hasMatch(scope))throw const FormatException();
    await db.into(db.standardRecords).insertOnConflictUpdate(StandardRecordsCompanion.insert(
      kind:'billerRule4',token:scope,at:DateTime.now(),owner:Value(row.owner),payload:Value(category)));
  }
  Future<void> forget(StandardRow rule) async {
    await (db.delete(db.standardRecords)..where((r)=>r.kind.equals('billerRule4') &
      r.token.equals(rule.token))).go();
  }

  Future<void> hide(StandardRow row) async {
    await (db.update(db.standardRecords)..where((r)=>r.kind.equals('hint4') &
        r.token.equals(row.token) & r.status.equals('review'))).write(
          StandardRecordsCompanion(status:const Value('ignored'),payload:const Value('{}'),
            owner:const Value(''),paise:const Value(null),at:Value(DateTime.fromMillisecondsSinceEpoch(0))));
  }

  /// Some v3 batches removed unchecked records without storing user intent.
  /// Never infer intent. Suppressed keys must never be re-queued.
  Future<List<StandardRow>> repairPreview() async {
    final keys = (await db.select(db.processedSmsKeys).get()).map((r)=>r.dedupeKey).toSet();
    keys.addAll((await db.select(db.syncReviewItems).get()).map((r)=>r.digest));
    keys.addAll((await db.select(db.paymentHistory).get()).map((r)=>r.sourceSmsKey).whereType<String>());
    final rows = await (db.select(db.standardRecords)..where((r)=>
        r.kind.equals('evidence') & r.status.equals('review'))).get();
    final result=<StandardRow>[];
    for(final r in rows) {
      if(keys.contains(r.token)) continue;
      try {
        final u=SmsParsedUpdate.fromReview(jsonDecode(r.payload));
        // Only bills are safe to recover here. Transactions require ledger comparison.
        if (u.type != SmsUpdateType.cardBillDue ||
            u.source != 'sms' ||
            u.dueDate == null ||
            u.amount <= 0 ||
            u.last4?.length != 4 ||
            await SmsPaymentGuard.dedupeKeyForUpdate(u) != r.token) {
          continue;
        }
        final cards=await (db.select(db.creditCards)..where((c)=>c.last4.equals(u.last4!))).get();
        if(cards.length!=1) continue;
        final c=cards.single;
        if(!BankBalanceEngine.banksCompatible(c.bankName,u.bankName))continue;
        if(c.manualBillAnchorAt!=null && !r.at.isAfter(c.manualBillAnchorAt!)) continue;
        if(c.activeDueDate!=null && !u.dueDate!.isAfter(c.activeDueDate!) && c.billSource!='none') continue;
        result.add(r);
      } catch (_) {
        // Skip invalid legacy rows. Never log their payload.
        continue;
      }
    }
    return result;
  }
  Future<int> restoreForReview(Set<String> explicitlySelected) =>
      db.transaction(() async {
        var n=0;
        for(final r in await repairPreview()) {
          if(!explicitlySelected.contains(r.token)) continue;
          await db.into(db.syncReviewItems).insert(ReviewEntry(digest:r.token,payload:r.payload));
          n++;
        }
        return n;
      });
}
