import '../v4/signals.dart';
import 'package:drift/drift.dart'
    show Value, OrderingTerm, BooleanExpressionOperators;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion/folio_tactile_ui.dart';
import '../../core/theme/folio_tactile_theme.dart';
import '../../core/theme/folio_tokens.dart';
import '../../core/ui/folio_toast.dart';
import '../../core/ui/money_controls.dart';
import '../../core/ui/account_picker.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/money.dart';
import '../../data/db/app_database.dart';
import '../../data/providers/folio_providers.dart';
import '../insights/portfolio.dart';
import '../sms/domain/discovery.dart';
import 'activity.dart';
import 'ledger.dart';

Future<int?> chooseBank(
  BuildContext context,
  WidgetRef ref,
  String title,
) async {
  final accounts = ref.read(bankAccountsProvider).value ?? [];
  return pickAccount(
    context,
    accounts,
    title: title,
    emptyChoice: 'Unassigned',
  );
}

Future<void> planTransfer(
  BuildContext context,
  WidgetRef ref,
  Portfolio p,
) async {
  final from = await pickAccount(context, p.banks, title: 'From account');
  if (!context.mounted || from == null || from == 0) return;
  final to = await pickAccount(
    context,
    p.banks.where((b) => b.id != from).toList(),
    title: 'To account',
  );
  if (!context.mounted || to == null || to == 0 || from == to) return;
  final amount = await enterTransferAmount(context);
  if (amount == null || !context.mounted) return;
  String tail(int id) =>
      '\u2022\u2022 ${p.banks.firstWhere((b) => b.id == id).last4}';
  final gaps = p.gaps(simulation: {from: -amount, to: amount});
  final warnings = gaps.entries
      .map(
        (g) =>
            '${p.banks.firstWhere((b) => b.id == g.key).accountNickname} short ${money(g.value.$2)} on ${day(g.value.$1.date)}',
      )
      .join('\n');
  final confirmed = await showMoneySheet<bool>(
    context,
    'Simulation only',
    (ctx) => [
      AmountDisplay(amount / 100),
      Text(
        'From ${tail(from)} to ${tail(to)}',
        textAlign: TextAlign.center,
        style: Theme.of(ctx).textTheme.bodyMedium!.tabular,
      ),
      const SizedBox(height: FolioSpacing.md),
      Text(
        '${warnings.isEmpty ? "No scheduled gap on known accounts" : warnings}\nUnassigned bills excluded. Record only if you already transferred this money.',
        style: Theme.of(ctx).textTheme.bodyMedium!.tabular,
      ),
      const SizedBox(height: FolioSpacing.md),
      FilledButton(
        onPressed: () => Navigator.pop(ctx, true),
        child: const Text('Record in ledger'),
      ),
      TextButton(
        onPressed: () => Navigator.pop(ctx),
        child: const Text('Cancel'),
      ),
    ],
  );
  if (confirmed == true && context.mounted) {
    await ref.read(folioRepositoryProvider).transfer(from, to, amount / 100);
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => MoneyReceipt(
        title: 'Transfer recorded',
        amount: amount / 100,
        subtitle: 'Between your accounts',
        progress: 1,
        progressLabel: 'Recorded in Folio',
        rows: [
          ConfirmationMetric(label: 'From', value: tail(from)),
          ConfirmationMetric(label: 'To', value: tail(to)),
        ],
      ),
    );
  }
}

class Planning extends ConsumerStatefulWidget {
  const Planning({super.key});
  @override
  ConsumerState<Planning> createState() => _PlanningState();
}

class _PlanningState extends ConsumerState<Planning> {
  late final db = ref.read(appDatabaseProvider);
  static const kinds = {
    'income': 'Expected income',
    'recurring': 'One time commitment',
    'monthly4': 'Monthly commitment',
    'quarterly4': 'Quarterly commitment',
    'annual4': 'Annual commitment',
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
    if (['income', 'recurring', 'monthly4', 'quarterly4', 'annual4']
        .contains(kind)) {
      final id = await chooseBank(context, ref, 'Choose an account');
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

  Future<void> status(StandardRow r, String value) async {
    await (db.update(db.standardRecords)
          ..where((t) => t.token.equals(r.token) & t.kind.equals(r.kind)))
        .write(StandardRecordsCompanion(status: Value(value)));
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(portfolioProvider).value;
    final palette = FolioTactilePalette.of(context);
    final type = Theme.of(context).textTheme;
    final style = type.bodyMedium!.tabular.copyWith(color: palette.textPrimary);
    final muted = type.bodySmall!.copyWith(color: palette.textMuted);
    Widget panel(Widget child) => Container(
      margin: const EdgeInsets.only(bottom: FolioSpacing.sm),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border.all(color: palette.surfaceBorder),
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
    Widget action(String label, VoidCallback onPressed) => ActionChip(
      backgroundColor: palette.tile,
      side: BorderSide(color: palette.surfaceBorder),
      labelStyle: type.labelLarge!.copyWith(color: palette.textPrimary),
      label: Text(label),
      onPressed: onPressed,
    );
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
                panel(
                  Padding(
                    padding: const EdgeInsets.all(FolioSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recorded net worth ${money(worth)}',
                          style: type.titleLarge!.tabular.copyWith(
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: FolioSpacing.sm),
                        Text(
                          'Known bank balances plus dated assets less entered liabilities. Record outstanding principal separately. Goals earmark existing cash.',
                          style: muted,
                        ),
                        const SizedBox(height: FolioSpacing.sm),
                        Wrap(
                          spacing: 8,
                          children: [
                            action(
                              'Save valuation',
                              () => db
                                  .into(db.standardRecords)
                                  .insert(
                                    StandardRecordsCompanion.insert(
                                      kind: 'valuation',
                                      token: DateTime.now()
                                          .microsecondsSinceEpoch
                                          .toString(),
                                      at: DateTime.now(),
                                      paise: Value(worth),
                                      payload: const Value(
                                        'Recorded net worth',
                                      ),
                                    ),
                                  ),
                            ),
                            action('Loan simulator', () => run(loan)),
                            action(
                              'Simulate transfer',
                              () => run(() => planTransfer(context, ref, p)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                for (final card in p.cards)
                  panel(
                    ListTile(
                      titleTextStyle: type.titleMedium!.copyWith(
                        color: palette.textPrimary,
                      ),
                      subtitleTextStyle: muted,
                      trailing: Icon(
                        Icons.chevron_right,
                        color: palette.textMuted,
                      ),
                      title: Text('Pay ${card.cardName} from'),
                      subtitle: Text(
                        p.banks
                                .where((b) => b.id == card.fundingBankId)
                                .firstOrNull
                                ?.accountNickname ??
                            'Unassigned',
                      ),
                      onTap: () async {
                        final id = await chooseBank(
                          context,
                          ref,
                          'Funding account',
                        );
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
                  ),
                FilledButton.icon(icon:const Icon(Icons.add),label:const Text('Add to plan'),
                  onPressed:()async{
                    final kind=await showModalBottomSheet<String>(context:context,useSafeArea:true,
                      builder:(ctx)=>ListView(shrinkWrap:true,children:[
                        for(final category in const <String,List<String>>{
                          'Cash flow': [
                            'income',
                            'recurring',
                            'monthly4',
                            'quarterly4',
                            'annual4',
                            'reserve',
                          ],
                          'Budgets and savings':['budget','goal'],
                          'Net worth':['asset','liability'],
                          'Card benefits':['waiver','reward'],
                        }.entries)...[
                          Padding(padding:const EdgeInsets.all(16),child:Text(category.key,
                            style:Theme.of(ctx).textTheme.titleMedium)),
                          for(final key in category.value) ListTile(title:Text(kinds[key]!),
                            onTap:()=>Navigator.pop(ctx,key)),
                        ],
                      ]));
                    if(kind!=null && mounted) await run(()=>save(kind));
                  }),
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
                                leading: r.kind == 'goal' && r.paise! > 0
                                    ? TactileRadialTickGauge(
                                        size: 54,
                                        tickCount: 24,
                                        progress: used / r.paise!,
                                      )
                                    : null,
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
                                      if (r.kind == 'goal' &&
                                          r.status == 'active' &&
                                          used >= 0 &&
                                          r.paise! > 0 &&
                                          used <= r.paise!)
                                        'Contribute',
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
                                    if (a == 'Contribute') {
                                      await showModalBottomSheet<void>(
                                        context: context,
                                        isScrollControlled: true,
                                        useSafeArea: true,
                                        showDragHandle: true,
                                        builder: (_) => _GoalContribution(
                                          goal: r,
                                          saved: used,
                                        ),
                                      );
                                      return;
                                    }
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
                        for(final hint in signals(tx,limit:6))
                          ListTile(title:Text(hint.kind),subtitle:Text(
                            '${hint.item.name} \u00B7 ${day(hint.item.at)} \u00B7 ${money(hint.item.paise.abs())}. Check Activity before changing records.')),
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

class _GoalContribution extends ConsumerStatefulWidget {
  const _GoalContribution({required this.goal, required this.saved});
  final StandardRow goal;
  final int saved;
  @override
  ConsumerState<_GoalContribution> createState() => _GoalContributionState();
}

class _GoalContributionState extends ConsumerState<_GoalContribution> {
  final input = TextEditingController();
  bool busy = false;
  int? recorded;
  late bool withdraw = widget.saved == widget.goal.paise;
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> save(int amount) async {
    if (busy ||
        amount == 0 ||
        widget.saved + amount < 0 ||
        widget.saved + amount > widget.goal.paise!) {
      return;
    }
    setState(() => busy = true);
    final db = ref.read(appDatabaseProvider);
    final goal = widget.goal;
    try {
      // Only change the exact active goal reviewed in this sheet.
      final count =
          await (db.update(db.standardRecords)..where(
                (r) =>
                    r.kind.equals('goal') &
                    r.token.equals(goal.token) &
                    r.status.equals('active') &
                    r.owner.equals(goal.owner) &
                    r.paise.equals(goal.paise!) &
                    r.payload.equals(goal.payload),
              ))
              .write(
                StandardRecordsCompanion(
                  owner: Value((widget.saved + amount).toString()),
                ),
              );
      if (!mounted) return;
      if (count == 1) {
        setState(() => recorded = amount);
      } else {
        FolioToast.warning(
          context,
          'Goal changed. Reopen it to check progress.',
        );
      }
    } catch (_) {
      if (mounted) FolioToast.error(context, 'Could not update the goal.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final goal = widget.goal;
    final target = goal.paise!;
    final left = target - widget.saved;
    final paid = recorded;
    if (paid != null) {
      return MoneyReceipt(
        style: ConfirmationStyle.savingsCoins,
        title: paid < 0 ? 'Withdrawal recorded' : 'Savings recorded',
        amount: paid.abs() / 100,
        subtitle: goal.payload,
        progressLabel: 'Goal progress',
        progress: (widget.saved + paid) / target,
        rows: [
          ConfirmationMetric(
            label: 'Saved',
            value: CurrencyFormatter.formatInr((widget.saved + paid) / 100),
          ),
          ConfirmationMetric(
            label: 'Remaining',
            value: CurrencyFormatter.formatInr((left - paid) / 100),
          ),
        ],
      );
    }
    final limit = withdraw ? widget.saved : left;
    final verb = withdraw ? 'Withdraw' : 'Save';
    final raw = input.text;
    final amount = RegExp(r'^\d{1,10}(?:\.\d{1,2})?$').hasMatch(raw)
        ? Money.paise(double.parse(raw))
        : 0;
    final type = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(FolioSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: FolioSpacing.xs,
          children: [
            Text(goal.payload, style: type.titleLarge),
            Text(
              '${CurrencyFormatter.formatInr(left / 100)} left. Record a change to savings. Bank balances stay unchanged.',
              style: type.bodyMedium!.tabular,
            ),
            if (amount > limit)
              Text(
                withdraw
                    ? 'Exceeds your savings'
                    : 'Exceeds the remaining goal',
              ),
            IgnorePointer(
              ignoring: busy,
              child: MoneyControls(
                controller: input,
                key: ValueKey(withdraw),
                goalTarget: target / 100,
                withdraw: withdraw,
                limit: limit / 100,
                toggle: SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: false,
                      label: const Text('Save'),
                      enabled: left > 0,
                    ),
                    ButtonSegment(
                      value: true,
                      label: const Text('Withdraw'),
                      enabled: widget.saved > 0,
                    ),
                  ],
                  selected: {withdraw},
                  onSelectionChanged: (v) => setState(() {
                    withdraw = v.single;
                    input.clear();
                  }),
                ),
                alreadyPaid: widget.saved / 100,
                onChanged: () => setState(() {}),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: busy || amount <= 0 || amount > limit
                  ? null
                  : () => save(withdraw ? -amount : amount),
              child: Text(
                '$verb ${CurrencyFormatter.formatInr(amount / 100)}',
                style: const TextStyle().tabular,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
