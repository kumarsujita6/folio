import 'package:drift/drift.dart';

import '../../core/utils/money.dart';
import '../db/app_database.dart';

/// A bank's confirmed baseline is distinct from its most recent projected date.
/// Ties at the snapshot belong to that snapshot. Later debits are all applied.
class BalanceProjection {
  const BalanceProjection(this.db);
  final AppDatabase db;
  Future<BankAccountEntry> refresh(BankAccountEntry bank) async {
    final id = bank.id;
    final saved =
        await (db.select(db.standardRecords)
              ..where((r) => r.kind.equals('baseline') & r.token.equals('$id')))
            .getSingleOrNull();
    var at = saved?.at ?? bank.balanceUpdatedAt;
    int? value =
        saved?.paise ??
        (bank.balanceKnown == false ? null : Money.paise(bank.currentBalance));
    var source = saved?.owner ?? bank.lastBalanceSource;
    if (bank.lastBalanceSource == 'manual' && bank.balanceKnown != false) {
      at = bank.balanceUpdatedAt;
      value = Money.paise(bank.currentBalance);
      source = 'manual';
    }
    final snap =
        await (db.select(db.bankTransactions)
              ..where(
                (t) =>
                    t.accountId.equals(id) &
                    t.balanceAfter.isNotNull() &
                    t.source.equals('manual').not() &
                    t.txDate.isBiggerOrEqualValue(at),
              )
              ..orderBy([
                (t) => OrderingTerm.desc(t.txDate),
                (t) => OrderingTerm.desc(t.dedupeKey),
              ])
              ..limit(1))
            .getSingleOrNull();
    if (snap != null &&
        (value == null || snap.txDate.isAfter(at) || source != 'manual')) {
      at = snap.txDate;
      value = Money.paise(snap.balanceAfter!);
      source = 'sms_snapshot';
    }
    if (value == null) return bank;
    await db
        .into(db.standardRecords)
        .insertOnConflictUpdate(
          StandardRecordsCompanion.insert(
            kind: 'baseline',
            token: '$id',
            owner: Value(source),
            at: at,
            paise: Value(value),
          ),
        );
    final rows = await db
        .customSelect(
          """SELECT COALESCE(SUM(CASE WHEN direction='credit' THEN amount ELSE -amount END),0) AS delta, MAX(tx_date) AS newest
   FROM bank_transactions WHERE account_id=? AND tx_date>? AND source!='manual' AND balance_after IS NULL""",
          variables: [Variable.withInt(id), Variable.withDateTime(at)],
        )
        .getSingle();
    final newest = rows.readNullable<int>('newest');
    final result = bank.copyWith(
      currentBalance: (value + rows.read<int>('delta')) / 100,
      balanceKnown: const Value(true),
      lastBalanceSource: newest == null ? source : 'sms_delta',
      balanceUpdatedAt: newest == null
          ? at
          : DateTime.fromMillisecondsSinceEpoch(newest * 1000),
      updatedAt: DateTime.now(),
    );
    await db.update(db.bankAccounts).replace(result);
    return result;
  }
}
