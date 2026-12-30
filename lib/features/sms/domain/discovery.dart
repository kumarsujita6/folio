import '../../v4/obligations.dart';
import '../../v4/alert_rules.dart';
import 'dart:convert';
import 'dart:isolate';

import 'package:drift/drift.dart';

import '../../../core/services/platform_channel_service.dart';
import '../../../core/utils/money.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/folio_repository.dart';
import '../../banks/domain/bank_balance_engine.dart';
import '../parser/sms_models.dart';
import '../parser/sms_parser.dart';
import 'sms_apply_service.dart';
import 'sms_payment_guard.dart';

typedef PageReader = Future<List<RawSmsEnvelope>> Function({
  required int lastDateMs,
  required int lastId,
});
typedef ScanStats = ({int scanned, int identified, bool complete});

String? safeParty(String? value) {
  if (value == null) return null;
  final s = value
      .replaceAll(
        RegExp(
          r'\S+@\S+|\b(?:pin|otp|cvv|password|expiry)\b.*|\d(?:[\s-]*\d){3,}',
          caseSensitive: false,
        ),
        '',
      )
      .replaceAll(RegExp(r'[^A-Za-z .&-]'), ' ')
      .trim();
  return s.isEmpty || s.length > 48 ? null : s;
}

typedef BillSuggestion = ({
  String key,
  String scope,
  String category,
  DateTime seen,
  DateTime? dueAt,
  int? amount,
  int? minDue,
  String reason,
});
typedef ParsedPage = ({List<SmsParsedUpdate> updates, List<BillSuggestion> suggestions});

Future<ParsedPage> classifyPage(List<RawSmsEnvelope> page) async {
  final out = <SmsParsedUpdate>[];
  final hints = <BillSuggestion>[];
  for (final e in page) {
    if (!AlertRules.allowedSender(e.sender)) continue;
    final body = e.body.replaceAll(RegExp(r'\s+'), ' ');
    if (AlertRules.sensitive.hasMatch(body)) continue;
    final u = BankSmsParser.parse(id: e.id, sender: e.sender, body: body, dateMs: e.dateMs);
    if (u == null) {
      final seen = DateTime.fromMillisecondsSinceEpoch(e.dateMs);
      final hint = AlertRules.suggestion(e.sender, body, seen);
      if (hint != null) {
        final key = await FolioRepository.fingerprint('hint-v4', '${e.id}|${e.dateMs}|${hint.category}');
        final canonical=e.sender.toUpperCase().replaceFirst(RegExp(r'^[A-Z]{2}-'),'')
          .replaceFirst(RegExp(r'-[A-Z]$'),'');
        final scope=await FolioRepository.fingerprint('biller-v4','$canonical|${hint.category}');
        hints.add((
          key: key,
          scope: scope,
          category: hint.category,
          amount: hint.amount,
          minDue: hint.minDue,
          seen: seen,
          dueAt: hint.dueAt,
          reason: hint.reason,
        ));
      }
      continue;
    }
    final header=e.sender.toUpperCase().replaceFirst(RegExp(r'^[A-Z]{2}-'),'')
        .replaceFirst(RegExp(r'-[A-Z]$'),'');
    const issuers={'HDFCBK':'HDFC','HDFCCC':'HDFC','SBICRD':'SBI','ICICIC':'ICICI',
        'AXISCC':'Axis','KOTAKB':'Kotak','BOBCRD':'BOB'};
    final data = u.toReview()
      ..['autoBill4']=u.type==SmsUpdateType.cardBillDue &&
        issuers[header]==u.bankName && AlertRules.explicitTotal.allMatches(body).length==1 &&
        RegExp(r'\b(?:statement|stmt)\s+(?:is\s+)?generated\b',caseSensitive:false).hasMatch(body) &&
        !RegExp(r'pending|reversal|debited|click|https?://|paid|payment of|reminder|offer|failed|overdue|outstanding|minimum paid',caseSensitive:false).hasMatch(body)
      ..['merchant'] = safeParty(u.merchant)
      ..['counterparty'] = safeParty(u.counterparty);
    if (u.referenceId != null) {
      data['strongRef'] = AlertRules.reliableReference(u.referenceId);
      data['ref'] = await FolioRepository.fingerprint('sms', u.referenceId!);
    }
    if (RegExp(r'debit card', caseSensitive: false).hasMatch(body) &&
        !RegExp(
          r'\b(?:a/c|acct|account)\b',
          caseSensitive: false,
        ).hasMatch(body)) {
      data['last4'] = null;
      data['account'] = null;
    }
    out.add(SmsParsedUpdate.fromReview(data));
  }
  return (updates:out, suggestions:hints);
}

Future<List<SmsParsedUpdate>> parsePage(List<RawSmsEnvelope> page) async =>
    (await classifyPage(page)).updates;

Future<ParsedPage> _parseOffThread(List<RawSmsEnvelope> rows) =>
    Isolate.run(() => classifyPage(rows));

class Discovery {
  Discovery(this.db, this.repo);
  final AppDatabase db;
  final FolioRepository repo;
  static String instrument(SmsParsedUpdate u) => switch (u.type) {
    SmsUpdateType.cardBillDue ||
    SmsUpdateType.cardSpend ||
    SmsUpdateType.paymentConfirmation => 'Card',
    SmsUpdateType.loanEmiDue => 'Loan',
    _ => 'Bank',
  };
  static String group(SmsParsedUpdate u) =>
      '${instrument(u)}|${u.bankName}|${instrument(u) == "Card" ? u.last4 ?? "" : u.matchTail ?? ""}';

  Future<ScanStats> scan({
    required PageReader read,
    required Future<bool> Function() allowed,
    required int since,
    String scope = 'history',
    bool restart = false,
    bool auto = false,
    bool reminders = false,
    void Function(int, int)? progress,
    int? maxPages,
    bool repeatWindow = false,
  }) async {
    final cursor =
        await (db.select(db.standardRecords)
              ..where((r) => r.kind.equals('cursor') & r.token.equals(scope)))
            .getSingleOrNull();
    final pos = cursor == null || restart
        ? <String, dynamic>{}
        : jsonDecode(cursor.payload) as Map<String, dynamic>;
    int date = pos['date'] ?? since,
        id = pos['id'] ?? 0,
        scanned = 0,
        identified = 0,
        pages = 0;
    while (await allowed() && (maxPages == null || pages < maxPages)) {
      final page = await read(lastDateMs: date, lastId: id);
      if (page.isEmpty) {
        // Resume a partial catch-up across jobs, then start the next signal
        // with an overlapping lookback for late inbox writes.
        if (repeatWindow && await allowed()) {
          await (db.delete(db.standardRecords)
                ..where((r) => r.kind.equals('cursor') & r.token.equals(scope)))
              .go();
        }
        return (scanned: scanned, identified: identified, complete: true);
      }
      if (page.last.dateMs < date ||
          (page.last.dateMs == date && page.last.id <= id)) {
        throw StateError('Inbox cursor stopped');
      }
      final parsed = await _parseOffThread(page);
      if (!await allowed()) break;
      date = page.last.dateMs;
      id = page.last.id;
      await db.transaction(() async {
        for (final h in parsed.suggestions) {
          final rule=await (db.select(db.standardRecords)..where((r)=>
            r.kind.equals('billerRule4') & r.token.equals(h.scope) & r.status.equals('active'))).getSingleOrNull();
          await db.into(db.standardRecords).insert(StandardRecordsCompanion.insert(
            kind: 'hint4', token: h.key, owner: Value(h.category), at: h.seen,
            paise: Value(h.amount), status: const Value('review'),
            payload: Value(jsonEncode({
              'due': h.dueAt?.millisecondsSinceEpoch,
              'reason': h.reason,
              'scope': h.scope,
              'suggested': rule?.payload,
              if (h.minDue != null) 'minPaise': h.minDue,
            })),
          ), mode: InsertMode.insertOrIgnore);
        }
        await ingest(parsed.updates, auto: auto, reminders: reminders);
        if (!await allowed()) throw StateError('Scan paused');
        await db
            .into(db.standardRecords)
            .insertOnConflictUpdate(
              StandardRecordsCompanion.insert(
                kind: 'cursor',
                token: scope,
                at: DateTime.now(),
                payload: Value(jsonEncode({'date': date, 'id': id})),
              ),
            );
      });
      scanned += page.length;
      identified += parsed.updates.length + parsed.suggestions.length;
      pages++;
      progress?.call(scanned, identified);
    }
    return (scanned: scanned, identified: identified, complete: false);
  }

  /// Stores strictly non-sensitive scan freshness counts (zero bodies/senders).
  Future<void> recordScanMeta({
    required String scope,
    required ScanStats stats,
    required int rangeDays,
    String? failureCode,
  }) async {
    final unresolved = (await db.customSelect(
      "SELECT (SELECT COUNT(*) FROM sync_review_items) + (SELECT COUNT(*) FROM standard_records WHERE kind='hint4' AND status='review') AS n",
    ).getSingle()).read<int>('n');
    await db.into(db.standardRecords).insertOnConflictUpdate(
      StandardRecordsCompanion.insert(
        kind: 'scanMeta4',
        token: scope,
        at: DateTime.now(),
        paise: Value(stats.scanned),
        status: Value(
          failureCode != null
              ? 'failed'
              : stats.complete
                  ? 'complete'
                  : 'partial',
        ),
        payload: Value(jsonEncode({
          'rangeDays': rangeDays,
          'identified': stats.identified,
          'ignored': (stats.scanned - stats.identified).clamp(0, stats.scanned),
          'unresolved': unresolved,
          'failure': failureCode,
        })),
      ),
    );
  }

  Future<Map<String, dynamic>?> lastScanMeta(String scope) async {
    final row = await (db.select(db.standardRecords)
          ..where((r) => r.kind.equals('scanMeta4') & r.token.equals(scope)))
        .getSingleOrNull();
    if (row == null) return null;
    final data = Map<String, dynamic>.from(jsonDecode(row.payload) as Map);
    return {
      ...data,
      'at': row.at.millisecondsSinceEpoch,
      'scanned': row.paise ?? 0,
      'status': row.status,
    };
  }

  Future<void> ingest(
    List<SmsParsedUpdate> items, {
    required bool auto,
    required bool reminders,
    bool confirmed = false,
  }) async {
    if (items.isEmpty) return;
    final cards = await db.select(db.creditCards).get(),
        banks = await db.select(db.bankAccounts).get();
    final posted = <SmsParsedUpdate>[];
    final statuses = await repo.getProcessedSmsKeyStatuses();
    final allowBills=auto && await billAutomation();
    for (final u in items) {
      final key = await SmsPaymentGuard.dedupeKeyForUpdate(u);
      final owner = group(u),
          type = instrument(u),
          tail = owner.split('|').last;
      final existing =
          await (db.select(db.standardRecords)
                ..where((r) => r.kind.equals('evidence') & r.token.equals(key)))
              .getSingleOrNull();
      if (existing != null && existing.status != 'unmatched') continue;
      final exact =
          tail.length == 4 &&
          (type == 'Bank'
              ? banks
                        .where(
                          (b) =>
                              b.last4 == tail &&
                              BankBalanceEngine.banksCompatible(
                                b.bankName,
                                u.bankName,
                              ),
                        )
                        .length ==
                    1
              : type == 'Card' &&
                    cards
                            .where(
                              (c) =>
                                  c.last4 == tail &&
                                  BankBalanceEngine.banksCompatible(
                                    c.bankName,
                                    u.bankName,
                                  ),
                            )
                            .length ==
                        1);
      final payment = u.type == SmsUpdateType.paymentConfirmation;
      final rejected =
          payment &&
          exact &&
          !SmsPaymentGuard.evaluatePayment(
            update: u,
            dedupeKey: key,
            cards: cards,
            processedStatuses: statuses,
          ).allowed;
      final post =
          exact &&
          (auto || confirmed) &&
          !payment &&
          (u.type != SmsUpdateType.cardBillDue || (allowBills && u.autoBillEligible &&
            u.dueDate!=null && u.minDue!=null && u.minDue!<=u.amount &&
            !u.dueDate!.isBefore(DateTime.now()) &&
            cards.where((c)=>c.last4==tail &&
              BankBalanceEngine.banksCompatible(c.bankName,u.bankName) &&
              c.billSource=='none' && c.totalDue==0 && c.paidAmount==0 &&
              c.manualBillAnchorAt==null && c.dueDay==u.dueDate!.day).length==1)) &&
          !u.bankName.toLowerCase().contains('unknown');
      final status = rejected
          ? 'excluded'
          : !exact
          ? 'unmatched'
          : post
          ? 'posted'
          : 'review';
      final payload = jsonEncode(u.toReview());
      await db
          .into(db.standardRecords)
          .insertOnConflictUpdate(
            StandardRecordsCompanion.insert(
              kind: 'evidence',
              token: key,
              owner: Value(owner),
              status: Value(status),
              at: DateTime.fromMillisecondsSinceEpoch(u.smsDateMs),
              paise: Value(Money.paise(u.amount)),
              payload: Value(status == 'excluded' ? '{}' : payload),
            ),
          );
      if (post) {
        posted.add(u);
      }
      if (status == 'review') {
        await db
            .into(db.syncReviewItems)
            .insertOnConflictUpdate(ReviewEntry(digest: key, payload: payload));
      }
    }
    if (posted.isNotEmpty) {
      final outcome = await SmsApplyService.applyUpdates(
        repo: repo,
        updates: posted,
        cards: cards,
        banks: banks,
        remindersEnabled: reminders,
      );
      final applied = outcome.applied.toSet();
      for (final u in posted.where((e)=>!applied.contains(e))) {
        final key = await SmsPaymentGuard.dedupeKeyForUpdate(u);
        await (db.update(db.standardRecords)..where((r) =>
            r.kind.equals('evidence') & r.token.equals(key)))
            .write(const StandardRecordsCompanion(status:Value('review')));
        await db.into(db.syncReviewItems).insertOnConflictUpdate(
            ReviewEntry(digest:key,payload:jsonEncode(u.toReview())));
      }
    }
    if (auto) {
      await settleConfirmedReferences(reminders: reminders);
      if (await automaticSettlement(emi: true)) {
        await matchEmiReceipts(reminders: reminders);
      }
    }
  }

  Future<bool> billAutomation() async =>
      await (db.select(db.standardRecords)..where((r)=>r.kind.equals('device') &
          r.token.equals('billOptIn4') & r.status.equals('enabled'))).getSingleOrNull()!=null;
  Future<void> setBillAutomation(bool enabled) async{
    await db.into(db.standardRecords).insertOnConflictUpdate(StandardRecordsCompanion.insert(
      kind:'device',token:'billOptIn4',at:DateTime.now(),
      status:Value(enabled?'enabled':'disabled')));
  }

  Future<bool> automaticSettlement({bool emi = false}) async =>
      await (db.select(db.standardRecords)..where(
            (r) =>
                r.kind.equals('device') &
                r.token.equals(emi ? 'emiSettlement' : 'settlement') &
                r.status.equals('enabled'),
          ))
          .getSingleOrNull() !=
      null;
  Future<void> setSettlement(bool enabled, {bool emi = false}) async {
    await db
        .into(db.standardRecords)
        .insertOnConflictUpdate(
          StandardRecordsCompanion.insert(
            kind: 'device',
            token: emi ? 'emiSettlement' : 'settlement',
            at: DateTime.now(),
            status: Value(enabled ? 'enabled' : 'disabled'),
          ),
        );
  }

  // Both arrival orders use the same evidence. A lone mandate, receipt
  // or bank debit cannot close an instalment. Never create a second debit.
  Future<int> matchEmiReceipts({required bool reminders, String? selected}) =>
      db.transaction(() async {
        final candidates =
            await (db.select(db.standardRecords)..where(
                  (r) =>
                      r.kind.equals('evidence') &
                      r.status.equals('unmatched') &
                      r.owner.like('Loan|%'),
                ))
                .get();
        final receipts = <String, List<(StandardRow, SmsParsedUpdate)>>{};
        for (final r in candidates) {
          final u = SmsParsedUpdate.fromReview(jsonDecode(r.payload));
          final ref = u.referenceId;
          if (u.source == 'sms' &&
              u.paymentMode == 'Lender receipt' && u.strongReference &&
              ref != null &&
              ref.length >= 8) {
            (receipts[ref] ??= []).add((r, u));
          }
        }
        int count = 0;
        for (final pair in receipts.entries.where((x) => x.value.length == 1)) {
          final (row, u) = pair.value.single;
          if (selected != null && selected != row.token) continue;
          final digest = await FolioRepository.fingerprint(
            'INR settlement',
            pair.key,
          );
          final debits = await (db.select(
            db.bankTransactions,
          )..where((b) => b.referenceId.equals(digest))).get();
          if (debits.length != 1) continue;
          final b = debits.single;
          if (b.direction != 'debit' ||
              b.source != 'sms' ||
              b.transferTag != null ||
              b.paymentMode != 'EMI' ||
              Money.paise(b.amount) != row.paise ||
              b.txDate.isAfter(DateTime.now()) ||
              b.txDate.difference(row.at).abs() > const Duration(days: 2) ||
              (selected==null && Money.month(b.txDate) != Money.month(row.at))) {
            continue;
          }
          final used =
              await (db.select(db.paymentHistory)..where(
                    (p) =>
                        p.bankTxId.equals(b.id) |
                        p.referenceHash.equals(digest),
                  ))
                  .get();
          if (used.isNotEmpty) continue;
          final ok = await repo.confirmEmiAlert(
            lender: u.bankName,
            tail: u.accountTail,
            amount: u.amount,
            at: row.at,
            reminders: reminders,
            linkedDebit: b,
            sourceKey: row.token,
            explicitReview: selected!=null,
          );
          if (!ok) continue;
          await (db.update(db.standardRecords)..where(
                (r) => r.kind.equals('evidence') & r.token.equals(row.token),
              ))
              .write(const StandardRecordsCompanion(status: Value('posted')));
          count++;
        }
        return count;
      });

  Future<void> settleConfirmedReferences({required bool reminders}) =>
      db.transaction(() async {
        if (!await automaticSettlement()) return;
        final queued = await db.select(db.syncReviewItems).get();
        final confirmations = <String, List<SmsParsedUpdate>>{};
        for (final row in queued) {
          final u = SmsParsedUpdate.fromReview(jsonDecode(row.payload));
          if (u.source != 'sms' ||
              u.type != SmsUpdateType.paymentConfirmation ||
              u.referenceId == null ||
              u.referenceId!.length < 8 ||
              !u.strongReference) {
            continue;
          }
          (confirmations[u.referenceId!] ??= []).add(u);
        }
        for (final match in confirmations.entries.where(
          (m) => m.value.length == 1,
        )) {
          final u = match.value.single;
          final key = await SmsPaymentGuard.dedupeKeyForUpdate(u);
          final guard = SmsPaymentGuard.evaluatePayment(
            update: u,
            dedupeKey: key,
            cards: await db.select(db.creditCards).get(),
            processedStatuses: await repo.getProcessedSmsKeyStatuses(),
          );
          final card = guard.card;
          if (!guard.allowed ||
              card == null ||
              card.fundingBankId == null ||
              card.activeStatementDate == null ||
              card.activeDueDate == null) {
            continue;
          }
          final digest = await FolioRepository.fingerprint(
            'INR settlement',
            match.key,
          );
          final entries = await (db.select(
            db.bankTransactions,
          )..where((r) => r.referenceId.equals(digest))).get();
          if (entries.length != 1) continue;
          final b = entries.single,
              at = u.txDate ?? DateTime.fromMillisecondsSinceEpoch(u.smsDateMs);
          if (b.direction != 'debit' ||
              b.source != 'sms' ||
              b.transferTag != null ||
              b.accountId != card.fundingBankId ||
              Money.paise(b.amount) != Money.paise(u.amount) ||
              b.txDate.isBefore(card.activeStatementDate!) ||
              b.txDate.difference(at).abs() > const Duration(hours: 48) ||
              at.isAfter(DateTime.now()) ||
              at.isAfter(card.activeDueDate!.add(const Duration(days: 1)))) {
            continue;
          }
          if ((await (db.select(
                    db.paymentHistory,
                  )..where((p) => p.bankTxId.equals(b.id) & p.isReverted.not()))
                  .get())
              .isNotEmpty) {
            continue;
          }
          final scope='card/${card.id}';
          final link=matchDebit(
            receipt:(id:key,issuer:scope,funding:card.fundingBankId.toString(),
              amount:Money.paise(u.amount),at:at,reference:digest,used:false),
            debits:[(id:b.id.toString(),issuer:scope,funding:b.accountId.toString(),
              amount:Money.paise(b.amount),at:b.txDate,reference:b.referenceId,used:false)],
            now:DateTime.now(),permitted:await automaticSettlement(),
            verified:u.strongReference && guard.allowed,
            from:card.activeStatementDate!,
            through:card.activeDueDate!.add(const Duration(days:1)));
          if(link.action!=LinkAction.automatic || link.debit!=b.id.toString())continue;
          final recorded = await repo.recordCardPaymentFromSms(
            card: card,
            amount: u.amount,
            paidAt: at,
            smsTimestamp: DateTime.fromMillisecondsSinceEpoch(u.smsDateMs),
            referenceId: match.key,
            sourceSmsKey: key,
            remindersEnabled: reminders,
          );
          if (!recorded) continue;
          final result = await (db.select(
            db.paymentHistory,
          )..where((p) => p.sourceSmsKey.equals(key))).getSingle();
          if (result.bankTxId != b.id) {
            throw StateError('Settlement could not be linked');
          }
          await (db.delete(
            db.syncReviewItems,
          )..where((r) => r.digest.equals(key))).go();
          await (db.update(db.standardRecords)
                ..where((r) => r.kind.equals('evidence') & r.token.equals(key)))
              .write(const StandardRecordsCompanion(status: Value('posted')));
        }
      });

  Future<({int bank, int card, int payments})> impact() async {
    final totals = await db.customSelect(
      """SELECT
      (SELECT COUNT(*) FROM bank_transactions WHERE source='sms') AS banks,
      (SELECT COUNT(*) FROM card_transactions WHERE source='sms' AND statement_id IS NULL) AS cards,
      (SELECT COUNT(*) FROM payment_history WHERE source_sms_key IS NOT NULL AND is_reverted=0 AND entity_type IN ('loan','card') AND note NOT LIKE '%IMAP%') AS receipts""",
    ).getSingle();
    return (
      bank: totals.read<int>('banks'),
      card: totals.read<int>('cards'),
      payments: totals.read<int>('receipts'),
    );
  }

  Future<void> eraseImported({
    bool reminders = false,
  }) => db.transaction(() async {
    await (db.delete(db.standardRecords)..where((r)=>r.kind.isIn(['hint4','billerRule4']))).go();
    await setBillAutomation(false);
    await setSettlement(false);
    await setSettlement(false, emi: true);
    final history = await (db.select(
      db.paymentHistory,
    )..where((p) => p.sourceSmsKey.isNotNull() & p.isReverted.not())).get();
    for (final payment in history.where((p) => !p.note.contains('IMAP'))) {
      if (payment.entityType == 'loan') {
        final loan = await (db.select(
          db.loans,
        )..where((l) => l.id.equals(payment.entityId))).getSingleOrNull();
        if (loan == null) continue;
        final month = Money.month(payment.cycleAt ?? payment.paidAt);
        await (db.update(
          db.paymentHistory,
        )..where((h) => h.id.equals(payment.id))).write(
          const PaymentHistoryCompanion(
            isReverted: Value(true),
            bankTxId: Value(null),
          ),
        );
        await (db.update(db.loans)..where((l) => l.id.equals(loan.id))).write(
          LoansCompanion(
            paidEmis: Value((loan.paidEmis - 1).clamp(0, loan.totalEmis)),
            paidMonth: loan.paidMonth == month
                ? const Value(null)
                : const Value.absent(),
            isPaidThisMonth: loan.paidMonth == month
                ? const Value(false)
                : const Value.absent(),
          ),
        );
      } else {
        await repo.revertCardPayment(payment.id, remindersEnabled: reminders);
      }
    }
    final bankIds =
        (await (db.select(
              db.bankTransactions,
            )..where((t) => t.source.equals('sms'))).get())
            .map((r) => r.accountId)
            .toSet();
    for (final id in bankIds) {
      final bank = await (db.select(
        db.bankAccounts,
      )..where((b) => b.id.equals(id))).getSingle();
      if (bank.lastBalanceSource.startsWith('sms')) {
        await (db.update(db.bankAccounts)..where((b) => b.id.equals(id))).write(
          BankAccountsCompanion(
            balanceKnown: const Value(false),
            currentBalance: const Value(0),
            balanceUpdatedAt: Value(DateTime.fromMillisecondsSinceEpoch(0)),
          ),
        );
      }
      await (db.delete(
        db.standardRecords,
      )..where((r) => r.kind.equals('baseline') & r.token.equals('$id'))).go();
    }
    await (db.delete(
      db.bankTransactions,
    )..where((t) => t.source.equals('sms'))).go();
    await (db.delete(
      db.cardTransactions,
    )..where((t) => t.source.equals('sms') & t.statementId.isNull())).go();
    await (db.update(
      db.cardTransactions,
    )..where((t) => t.source.equals('sms') & t.statementId.isNotNull())).write(
      const CardTransactionsCompanion(
        source: Value('pdf'),
        eventKey: Value(null),
      ),
    );
    await (db.update(
      db.standardRecords,
    )..where((r) => r.kind.equals('evidence'))).write(
      StandardRecordsCompanion(
        status: const Value('excluded'),
        payload: const Value('{}'),
        owner: const Value(''),
        paise: const Value(null),
        at: Value(DateTime.fromMillisecondsSinceEpoch(0)),
      ),
    );
    for (final row in await db.select(db.syncReviewItems).get()) {
      if (jsonDecode(row.payload)['source'] == 'sms') {
        await (db.delete(
          db.syncReviewItems,
        )..where((r) => r.digest.equals(row.digest))).go();
      }
    }
  });

  Future<void> confirm(
    Map<String, List<StandardRow>> groups, {
    required bool reminders,
  }) => db.transaction(() async {
    for (final entry in groups.entries) {
      final parts = entry.key.split('|');
      if (parts.length != 3 || parts.last.length != 4) {
        throw const FormatException();
      }
      if (parts.first == 'Bank') {
        final matches = await (db.select(
          db.bankAccounts,
        )..where((b) => b.last4.equals(parts.last))).get();
        if (!matches.any(
          (b) => BankBalanceEngine.banksCompatible(b.bankName, parts[1]),
        )) {
          await repo.saveBankAccount(
            bankName: parts[1],
            accountNickname: parts[1],
            accountType: 'Unknown',
            last4: parts.last,
            currentBalance: 0,
            balanceKnown: false,
            skinId: 'oceanic_slate',
          );
        }
      }
      await ingest(
        entry.value
            .map((r) => SmsParsedUpdate.fromReview(jsonDecode(r.payload)))
            .toList(),
        auto: false,
        confirmed: true,
        reminders: reminders,
      );
    }
  });
}
