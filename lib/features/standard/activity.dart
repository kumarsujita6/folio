import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:drift/drift.dart' show Value, BooleanExpressionOperators;
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/folio_tokens.dart';
import '../../core/ui/folio_toast.dart';
import '../../core/ui/money_controls.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/money.dart';
import '../../data/providers/folio_providers.dart';
import '../../data/db/app_database.dart';
import '../insights/portfolio.dart';
import '../sms/domain/discovery.dart';
import 'ledger.dart';

String money(int p) => CurrencyFormatter.formatInr(p / 100);
String day(DateTime d) => DateFormat('d MMM y').format(d);
Future<List<String>?> fields(
  BuildContext context,
  String title,
  List<String> labels, {
  List<String>? initial,
}) async {
  final values = initial ?? List.filled(labels.length, '');
  return showDialog<List<String>>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < labels.length; i++)
            TextFormField(
              initialValue: values[i],
              maxLength: 60,
              decoration: InputDecoration(
                labelText: labels[i],
                counterText: '',
              ),
              onChanged: (s) => values[i] = s.trim(),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, values),
          child: const Text('Continue'),
        ),
      ],
    ),
  );
}

Future<bool> agree(
  BuildContext context,
  String title,
  String body,
  String action,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        scrollable: true,
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
int positive(String s) {
  if (!RegExp(r'^\d{1,10}(?:\.\d{1,2})?$').hasMatch(s) ||
      double.parse(s) <= 0) {
    throw const FormatException();
  }
  return Money.paise(double.parse(s));
}

Future<void> addCashEntry(
  BuildContext context,
  AppDatabase db,
  bool credit,
) async {
  final entry = await _enterCash(
    context,
    credit ? 'Cash income' : 'Add Spend',
    credit: credit,
  );
  if (entry == null) return;
  final now = DateTime.now();
  await db
      .into(db.standardRecords)
      .insert(
        StandardRecordsCompanion.insert(
          kind: 'cash',
          token: now.microsecondsSinceEpoch.toString(),
          at: now,
          owner: const Value('Cash'),
          paise: Value(entry.amount * (credit ? 1 : -1)),
          payload: Value(entry.note),
          status: Value(entry.category),
        ),
      );
}

typedef _CashInput = ({int amount, String note, String category});

Future<int?> enterTransferAmount(BuildContext context) async =>
    (await _enterCash(context, 'Simulate a transfer', transfer: true))?.amount;

Future<_CashInput?> _enterCash(
  BuildContext context,
  String title, {
  bool transfer = false,
  bool credit = false,
}) => showModalBottomSheet<_CashInput>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => SizedBox.expand(
    child: _CashSheet(title: title, transfer: transfer, credit: credit),
  ),
);

class _CashSheet extends StatefulWidget {
  const _CashSheet({
    required this.title,
    required this.transfer,
    required this.credit,
  });
  final String title;
  final bool transfer, credit;
  @override
  State<_CashSheet> createState() => _CashSheetState();
}

class _CashSheetState extends State<_CashSheet> {
  final amount = TextEditingController(),
      note = TextEditingController(),
      custom = TextEditingController();
  bool showNote = false;
  String category = 'Other';
  @override
  void dispose() {
    amount.dispose();
    note.dispose();
    custom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    final value = double.tryParse(amount.text) ?? 0;
    final label = widget.transfer ? 'Preview' : 'Add';
    final choices = widget.credit
        ? ['Salary', 'Refund', 'Other', 'Custom']
        : ['Food', 'Travel', 'Shopping', 'Bills', 'Other', 'Custom'];
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: type.titleLarge),
            const SizedBox(height: FolioSpacing.md),
            AmountDisplay(value),
            if (!widget.transfer) ...[
              Wrap(
                spacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  for (final choice in choices)
                    ChoiceChip(
                      showCheckmark: false,
                      label: Text(choice),
                      selected: category == choice,
                      onSelected: (_) => setState(() => category = choice),
                    ),
                  FilterChip(
                    label: const Text('Note'),
                    selected: showNote,
                    onSelected: (v) => setState(() => showNote = v),
                  ),
                ],
              ),
              if (category == 'Custom')
                TextField(
                  controller: custom,
                  maxLength: 60,
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
              if (showNote)
                TextField(
                  controller: note,
                  maxLength: 60,
                  decoration: const InputDecoration(
                    labelText: 'Merchant or note',
                    helperText: 'Omit sensitive details.',
                  ),
                ),
            ],
            const SizedBox(height: FolioSpacing.sm),
            MoneyControls(
              controller: amount,
              limit: 0,
              onChanged: () => setState(() {}),
            ),
            const SizedBox(height: FolioSpacing.sm),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: value <= 0 || amount.text.endsWith('.')
                  ? null
                  : () {
                      final tag = category == 'Custom'
                          ? safeParty(custom.text)
                          : category;
                      final description =
                          showNote && note.text.trim().isNotEmpty
                          ? safeParty(note.text)
                          : tag;
                      if (tag == null || description == null) {
                        FolioToast.warning(
                          context,
                          'Check the category and note.',
                        );
                        return;
                      }
                      Navigator.pop(context, (
                        amount: positive(amount.text),
                        category: tag,
                        note: description,
                      ));
                    },
              child: Text(
                '$label ${CurrencyFormatter.formatInr(value)}',
                style: const TextStyle().tabular,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key, this.ask = false});
  final bool ask;
  @override
  ConsumerState<ActivityScreen> createState() => _ActivityState();
}

class _ActivityState extends ConsumerState<ActivityScreen> {
  late final db = ref.read(appDatabaseProvider);
  late final ledger = Ledger(db);
  int limit = 80;
  String term = '', hint = '';
  DateTime? from, to;
  late Future<List<Entry>> results = ledger.page();
  void refresh() {
    setState(
      () => results = ledger.page(term: term, from: from, to: to, limit: limit),
    );
  }

  Future<void> run(Future<void> Function() action) async {
    try {
      await action();
      if (mounted) refresh();
    } catch (_) {
      if (mounted) {
        FolioToast.error(
          context,
          'Check the values, file format and permissions.',
        );
      }
    }
  }

  Future<void> rules() async {
    final rows = await (db.select(
      db.standardRecords,
    )..where((r) => r.kind.isIn(['alias', 'rule']))).get();
    if (!mounted) return;
    final choice = await showDialog<StandardRow>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Local rules'),
        children: [
          if (rows.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Tap a merchant entry to add a category rule or alias.',
              ),
            ),
          for (final r in rows)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, r),
              child: Text(
                '${r.kind} \u00B7 ${r.token} to ${r.payload}\n${r.status == "active" ? "Disable" : "Enable"}',
              ),
            ),
          if (rows.isNotEmpty)
            TextButton(
              onPressed: () async {
                if (await agree(
                  ctx,
                  'Reset rules?',
                  'Individual category edits will stay.',
                  'Reset',
                )) {
                  await (db.delete(
                    db.standardRecords,
                  )..where((r) => r.kind.isIn(['rule', 'alias']))).go();
                  if (ctx.mounted) Navigator.pop(ctx);
                }
              },
              child: const Text('Reset all rules'),
            ),
        ],
      ),
    );
    if (choice != null) {
      await (db.update(db.standardRecords)..where(
            (r) => r.kind.equals(choice.kind) & r.token.equals(choice.token),
          ))
          .write(
            StandardRecordsCompanion(
              status: Value(choice.status == 'active' ? 'disabled' : 'active'),
            ),
          );
    }
  }

  Future<void> edit(Entry entry) async {
    final base = entry.key.split('/').first;
    final split =
        await (db.select(db.standardRecords)
              ..where((r) => r.kind.equals('split') & r.token.equals(base)))
            .getSingleOrNull();
    if (split != null) {
      if (mounted &&
          await agree(
            context,
            'Undo category split?',
            'Return ${money(split.paise!)} from ${split.payload} to the original category. The recorded amount stays the same.',
            'Recombine',
          )) {
        await (db.delete(
          db.standardRecords,
        )..where((r) => r.kind.equals('split') & r.token.equals(base))).go();
      }
      return;
    }

    final previous =
        await (db.select(db.standardRecords)..where(
              (r) => r.kind.equals('category') & r.token.equals(entry.key),
            ))
            .getSingleOrNull();
    if (!mounted) return;
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text('${entry.name} \u00B7 ${money(entry.paise)}'),
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              '${entry.account} \u00B7 ${day(entry.at)}\n${entry.source} \u00B7 ${entry.flow} \u00B7 ${entry.category}',
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 'edit'),
            child: const Text('Change category'),
          ),
          for (final m in {
            'alias': 'Set merchant alias',
            'rule': 'Remember category for this merchant',
            if (entry.flow == 'expense') 'split': 'Split by category',
          }.entries)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, m.key),
              child: Text(m.value),
            ),
          if (previous != null)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, previous.owner),
              child: Text('Undo to ${previous.owner}'),
            ),
        ],
      ),
    );
    if (action == null || !mounted) return;
    if (['rule', 'alias', 'split'].contains(action)) {
      final f = await fields(
        context,
        action == 'split'
            ? 'Split spending'
            : 'Apply locally to matching merchants',
        [
          action == 'alias' ? 'Display name' : 'Category',
          if (action == 'split') 'Amount to move (INR)',
        ],
      );
      if (f != null) {
        await ledger.annotate(
          entry,
          action,
          f.first,
          part: action == 'split' ? positive(f.last) : null,
        );
      }
      return;
    }
    final category = action == 'edit'
        ? (await fields(
            context,
            'Change category',
            ['Category'],
            initial: [entry.category],
          ))?.first
        : action;
    if (category != null && mounted) {
      await ledger.categorize(
        entry,
        category,
        ref.read(folioRepositoryProvider),
      );
    }
  }

  Future<void> csv(bool export, List<Entry> visible) async {
    final picker = ref.read(platformChannelProvider);
    if (export) {
      if (!await agree(
        context,
        'Plaintext export',
        'Export ${visible.length} visible results without encryption. A chosen file provider may upload or share this data.',
        'Choose file',
      )) {
        return;
      }
      final text = StringBuffer('Date,Merchant,Signed INR,Category,Source\n');
      for (final e in visible) {
        text.writeln(
          '${e.at.toIso8601String().split("T").first},${quoteCell(e.name)},${(e.paise / 100).toStringAsFixed(2)},${quoteCell(e.category)},${quoteCell(e.source)}',
        );
      }
      await picker.saveBackupFile(
        suggestedName: 'Folio.csv',
        content: text.toString(),
      );
      return;
    }
    final raw = await picker.openBackupFile();
    if (raw == null || !mounted) return;
    final data = readCsv(raw);
    final map = await fields(
      context,
      'Column numbers starting at 1\n${data.first.take(10).join(" / ")}',
      ['Date YYYY-MM-DD', 'Merchant', 'Signed INR'],
      initial: ['1', '2', '3'],
    );
    if (map == null || !mounted) return;
    final ids = map.map((s) => int.parse(s) - 1).toList();
    final rows = ledger.preview(data, ids[0], ids[1], ids[2]);
    if (!await agree(
      context,
      '${rows.length} history rows',
      'Exact file repeats are skipped. Bank balances stay unchanged. Check for entries already recorded elsewhere.\n${rows.take(10).map((e) => "${day(e.date)} ${e.label} ${money(e.amount)}").join("\n")}',
      'Import',
    )) {
      return;
    }
    final count = await ledger.import(rows);
    if (mounted) {
      FolioToast.info(
        context,
        '$count added, ${rows.length - count} repeats skipped',
      );
    }
  }

  void search(String s) {
    hint = '';
    limit = 80;
    term = s;
    if (widget.ask) {
      final q = Question.parse(s, DateTime.now());
      if (RegExp('shortfall|after emi', caseSensitive: false).hasMatch(s)) {
        final p = ref.read(portfolioProvider).value;
        hint = p == null || p.buffer == null
            ? 'Missing balance information.'
            : 'Cash after all bills and reserve ${money(p.buffer!)}. ${p.firstGap == null ? "No projected gap" : "First gap ${day(p.firstGap!.date)}"}\n${p.events.map((e) => "${day(e.date)} ${p.label(e)} ${money(e.amount)}").join("\n")}';
        setState(() {});
        return;
      }
      if (q == null) {
        setState(
          () => hint = 'I can check food spending last month, salary, card fees, subscriptions, spending at a merchant or upcoming shortfalls.',
        );
        return;
      }
      term = q.term;
      from = q.from;
      to = q.to;
      limit = 5000;
    }
    refresh();
  }

  @override
  Widget build(BuildContext context) {
    final demo = ref.watch(demoModeProvider);
    final style = Theme.of(context).textTheme.bodyMedium!.tabular;
    return Scaffold(
      appBar: AppBar(title: Text(widget.ask ? 'Ask Folio' : 'Activity')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: FolioSpacing.md),
              child: TextField(
                onSubmitted: search,
                onChanged: widget.ask ? null : search,
                decoration: InputDecoration(
                  labelText: widget.ask
                      ? 'Ask offline and press enter'
                      : 'Merchant, account, source, amount or category',
                  suffixIcon: widget.ask
                      ? null
                      : IconButton(
                          tooltip: 'Date range',
                          icon: const Icon(LucideIcons.calendar),
                          onPressed: () async {
                            final range = await showDateRangePicker(
                              context: context,
                              firstDate: DateTime(1970),
                              lastDate: DateTime.now(),
                            );
                            if (!mounted || range == null) return;
                            from = range.start;
                            to = range.end.add(const Duration(days: 1));
                            refresh();
                          },
                        ),
                ),
              ),
            ),
            if (hint.isNotEmpty)
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Text(hint, style: style),
                ),
              )
            else if (widget.ask && term.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Try food spending last month or upcoming shortfalls. Answers use local entries only.',
                ),
              )
            else
              Expanded(
                child: FutureBuilder<List<Entry>>(
                  future: results,
                  builder: (context, s) {
                    if (s.hasError) {
                      return TextButton(
                        onPressed: refresh,
                        child: const Text('Activity unavailable. Retry'),
                      );
                    }
                    if (!s.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final rows = s.data!, stats = Breakdown(rows);
                    return ListView.builder(
                      itemCount: rows.length + 2,
                      padding: const EdgeInsets.all(16),
                      itemBuilder: (c, i) {
                        if (i == 0) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!widget.ask)
                                Wrap(
                                  children: [
                                    for (final credit in [false, true])
                                      TextButton(
                                        onPressed: () => run(
                                          () =>
                                              addCashEntry(context, db, credit),
                                        ),
                                        child: Text(
                                          credit
                                              ? '+ Cash income'
                                              : '+ Cash expense',
                                        ),
                                      ),
                                    TextButton(
                                      onPressed: () => run(rules),
                                      child: const Text('Local rules'),
                                    ),
                                    if (!demo)
                                      for (final export in [false, true])
                                        TextButton(
                                          onPressed: () =>
                                              run(() => csv(export, rows)),
                                          child: Text(
                                            export
                                                ? 'Export CSV'
                                                : 'Import CSV',
                                          ),
                                        ),
                                  ],
                                ),
                              Text(
                                '${rows.length} loaded \u00B7 ${term.isEmpty ? "All sources" : term} ${from == null ? "" : "${day(from!)} to ${day(to!.subtract(const Duration(days: 1)))}"}',
                                style: style,
                              ),
                              if (rows.isEmpty)
                                const Text('No matching activity.')
                              else ...[
                                Text(
                                  'Income ${money(stats.income)}\nGross spending ${money(stats.gross)} \u00B7 Net ${money(stats.net)}\nSavings rate ${stats.savings == null ? "unavailable" : '${(100 * stats.savings!).toStringAsFixed(1)}%'}',
                                  style: style,
                                ),
                                ExpansionTile(
                                  title: const Text('Spending calendar'),
                                  trailing: const Icon(LucideIcons.calendar),
                                  children: [
                                    Wrap(
                                      spacing: 4,
                                      runSpacing: 4,
                                      children: [
                                        for (final d
                                            in rows
                                                .map(
                                                  (r) =>
                                                      DateUtils.dateOnly(r.at),
                                                )
                                                .toSet())
                                          Builder(
                                            builder: (context) {
                                              final entries = rows
                                                  .where(
                                                    (r) => DateUtils.isSameDay(
                                                      r.at,
                                                      d,
                                                    ),
                                                  )
                                                  .toList();
                                              final gross = Breakdown(entries)
                                                  .gross;
                                              return ActionChip(
                                                backgroundColor:
                                                    Theme.of(
                                                      context,
                                                    ).colorScheme.primary.withValues(
                                                      alpha:
                                                          (gross /
                                                                  (stats.gross ==
                                                                          0
                                                                      ? 1
                                                                      : stats
                                                                            .gross))
                                                              .clamp(.06, .34),
                                                    ),
                                                label: Text(
                                                  '${day(d)}  ${money(gross)}',
                                                  style: style,
                                                ),
                                                onPressed: () => showDialog<void>(
                                                  context: context,
                                                  builder: (ctx) => SimpleDialog(
                                                    title: Text(day(d)),
                                                    children: [
                                                      for (final r in entries)
                                                        ListTile(
                                                          title: Text(
                                                            '${r.name}  ${money(r.paise)}',
                                                            style: style,
                                                          ),
                                                          subtitle: Text(
                                                            r.category,
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                                for (final e
                                    in (stats.merchants.entries.toList()..sort(
                                          (a, b) => b.value.compareTo(a.value),
                                        ))
                                        .take(3))
                                  Text(
                                    '${e.key}  ${money(e.value)}',
                                    style: style,
                                  ),
                                if (rows.length == limit)
                                  const Text(
                                    'Partial totals. Load more for older records.',
                                  ),
                                const Divider(),
                              ],
                            ],
                          );
                        }
                        if (i == rows.length + 1) {
                          return rows.length < limit
                              ? const SizedBox.shrink()
                              : TextButton(
                                  onPressed: () {
                                    limit += 80;
                                    refresh();
                                  },
                                  child: const Text('Load more'),
                                );
                        }
                        final e = rows[i - 1];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          onTap: widget.ask ? null : () => run(() => edit(e)),
                          title: Text(
                            '${e.name.isEmpty ? e.flow : e.name}  ${money(e.paise)}',
                            style: style,
                          ),
                          subtitle: Text(
                            '${day(e.at)} \u00B7 ${e.category} \u00B7 ${e.account} \u00B7 ${e.source}',
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
