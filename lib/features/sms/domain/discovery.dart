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

Future<List<SmsParsedUpdate>> parsePage(List<RawSmsEnvelope> page) async {
  final out = <SmsParsedUpdate>[];
  for (final e in page) {
    if (!RegExp(
          r'^(?:[A-Z]{2}-)?[A-Z0-9]{3,12}(?:-[A-Z])?$',
          caseSensitive: false,
        ).hasMatch(e.sender) ||
        RegExp(r'^\d+$').hasMatch(e.sender)) {
      continue;
    }
    final body = e.body.replaceAll(RegExp(r'\s+'), ' ');
    if (RegExp(
      r'\b(?:otp|pin|cvv|pending|initiated|processing|reversed|verification code|loan offer)\b',
      caseSensitive: false,
    ).hasMatch(body)) {
      continue;
    }
    final u = BankSmsParser.parse(
      id: e.id,
      sender: e.sender,
      body: body,
      dateMs: e.dateMs,
    );
    if (u == null) continue;
    final data = u.toReview()
      ..['merchant'] = safeParty(u.merchant)
      ..['counterparty'] = safeParty(u.counterparty);
    if (u.referenceId != null) {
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
  return out;
}

Future<List<SmsParsedUpdate>> _parseOffThread(List<RawSmsEnvelope> rows) =>
    Isolate.run(() => parsePage(rows));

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
        await ingest(parsed, auto: auto, reminders: reminders);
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
      identified += parsed.length;
      pages++;
      progress?.call(scanned, identified);
    }
    return (scanned: scanned, identified: identified, complete: false);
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
          u.type != SmsUpdateType.cardBillDue &&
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
      await SmsApplyService.applyUpdates(
        repo: repo,
        updates: posted,
        cards: cards,
        banks: banks,
        remindersEnabled: reminders,
      );
    }
  }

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
