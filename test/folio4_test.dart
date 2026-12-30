import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/services/notification_service.dart';
import 'package:folio/core/services/platform_channel_service.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:folio/data/repositories/folio_repository.dart';
import 'package:folio/features/insights/portfolio.dart';
import 'package:folio/features/sms/domain/discovery.dart';
import 'package:folio/features/sms/parser/sms_models.dart';
import 'package:folio/features/sms/parser/sms_parser.dart';
import 'package:folio/features/v4/alert_rules.dart';
import 'package:folio/features/v4/obligations.dart';
import 'package:folio/features/v4/review_tools.dart';
import 'package:folio/features/v4/signals.dart';

void main() {
  final dec = DateTime(2026,12,30), jan = DateTime(2027,1,10);
  SmsParsedUpdate? parse(String body,{String sender='VM-HDFCBK-S'}) =>
    BankSmsParser.parse(id:1,sender:sender,body:body,dateMs:dec.millisecondsSinceEpoch);
  RawSmsEnvelope raw(String body,{String sender='VM-HDFCBK-S'})=>
      RawSmsEnvelope(id:1,dateMs:dec.millisecondsSinceEpoch,sender:sender,body:body);
  for (final body in [
    'HDFC Credit Card XX0001 bill due on 10 Jan 2027. Total due Rs 12,400.',
    'HDFC Credit Card XX0001. Bill date 28 Dec 2026. Total amount due Rs.12,400. Due on 10 Jan 2027.',
    'HDFC credit card bill for card ending 0001. Total due Rs 12400. Due 10 Jan 2027.',
    'HDFC Bill payment of Rs. 12,400 for credit card XX0001 is due on 10 Jan 2027.',
    'HDFC Credit Card XX0001. Total due Rs 12,400 pending. Due on 10 Jan 2027.',
    'HDFC Credit Card XX0001. Total due Rs 12400 by 10 Jan.',
    'HDFC Credit Card XX0001. Total due Rs 12,400 will be debited on 10 Jan 2027.',
    'HDFC Credit Card XX0001. Total due Rs 12400 by 10Jan.',
    'HDFC Credit Card XX0001. Total due Rs 12400 by 2027-01-10.',
    'HDFC Credit Card XX0001. Min due Rs 620. TAD INR 12,400 by 10 Jan 2027.',
  ]) {
    test('bill with explicit date $body',()async{
      final page=await classifyPage([raw(body)]);
      final e=page.updates.single;
      expect(e.type,SmsUpdateType.cardBillDue);
      expect(e.amount,12400);
      expect(e.last4,'0001');
      expect(e.dueDate,jan);
    });
  }
  for(final phrase in ['not received','not yet received','has not been received',
      'failed','initiated','pending','reversed','will be credited','unsuccessful']){
    test('no payment for $phrase',(){
      final u=parse('Payment of Rs 12,400 $phrase towards HDFC Credit Card XX0001.');
      expect(u?.type,isNot(SmsUpdateType.paymentConfirmation));
      expect(u?.type,isNot(SmsUpdateType.bankCredit));
    });
  }
  test('payment receipt with fingerprint and preserved source type',()async{
    final page=await classifyPage([raw(
      'Payment of Rs 6000 received towards HDFC Credit Card XX0001 Ref DEMO000042')]);
    final u=page.updates.single;
    expect(u.type,SmsUpdateType.paymentConfirmation);
    expect(u.strongReference,isTrue);
    expect(jsonEncode(u.toReview()),isNot(contains('DEMO000042')));
    expect(SmsParsedUpdate.fromReview(u.toReview()).amount,6000);
  });
  test('weak references stay weak after fingerprinting',()async{
    final u=(await parsePage([raw('Payment of Rs 6000 received towards HDFC Credit Card XX0001 Ref 123456')])).single;
    expect(u.strongReference,isFalse);
  });
  test('minimum is never the total and limits do not count',()async{
    final page=await classifyPage([raw('HDFC Credit Card XX0001. Min due Rs 620. Avl limit Rs 50000.')]);
    expect(page.updates,isEmpty);
    expect(page.suggestions.single.amount,isNull);
  });
  test('payment link does not hide statement',(){
    final e=parse('HDFC Credit Card XX0001. Total due Rs 12,400. Click here to pay.');
    expect(e?.amount,12400);
    expect(e?.dueDate,isNull);
  });
  test('invalid input and ambiguous dates',(){
    expect(AlertRules.due('due 31 Feb 2027',dec),isNull);
    expect(AlertRules.due('due 10 Jan or by 11 Jan',dec),isNull);
    expect(AlertRules.total('TAD Rs 400. Total due Rs 300.'),isNull);
    expect(AlertRules.paise('1,24,500.07'),12450007);
    expect(AlertRules.paise('1.001'),isNull);
    expect(AlertRules.paise('10,20'),isNull);
  });
  test('IOB and equal debit plus balance',(){
    final u=parse('IOB A/c XX0002 debited Rs 3941 for NACH EMI Ref DEMO000042.',sender:'VM-IOBBNK');
    expect(u?.bankName,'IOB');
    expect(u?.paymentMode,'EMI');
    expect(u?.amount,3941);
    final v=parse('A/c XX0002 debited Rs 500. Avl Bal Rs 500.');
    expect(v?.hasTransaction,isTrue);
    expect(v?.amount,500);
    expect(v?.availableBalance,500);
  });
  test('upcoming debit creates evidence only',()async{
    final page=await classifyPage([raw('Upcoming EMI Rs 3941 will be debited on 5 Jan 2027.')]);
    expect(page.updates,isEmpty);
    expect(page.suggestions.single.amount,394100);
    expect(page.suggestions.single.dueAt,DateTime(2027,1,5));
  });
  test('ignore private and numeric senders and OTPs',()async{
    final page=await classifyPage([raw('TPSODL bill of Rs 980 due on 06 Jan. OTP 000000'),
       raw('Credit card XX0001 Total due Rs 400',sender:'0000000000')]);
    expect(page.updates,isEmpty);
    expect(page.suggestions,isEmpty);
  });
  final b=ObligationV4('b','demo',jan,1240000,minimum:62000);
  final paid=Posting('p','b',dec,500000,Proof.confirmed,debitId:'d');
  final debit=Posting('d','b',dec,500000,Proof.debit,debitId:'d');
  final reverse=Posting('r','b',jan,500000,Proof.reversed,reverses:'p');
  test('partial payment, minimum and replay',(){
    for(final events in [[debit,paid,paid],[paid,debit]]) {
      final s=projectBills([b],events,jan)['b']!;
      expect(s.remaining,740000);
      expect(s.minimumMet,isTrue);
      expect(s.phase,Phase.partial);
      expect(s.pending,isFalse);
    }
    final m=projectBills([b],[Posting('m','b',dec,62000,Proof.confirmed)],jan)['b']!;
    expect(m.minimumMet,isTrue);
    expect(m.remaining,1178000);
  });
  test('unconfirmed debit never closes a bill',(){
    final s=projectBills([b],[debit],jan);
    expect(s['b']!.pending,isTrue);
    expect(s['b']!.paid,0);
    expect(payable([b],s),isNull);
  });
  test('reversal order and duplicate replay',(){
    expect(projectBills([b],[reverse,paid,reverse],jan)['b']!.remaining,1240000);
    expect(projectBills([b],[reverse],jan)['b']!.phase,Phase.review);
    expect(()=>projectBills([b],[paid,Posting('q','b',dec,500000,Proof.confirmed,debitId:'d')],jan),throwsStateError);
  });
  test('overpayment held separately',(){
    final s=projectBills([b],[Posting('p','b',dec,1250000,Proof.confirmed)],jan)['b']!;
    expect(s.credit,10000);
    expect(s.remaining,0);
  });
  test('carry forward excludes the included balance',(){
    final list=[ObligationV4('old','demo',dec,200000),ObligationV4('new','demo',jan,800000,replaces:'old')];
    final states=projectBills(list,[],jan);
    expect(payable(list,states),800000);
    expect(states['old']!.phase,Phase.overdue);
  });
  test('same amount and day with two different IDs',(){
    final two=[for(final k in ['one','two'])Posting(k,'b',dec,100000,Proof.confirmed,debitId:k)];
    expect(projectBills([b],two,jan)['b']!.paid,200000);
  });
  test('month ends and leap year',(){
    final rule=RepeatRule('rent',DateTime(2028,1,31),1);
    expect(rule.between(DateTime(2028),DateTime(2028,3,31)).map((x)=>x.due.day),[31,29,31]);
    expect(missingStatement([for(final m in [9,10,11])DateTime(2026,m,22)],dec),DateTime.utc(2026,12,22));
    expect(missingStatement([dec],jan),isNull);
  });
  test('reference matches across month only within approved window',(){
    CandidateV4 item(String id,DateTime at,String ref)=>
      (id:id,issuer:'demo',funding:'account',amount:10000,at:at,reference:ref,used:false);
    final d=item('d',DateTime(2026,12,31),'R');
    LinkAction check(bool enabled,List<CandidateV4> options)=>matchDebit(
      receipt:item('r',DateTime(2027,1,1),'R'),debits:options,now:jan,permitted:enabled,
      verified:true,from:dec,through:jan).action;
    expect(check(true,[d]),LinkAction.automatic);
    expect(check(false,[d]),LinkAction.suggest);
    expect(check(true,[d,d]),LinkAction.suggest);
    expect(check(true,[item('other',d.at,'Y')]),LinkAction.suggest);
  });
  test('nearby PDF and SMS entries are suggestions, never mutations',(){
    final data=[for(final source in ['sms','pdf'])
      (key:source,name:'Demo Shop',category:'General',source:source,
       account:'Synthetic',paise:-200,at:dec,flow:'expense')];
    expect(signals(data).single.kind,'Check statement overlap');
    expect(data.length,2);
  });
  test('actual inbox to plan, encrypted fields allowlist, replay, local rule removal',()async{
    final db=AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo=FolioRepository(db:db,notifications:NotificationService());
    final service=Discovery(db,repo);
    final tools=ReviewTools(db);
    const body='TPSODL electricity bill of Rs 980 due on 06 Jan 2027. DEMO_PRIVATE';
    final m=raw(body,sender:'VM-TPSODL');
    Future<void> run()async{
      await service.scan(since:0,restart:true,allowed:()async=>true,
        read:({required int lastDateMs,required int lastId})async=>lastId==0?[m]:<RawSmsEnvelope>[]);
    }
    await run();
    await run();
    final hint=(await tools.suggestions().first).single;
    expect(hint.paise,98000);
    expect(jsonEncode(await repo.exportSnapshot()),isNot(contains('DEMO_PRIVATE')));
    await tools.remember(hint,'Electricity');
    await tools.forget((await tools.rules().first).single);
    expect(await tools.rules().first,isEmpty);
    await tools.accept(hint,DateTime(2027,1,6),98000,null);
    await run();
    expect(await tools.suggestions().first,isEmpty);
    expect(await db.select(db.bankTransactions).get(),isEmpty);
    final plans=await db.select(db.standardRecords).get();
    expect(Portfolio(today:dec,plans:plans).due,98000);
    expect(()=>tools.accept(hint,DateTime(2027,1,6),98000,null),throwsStateError);
  });
}
