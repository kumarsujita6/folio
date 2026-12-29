import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:folio/data/db/app_database.dart';
import 'package:folio/features/standard/ledger.dart';
import 'package:folio/features/insights/portfolio.dart';

void main() {
  test('50k synthetic ledger, full read versus indexed six month read', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final id = await db
        .into(db.creditCards)
        .insert(
          CreditCardsCompanion.insert(
            bankName: 'Test',
            cardName: 'Synthetic',
            last4: '0001',
            statementDay: 12,
            dueDay: 1,
          ),
        );
    final cards = await db.select(db.creditCards).get();
    final rss = ProcessInfo.currentRss;
    final sw = Stopwatch()..start();
    await db.customStatement(
      """WITH RECURSIVE cnt(n) AS (SELECT 1 UNION ALL SELECT n+1 FROM cnt WHERE n<50000)
 INSERT INTO card_transactions(card_id,tx_date,merchant,amount,is_credit,category,source,created_at)
 SELECT $id,1893456000-n*3600,'Test '||(n%50),10000+n%250,0,'Food','manual',1893456000 FROM cnt""",
    );
    final write = sw.elapsedMilliseconds;
    final now = DateTime(2030, 1);
    int? check;
    for (final indexed in [false, true]) {
      sw.reset();
      final q = db.select(db.cardTransactions);
      if (indexed) {
        q.where((t) => t.txDate.isBiggerOrEqualValue(DateTime(2029, 8)));
      }
      final data = await q.get();
      final p = Portfolio(today: now, cards: cards, rows: data);
      final elapsed = sw.elapsedMilliseconds;
      check ??= p.categories['Food'];
      expect(p.categories['Food'], check);
      stdout.writeln(
        'indexed=$indexed rows=${data.length} read+portfolio=$elapsed ms RSS=${ProcessInfo.currentRss}',
      );
    }
    sw.reset();
    for (int i = 0; i < 5; i++) {
      expect((await Ledger(db).page(offset: i * 80)).length, 80);
    }
    stdout.writeln(
      '${Platform.operatingSystem} ${Platform.version} baseline RSS $rss insert $write ms, five activity pages ${sw.elapsedMilliseconds} ms peak RSS ${ProcessInfo.maxRss}',
    );
  });
}
