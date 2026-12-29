import 'package:flutter_test/flutter_test.dart';
import 'package:folio/features/standard/ledger.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:drift/native.dart';

void main() {
  test(
    '14 CSV replay, quoted fields, formula protection and offline questions',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final l = Ledger(db);
      final lines = readCsv(
        'Date,Merchant,Amount\n2030-11-01,"Synthetic, Cafe",-900.25\n2030-11-03,Refund,200',
      );
      expect(lines.last.last, '200');
      expect(lines[1][1], 'Synthetic, Cafe');
      expect(quoteCell(' =1+1'), contains("'"));
      final rows = l.preview(lines, 0, 1, 2);
      expect(await l.import(rows), 2);
      expect(await l.import(rows), 0);
      final q = Question.parse(
        'food spending last month',
        DateTime(2030, 12, 29),
      )!;
      expect(q.from, DateTime(2030, 11));
      expect(q.to, DateTime(2030, 12));
      expect(q.term, 'food');
      expect(Question.parse('buy shares', DateTime(2030)), isNull);
      expect((await l.page()).length, 2);
      final row = (await l.page()).last;
      await l.annotate(row, 'rule', 'Food');
      await l.annotate(row, 'split', 'Home', part: 10000);
      final stats = Breakdown(await l.page());
      expect(stats.categories['Home'], 10000);
      expect(stats.categories['Food'], 80025);
      expect(stats.net, 70025);
      expect(simulate(1200000, 0, 12, 200000, 0, 0).months, 10);
      expect(simulate(1200000, 0, 12, 200000, 0, 0).emi, 100000);
    },
  );
}
