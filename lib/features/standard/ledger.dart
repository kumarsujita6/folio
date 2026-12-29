import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../../data/db/app_database.dart';
import '../../data/repositories/folio_repository.dart';
import '../../core/utils/money.dart';
import '../sms/domain/discovery.dart';

typedef Entry = ({
  String key,
  String name,
  String category,
  String source,
  String account,
  int paise,
  DateTime at,
  String flow,
});
typedef CsvRow = ({DateTime date, String label, int amount});

class Ledger {
  Ledger(this.db);
  final AppDatabase db;
  // All amounts in this view are signed integer paise. A linked debit is a
  // settlement even if a late issuer receipt arrived in another page.
  static const sql = """
 WITH activity AS (
 SELECT 'card:'||t.id AS token, t.tx_date AS stamp, t.merchant AS label,
 c.bank_name||' '||c.last4 AS account,t.source AS origin,t.category AS category,
 CASE WHEN t.is_credit THEN t.amount ELSE -t.amount END AS value,
 CASE WHEN t.is_credit THEN CASE WHEN lower(t.merchant) LIKE '%payment%' THEN 'settlement' ELSE 'refund' END ELSE 'expense' END AS flow
 FROM card_transactions t JOIN credit_cards c ON c.id=t.card_id
 UNION ALL
 SELECT 'bank:'||b.id,b.tx_date,b.counterparty,a.account_nickname||' '||a.last4,b.source,b.payment_mode,
 CASE WHEN b.direction='debit' THEN -b.amount ELSE b.amount END,
 CASE WHEN b.transfer_tag IS NOT NULL OR b.payment_mode IN ('Adjustment','Card payment','Transfer','Reversal') OR EXISTS
 (SELECT 1 FROM payment_history p WHERE p.bank_tx_id=b.id AND p.entity_type='card' AND p.is_reverted=0) THEN 'settlement'
 WHEN b.direction='debit' THEN 'expense' WHEN lower(b.counterparty) LIKE '%refund%' THEN 'refund' ELSE 'income' END
 FROM bank_transactions b JOIN bank_accounts a ON b.account_id=a.id
 UNION ALL
 SELECT kind||':'||token, "at", payload, owner, kind, status, paise,
 CASE WHEN paise<0 THEN 'expense' WHEN lower(payload) LIKE '%refund%' THEN 'refund' ELSE 'income' END
 FROM standard_records WHERE kind IN ('cash','csv') AND status!='removed'
 ), ledger AS (
 SELECT a.token,stamp,coalesce(alias.payload,a.label) AS label,account,origin,
 CASE WHEN a.token LIKE 'card:%' AND r.payload IS NOT NULL THEN a.category ELSE coalesce(r.payload,rule.payload,a.category) END AS cat,
 a.value,flow FROM activity a
 LEFT JOIN standard_records r ON r.kind='category' AND r.token=a.token
 LEFT JOIN standard_records rule ON rule.kind='rule' AND rule.token=lower(trim(a.label)) AND rule.status='active'
 LEFT JOIN standard_records alias ON alias.kind='alias' AND alias.token=lower(trim(a.label)) AND alias.status='active'
 ), entries AS (
 SELECT l.token,stamp,label,account,origin,cat,l.value+coalesce(s.paise,0) AS value,flow FROM ledger l
 LEFT JOIN standard_records s ON s.kind='split' AND s.token=l.token
 UNION ALL
 SELECT l.token||'/split',stamp,label,account,origin,s.payload,-s.paise,flow FROM ledger l
 JOIN standard_records s ON s.kind='split' AND s.token=l.token)
 """;
  Future<List<Entry>> page({
    String term = '',
    DateTime? from,
    DateTime? to,
    int offset = 0,
    int limit = 80,
  }) async {
    final needle = term.trim().toLowerCase();
    final ref = await FolioRepository.fingerprint('INR settlement', needle);
    final sms = await FolioRepository.fingerprint(
      'INR settlement',
      await FolioRepository.fingerprint('sms', needle),
    );
    final rows = await db
        .customSelect(
          '''$sql SELECT * FROM entries WHERE stamp>=? AND stamp<? AND (
  instr(lower(label||' '||account||' '||origin||' '||cat||' '||flow||' '||date(stamp,'unixepoch','localtime')||' '||printf('%.2f',abs(value)/100.0)),?)>0 OR token IN (SELECT 'bank:'||id FROM bank_transactions WHERE reference_id IN (?,?)))
  ORDER BY stamp DESC,token LIMIT ? OFFSET ?''',
          variables: [
            Variable.withInt((from?.millisecondsSinceEpoch ?? 0) ~/ 1000),
            Variable.withInt(
              (to?.millisecondsSinceEpoch ?? 8640000000000000) ~/ 1000,
            ),
            Variable.withString(needle),
            Variable.withString(ref),
            Variable.withString(sms),
            Variable.withInt(limit),
            Variable.withInt(offset),
          ],
        )
        .get();
    return [
      for (final row in rows)
        (
          key: row.read<String>('token'),
          name: row.read<String>('label'),
          account: row.read<String>('account'),
          category: row.read<String>('cat'),
          source: row.read<String>('origin'),
          paise: row.read<int>('value'),
          at: DateTime.fromMillisecondsSinceEpoch(
            row.read<int>('stamp') * 1000,
          ),
          flow: row.read<String>('flow'),
        ),
    ];
  }

  Future<void> annotate(
    Entry entry,
    String kind,
    String label, {
    int? part,
  }) async {
    final value = safeParty(label);
    if (value == null ||
        entry.name.trim().isEmpty ||
        !{'rule', 'alias', 'split'}.contains(kind)) {
      throw const FormatException();
    }
    if (kind == 'split' &&
        (entry.flow != 'expense' ||
            part == null ||
            part <= 0 ||
            part >= -entry.paise ||
            entry.key.endsWith('/split'))) {
      throw const FormatException();
    }
    await db
        .into(db.standardRecords)
        .insertOnConflictUpdate(
          StandardRecordsCompanion.insert(
            kind: kind,
            token: kind == 'split'
                ? entry.key
                : entry.name.trim().toLowerCase(),
            at: DateTime.now(),
            payload: Value(value),
            paise: Value(part),
          ),
        );
  }

  Future<void> categorize(Entry e, String value, FolioRepository repo) =>
      db.transaction(() async {
        final clean = safeParty(value);
        if (clean == null) throw const FormatException();
        await db
            .into(db.standardRecords)
            .insertOnConflictUpdate(
              StandardRecordsCompanion.insert(
                kind: 'category',
                token: e.key,
                at: DateTime.now(),
                owner: Value(e.category),
                payload: Value(clean),
              ),
            );
        if (e.key.startsWith('card:')) {
          await repo.updateUnifiedTransactionCategory(
            int.parse(e.key.split(':').last),
            clean,
          );
        }
      });
  List<CsvRow> preview(
    List<List<String>> data,
    int date,
    int name,
    int amount,
  ) {
    if ({date, name, amount}.length != 3 || data.length < 2) {
      throw const FormatException();
    }
    final result = <CsvRow>[];
    for (final row in data.skip(1)) {
      if (row.length != data.first.length) throw const FormatException();
      final text = row[date].trim(), d = DateTime.parse(text);
      final label = safeParty(row[name]);
      final raw = row[amount].trim().replaceAll(',', '');
      if (d.toIso8601String().split('T').first != text ||
          label == null ||
          !RegExp(r'^[-+]?\d{1,10}(?:\.\d{1,2})?$').hasMatch(raw)) {
        throw const FormatException();
      }
      final n = Money.paise(double.parse(raw));
      if (n == 0) throw const FormatException();
      result.add((date: d, label: label, amount: n));
    }
    return result;
  }

  Future<int> import(List<CsvRow> rows) => db.transaction(() async {
    int n = 0;
    final occurrences = <String, int>{};
    for (final row in rows) {
      final text = '${row.date}|${row.label}|${row.amount}';
      final index = occurrences.update(text, (n) => n + 1, ifAbsent: () => 1);
      final key = await FolioRepository.fingerprint('csv', '$text|$index');
      final changed = await db.customUpdate(
        'INSERT OR IGNORE INTO standard_records(kind,token,owner,"at",paise,status,payload) VALUES (?,?,?,?,?,?,?)',
        variables: [
          Variable.withString('csv'),
          Variable.withString(key),
          Variable.withString('Imported'),
          Variable.withDateTime(row.date),
          Variable.withInt(row.amount),
          Variable.withString('Uncategorised'),
          Variable.withString(row.label),
        ],
        updates: {db.standardRecords},
      );
      n += changed;
    }
    return n;
  });
}

class Question {
  const Question(this.term, this.from, this.to);
  final String term;
  final DateTime from, to;
  static Question? parse(String text, DateTime now) {
    final q = text.toLowerCase().trim();
    final month = DateTime(
      now.year,
      now.month - (q.contains('last month') ? 1 : 0),
    );
    final term = q.contains('food')
        ? 'food'
        : q.contains('salary')
        ? 'salary'
        : q.contains('fee')
        ? 'fee'
        : q.contains('subscription')
        ? 'subscription'
        : RegExp(
            r'(?:spent|spend|spending) (?:at|on) ([a-z &]+?)(?: last month| this month|\?|$)',
          ).firstMatch(q)?.group(1);
    return term == null
        ? null
        : Question(term, month, DateTime(month.year, month.month + 1));
  }
}

class Breakdown {
  Breakdown(List<Entry> rows) {
    for (final e in rows) {
      switch (e.flow) {
        case 'income':
          income += e.paise;
        case 'expense':
          gross -= e.paise;
          merchants.update(
            e.name,
            (v) => v - e.paise,
            ifAbsent: () => -e.paise,
          );
          categories.update(
            e.category,
            (v) => v - e.paise,
            ifAbsent: () => -e.paise,
          );
        case 'refund':
          refunds += e.paise;
      }
    }
  }
  int income = 0, gross = 0, refunds = 0;
  int get net => gross - refunds;
  double? get savings => income == 0 ? null : (income - net) / income;
  final merchants = <String, int>{}, categories = <String, int>{};
}

String quoteCell(String value) {
  final clean = value
      .replaceAll(RegExp(r'[\r\n\t]'), ' ')
      .replaceAll('"', '""');
  return '"${RegExp(r'^\s*[=+\-@]').hasMatch(clean) ? "'" : ""}$clean"';
}

List<List<String>> readCsv(String text) {
  final rows = <List<String>>[];
  var row = <String>[], quoted = false;
  final value = StringBuffer();
  if (text.length > 5000000) throw const FormatException();
  for (int i = 0; i < text.length; i++) {
    final c = text[i];
    if (c == '"') {
      if (quoted && i + 1 < text.length && text[i + 1] == '"') {
        value.write('"');
        i++;
      } else {
        quoted = !quoted;
      }
    } else if (!quoted && (c == ',' || c == '\n')) {
      row.add(value.toString().trim());
      value.clear();
      if (c == '\n') {
        if (row.length > 1 || row.first.isNotEmpty) rows.add(row);
        row = [];
      }
    } else {
      value.write(c);
    }
  }
  if (quoted) throw const FormatException();
  if (row.isNotEmpty || value.isNotEmpty) {
    row.add(value.toString().trim());
    rows.add(row);
  }
  return rows;
}

({int months, int interest, int emi, int reducedEmi, int savings}) simulate(
  int principal,
  double annual,
  int tenure,
  int prepayment,
  int after,
  int fees,
) {
  if (principal <= 0 ||
      annual < 0 ||
      annual > 100 ||
      tenure < 1 ||
      tenure > 600 ||
      after < 0 ||
      after >= tenure ||
      prepayment < 0 ||
      fees < 0) {
    throw const FormatException();
  }
  final rate = annual / 1200;
  int payment(int p, int n) => rate == 0
      ? (p / n).ceil()
      : (p * rate / (1 - math.pow(1 + rate, -n))).ceil();
  final emi = payment(principal, tenure);
  var left = principal,
      interest = 0,
      months = 0,
      reduced = emi,
      base = principal,
      normal = 0;
  for (int m = 0; m < tenure; m++) {
    final cost = (base * rate).round();
    normal += cost;
    base = math.max(0, base + cost - emi);
    if (m == after) {
      if (prepayment > left) throw const FormatException();
      left -= prepayment;
      reduced = payment(left, tenure - m);
    }
    if (left == 0) continue;
    final charge = (left * rate).round();
    interest += charge;
    left = math.max(0, left + charge - emi);
    months++;
  }
  return (
    months: months,
    interest: interest,
    emi: emi,
    reducedEmi: reduced,
    savings: normal - interest - fees,
  );
}
