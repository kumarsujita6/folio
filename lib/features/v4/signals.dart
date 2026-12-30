import '../standard/ledger.dart';
import 'obligations.dart';

typedef Signal = ({String kind, Entry item, Entry? related});

/// Hints only. Never remove an entry or mark a payment paid from a heuristic.
List<Signal> signals(Iterable<Entry> rows,{int limit=30}) {
  final seen=<String>{};
  final groups = <(String, String), List<Entry>>{};
  final byAmount = <(String, int), List<Entry>>{};
  final flaggedPairs = <String>{};
  final found = <Signal>[];
  final expenses = rows
      .where(
        (e) =>
            e.flow == 'expense' &&
            e.paise < 0 &&
            e.name.trim().isNotEmpty &&
            !e.key.endsWith('/split') &&
            seen.add(e.key),
      )
      .toList()
    ..sort((a, b) => a.at.compareTo(b.at));
  for (final e in expenses) {
    final merchant = e.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    if (merchant.length >= 3) {
      final group = groups.putIfAbsent((e.account, merchant), () => []);
      if (group.isNotEmpty) {
        final last = group.last;
        final age = e.at.difference(last.at);
        final pdf = (e.source == 'pdf' && last.source == 'sms') ||
            (e.source == 'sms' && last.source == 'pdf');
        if (e.paise == last.paise &&
            (age <= const Duration(minutes: 3) ||
                pdf && age <= const Duration(days: 3))) {
          flaggedPairs.add('${last.key}|${e.key}');
          found.add((
            kind: pdf ? 'Check statement overlap' : 'Check repeated debit',
            item: e,
            related: last,
          ));
        }
        if (group.length >= 2 &&
            e.paise < last.paise &&
            last.paise == group[group.length - 2].paise &&
            missingStatement(
                  [group[group.length - 2].at, last.at, e.at],
                  monthAt(e.at, 2, 1).add(const Duration(days: 7)),
                ) !=
                null) {
          found.add((
            kind: 'Possible recurring price rise',
            item: e,
            related: last,
          ));
        }
      }
      group.add(e);
    }

    // Surface likely SMS/PDF overlaps with different merchant descriptors
    // within 3 days for exact same account & amount (suggestion only).
    final amountBucket = byAmount.putIfAbsent((e.account, e.paise), () => []);
    for (final prior in amountBucket.reversed) {
      final age = e.at.difference(prior.at);
      if (age > const Duration(days: 3)) break;
      final crossSource = (e.source == 'pdf' && prior.source == 'sms') ||
          (e.source == 'sms' && prior.source == 'pdf');
      if (crossSource && flaggedPairs.add('${prior.key}|${e.key}')) {
        found.add((
          kind: 'Check statement overlap',
          item: e,
          related: prior,
        ));
      }
    }
    amountBucket.add(e);
  }
  return found.reversed.take(limit).toList();
}
