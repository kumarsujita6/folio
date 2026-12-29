import 'package:drift/drift.dart'
    show Value, OrderingTerm, BooleanExpressionOperators;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/providers/folio_providers.dart';
import '../../core/theme/folio_tokens.dart';
import '../../core/ui/folio_toast.dart';
import '../sms/domain/discovery.dart';
import '../insights/portfolio.dart';
import 'activity.dart';
import 'ledger.dart';

class Planning extends ConsumerStatefulWidget {
  const Planning({super.key});
  @override
  ConsumerState<Planning> createState() => _PlanningState();
}

class _PlanningState extends ConsumerState<Planning> {
  late final db = ref.read(appDatabaseProvider);
  static const kinds = {
    'income': 'Expected income',
    'recurring': 'Commitment',
    'reserve': 'Cash reserve',
    'budget': 'Monthly budget',
    'goal': 'Savings goal',
    'asset': 'Asset',
    'liability': 'Liability',
    'valuation': 'Net worth snapshot',
    'waiver': 'Card fee waiver target',
    'reward': 'Rewards value',
  };
  late final records =
      (db.select(db.standardRecords)
            ..where((r) => r.kind.isIn(kinds.keys))
            ..orderBy([(r) => OrderingTerm.asc(r.at)]))
          .watch();
  late final now = DateTime.now();
  late final recent = Ledger(db)
      .page(from: DateTime(now.year, now.month - 5), limit: 5000);
  Future<void> run(Future<void> Function() fn) async {
    try {
      await fn();
    } catch (_) {
      if (mounted) {
        FolioToast.error(context, 'Check the amounts, date and terms.');
      }
    }
  }

  Future<void> save(
    String kind, {
    StandardRow? edit,
    String? name,
    int? amount,
  }) async {
    final goal = kind == 'goal' || kind == 'waiver';
    final values = await fields(
      context,
      kinds[kind]!,
      [
        kind == 'budget' ? 'Category' : 'Name',
        'Amount (INR)',
        if (goal) 'Already saved or eligible (INR)',
      ],
      initial: [
        edit?.payload ?? name ?? '',
        edit != null
            ? (edit.paise! / 100).toString()
            : amount == null
            ? ''
            : (amount / 100).toString(),
        if (goal) ((int.tryParse(edit?.owner ?? '') ?? 0) / 100).toString(),
      ],
    );
    if (values == null || !mounted) return;
    final label = safeParty(values.first), paise = positive(values[1]);
    if (label == null) throw const FormatException();
    final at = await showDatePicker(
      context: context,
      initialDate: edit?.at ?? now,
      firstDate: DateTime(1970),
      lastDate: DateTime(now.year + 80),
    );
    if (at == null || !mounted) return;
    String owner = goal
        ? (double.parse(values.last) * 100).round().toString()
        : '';
    if (['income', 'recurring'].contains(kind)) {
      final id = await bank('Choose an account');
      if (id == null) return;
      owner = id.toString();
    }
    await db
        .into(db.standardRecords)
        .insertOnConflictUpdate(
          StandardRecordsCompanion.insert(
            kind: kind,
            token:
                edit?.token ?? DateTime.now().microsecondsSinceEpoch.toString(),
            owner: Value(owner),
            payload: Value(label),
            paise: Value(paise),
            at: at,
          ),
        );
  }

  Future<int?> bank(String title) async {
    final accounts = ref.read(bankAccountsProvider).value ?? [];
    return showDialog<int>(
      context: context,
      builder: (c) => SimpleDialog(
        title: Text(title),
        children: [
          for (final b in accounts)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(c, b.id),
              child: Text('${b.accountNickname} \u00B7 ${b.last4}'),
            ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(c, 0),
            child: const Text('Unassigned'),
          ),
        ],
      ),
    );
  }

  Future<void> loan() async {
    final v = await fields(context, 'Estimate prepayment', [
      'Principal outstanding (INR)',
      'Annual rate (%)',
      'Remaining months',
      'Prepayment (INR)',
      'After how many EMIs',
      'Fees (INR)',
    ]);
    if (v == null || !mounted) return;
    final n = int.parse(v[2]),
        result = simulate(
          positive(v[0]),
          double.parse(v[1]),
          n,
          positive(v[3]),
          int.parse(v[4]),
          (double.parse(v[5]) * 100).round(),
        );
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Prepayment estimate'),
        content: Text(
          'Fixed monthly rate and end-of-month payments. Keep EMI ${money(result.emi)} for ${result.months} instead of $n months. Estimated interest ${money(result.interest)}, savings after fees ${money(result.savings)}. Keeping the original term would reduce EMI to ${money(result.reducedEmi)}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> transfer(Portfolio p) async {
    final from = await bank('From account');
    if (!mounted || from == null || from == 0) return;
    final to = await bank('To account');
    if (!mounted || to == null || to == 0 || from == to) return;
    final f = await fields(context, 'Simulate a transfer', ['Amount (INR)']);
    if (f == null || !mounted) return;
    final amount = positive(f.first);
    final gaps = p.gaps(simulation: {from: -amount, to: amount});
    final warnings = gaps.entries
        .map(
          (g) =>
              '${p.banks.firstWhere((b) => b.id == g.key).accountNickname} short ${money(g.value.$2)} on ${day(g.value.$1.date)}',
        )
        .join('\n');
    if (await agree(
          context,
          'Simulation only',
          '${warnings.isEmpty ? "No scheduled gap on known accounts" : warnings}\nUnassigned bills excluded. Record only if you already transferred this money.',
          'Record in ledger',
        ) &&
        mounted) {
      await ref.read(folioRepositoryProvider).transfer(from, to, amount / 100);
    }
  }

  Future<void> status(StandardRow r, String value) async {
    await (db.update(db.standardRecords)
          ..where((t) => t.token.equals(r.token) & t.kind.equals(r.kind)))
        .write(StandardRecordsCompanion(status: Value(value)));
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(portfolioProvider).value;
    final style = Theme.of(context).textTheme.bodyMedium!.tabular;
    if (p == null) {
      return const Scaffold(
        body: Center(child: Text('Waiting for account data')),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Planning')),
      body: SafeArea(
        child: StreamBuilder<List<StandardRow>>(
          stream: records,
          builder: (ctx, s) {
            if (s.hasError) {
              return const Text('Plans unavailable. Reopen to retry.');
            }
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final rows = s.data!;
            int total(String kind) => rows
                .where((r) => r.kind == kind && r.status == 'active')
                .fold(0, (n, r) => n + r.paise!);
            final worth = p.cash + total('asset') - total('liability');
            return ListView(
              padding: const EdgeInsets.all(FolioSpacing.md),
              children: [
                Text(
                  'Recorded net worth ${money(worth)}',
                  style: Theme.of(context).textTheme.titleLarge!.tabular,
                ),
                const Text(
                  'Known bank balances plus dated assets less entered liabilities. Record outstanding principal separately. Goals earmark existing cash.',
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: () => db
                          .into(db.standardRecords)
                          .insert(
                            StandardRecordsCompanion.insert(
                              kind: 'valuation',
                              token: DateTime.now().microsecondsSinceEpoch
                                  .toString(),
                              at: DateTime.now(),
                              paise: Value(worth),
                              payload: const Value('Recorded net worth'),
                            ),
                          ),
                      child: const Text('Save valuation'),
                    ),
                    TextButton(
                      onPressed: () => run(loan),
                      child: const Text('Loan simulator'),
                    ),
                    TextButton(
                      onPressed: () => run(() => transfer(p)),
                      child: const Text('Simulate transfer'),
                    ),
                  ],
                ),
                for (final card in p.cards)
                  ListTile(
                    title: Text('Pay ${card.cardName} from'),
                    subtitle: Text(
                      p.banks
                              .where((b) => b.id == card.fundingBankId)
                              .firstOrNull
                              ?.accountNickname ??
                          'Unassigned',
                    ),
                    onTap: () async {
                      final id = await bank('Funding account');
                      if (id != null) {
                        await (db.update(
                          db.creditCards,
                        )..where((c) => c.id.equals(card.id))).write(
                          CreditCardsCompanion(
                            fundingBankId: Value(id == 0 ? null : id),
                          ),
                        );
                      }
                    },
                  ),
                const Divider(),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final k in kinds.entries)
                      if (k.key != 'valuation')
                        ActionChip(
                          label: Text('+ ${k.value}'),
                          onPressed: () => run(() => save(k.key)),
                        ),
                  ],
                ),
                if (rows.isEmpty)
                  const Text(
                    'Enter upcoming commitments and expected income to compare scenarios on Overview.',
                  ),
                FutureBuilder<List<Entry>>(
                  future: recent,
                  builder: (c, activity) {
                    final tx = activity.data ?? [];
                    final categories = Breakdown(
                      tx
                          .where(
                            (e) =>
                                e.at.month == now.month &&
                                e.at.year == now.year,
                          )
                          .toList(),
                    ).categories;
                    final groups = <String, List<Entry>>{};
                    for (final e in tx.where(
                      (e) => e.flow == 'expense' || e.flow == 'income',
                    )) {
                      (groups['${e.account}|${e.name}|${e.flow}'] ??= []).add(
                        e,
                      );
                    }
                    return Column(
                      children: [
                        for (final r in rows.where(
                          (r) => r.status != 'removed',
                        ))
                          Builder(
                            builder: (c) {
                              final goal =
                                      r.kind == 'goal' || r.kind == 'waiver',
                                  budget = r.kind == 'budget';
                              final used = budget
                                  ? categories[r.payload] ?? 0
                                  : int.tryParse(r.owner) ?? 0;
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  '${r.payload}  ${money(r.paise!)}',
                                  style: style,
                                ),
                                subtitle: Text(
                                  '${kinds[r.kind]} \u00B7 ${day(r.at)} \u00B7 ${r.status}${goal || budget ? "\n${money(used)} applied, ${money(r.paise! - used)} left" : ""}',
                                ),
                                onTap: r.kind == 'valuation'
                                    ? null
                                    : () => run(() => save(r.kind, edit: r)),
                                trailing: PopupMenuButton<String>(
                                  itemBuilder: (_) => [
                                    for (final action in [
                                      'Pause',
                                      'Resume',
                                      'Remove',
                                    ])
                                      PopupMenuItem(
                                        value: action,
                                        child: Text(action),
                                      ),
                                  ],
                                  onSelected: (a) async {
                                    if (a == 'Remove' &&
                                        !await agree(
                                          context,
                                          'Remove plan?',
                                          r.payload,
                                          'Remove',
                                        )) {
                                      return;
                                    }
                                    await status(
                                      r,
                                      a == 'Pause'
                                          ? 'paused'
                                          : a == 'Resume'
                                          ? 'active'
                                          : 'removed',
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                        for (final g
                            in groups.values
                                .where(
                                  (g) =>
                                      g.length >= 3 &&
                                      g.first.name.isNotEmpty &&
                                      g
                                              .take(3)
                                              .map((e) => e.at.month)
                                              .toSet()
                                              .length ==
                                          3 &&
                                      !rows.any(
                                        (r) => r.payload == g.first.name,
                                      ),
                                )
                                .take(10))
                          ListTile(
                            title: Text(
                              'Possible repeat \u00B7 ${g.first.name}',
                            ),
                            subtitle: Text(
                              g
                                  .take(3)
                                  .map(
                                    (e) =>
                                        '${day(e.at)} ${money(e.paise.abs())}',
                                  )
                                  .join('\n'),
                            ),
                            onTap: () => run(
                              () => save(
                                g.first.flow == 'expense'
                                    ? 'recurring'
                                    : 'income',
                                name: g.first.name,
                                amount: g.first.paise.abs(),
                              ),
                            ),
                          ),
                        if (tx.length == 5000)
                          const Text(
                            'Based on 5,000 most recent entries. Budget coverage incomplete.',
                          ),
                      ],
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
