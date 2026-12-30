import 'package:drift/drift.dart' show Value;
import 'package:flutter_motion_kit/flutter_motion_kit.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/folio_colors.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/ui/folio_floating_dock.dart';
import '../../core/ui/folio_toast.dart';
import '../../core/ui/money_controls.dart';
import '../../core/ui/privacy_curtain.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/db/app_database.dart';
import '../../data/providers/folio_providers.dart';
import '../banks/widgets/bank_form_sheet.dart';
import '../cards/domain/billing_cycle_utils.dart';
import '../cards/screens/card_detail_screen.dart';
import '../cards/widgets/card_form_sheet.dart';
import '../cards/widgets/upi_pay_sheet.dart';
import '../loans/emi_action.dart';
import '../loans/screens/loan_detail_screen.dart';
import '../loans/widgets/loan_form_sheet.dart';
import '../settings/screens/settings_screen.dart';
import '../shell/demo_vault.dart';
import '../sms/screens/discover_screen.dart';
import '../sms/widgets/sms_review_sheet.dart';
import '../standard/activity.dart';
import '../standard/planning.dart';
import '../statements/statement_import_coordinator.dart';
import 'plot.dart';
import 'portfolio.dart';

String _money(int paise) => CurrencyFormatter.formatInr(paise / 100);
String _compact(int paise) => CurrencyFormatter.formatCompact(paise / 100);
String _day(DateTime day) => DateFormat('d MMM').format(day);
String _percent(double? u) =>
    u == null ? '\u2014' : '${(u * 100).toStringAsFixed(1)}%';

class Dashboard extends ConsumerStatefulWidget {
  const Dashboard({super.key, this.insights = false, this.demo = false});
  final bool insights, demo;
  @override
  ConsumerState<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends ConsumerState<Dashboard> {
  int runway = 0, category = 0, month = 5, coverage = 0, utilization = 0;
  Future<void> window(int days) async {
    final db = ref.read(appDatabaseProvider);
    await db
        .into(db.standardRecords)
        .insertOnConflictUpdate(
          StandardRecordsCompanion.insert(
            kind: 'window',
            token: 'active',
            at: DateTime.now(),
            paise: Value(days),
          ),
        );
    if (mounted) setState(() => runway = 0);
  }

  void open(Widget screen) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 240);
    Navigator.push(
      context,
      PageRouteBuilder<void>(
        transitionDuration: duration,
        reverseTransitionDuration: duration,
        pageBuilder: (_, _, _) => screen,
        transitionsBuilder: (ctx, animation, _, child) => SlideTransition(
          position: Tween(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(animation.drive(CurveTween(curve: Curves.easeOutCubic))),
          textDirection: Directionality.of(ctx),
          child: ColoredBox(color: ctx.folioScaffold, child: child),
        ),
      ),
    );
  }

  void go(int index, {bool spends = false}) {
    if (index == 1) {
      ref
          .read(cardsFilterProvider.notifier)
          .setMode(
            spends ? CardsFilterMode.unbilledSpends : CardsFilterMode.totalDue,
          );
    }
    ref.read(selectedTabProvider.notifier).setTab(index);
  }

  TextTheme get type => Theme.of(context).textTheme;
  Widget title(String text) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 12),
    child: Text(text, style: type.titleLarge!.tabular),
  );
  Widget small(String text) => Text(
    text,
    style: type.bodySmall!.tabular.copyWith(color: context.folioTextSecondary),
  );
  Widget panel(List<Widget> children) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(FolioSpacing.md),
    decoration: BoxDecoration(
      color: context.folioSurface,
      border: Border.all(color: context.folioBorder),
      borderRadius: BorderRadius.circular(FolioRadius.card),
      boxShadow: Theme.of(context).brightness == Brightness.light
          ? const [
              BoxShadow(
                color: Color(0x07000000),
                blurRadius: 20,
                offset: Offset(0, 6),
              ),
            ]
          : null,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(portfolioProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            FolioFloatingDock.scrollBottomPadding(context),
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.insights ? 'Insights' : 'Overview',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.headlineSmall,
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Ask Folio',
                  icon: const Icon(LucideIcons.messageCircle, size: 20),
                  onPressed: () => open(const ActivityScreen(ask: true)),
                ),
                if (!widget.demo)
                  IconButton.filledTonal(
                    tooltip: 'Hide amounts',
                    onPressed: () => hiddenVault.value = true,
                    icon: const Icon(LucideIcons.eyeOff),
                  ),
                if (!widget.demo)
                  IconButton.filledTonal(
                    tooltip: 'Settings',
                    icon: const Icon(LucideIcons.settings, size: 20),
                    onPressed: () => open(const SettingsScreen()),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: FolioSpacing.sm),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.folioSurface,
                  borderRadius: BorderRadius.circular(FolioRadius.pill),
                  border: Border.all(color: context.folioBorder),
                  boxShadow: context.folioCardShadow,
                ),
                child: Row(
                  children: [
                    for (final entry in <String, Widget>{
                      'Activity': const ActivityScreen(),
                      'Plan': const Planning(),
                      if (!widget.demo) 'Discover': const DiscoverScreen(),
                    }.entries)
                      Expanded(
                        child: TextButton(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                          ),
                          onPressed: () => open(entry.value),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(entry.key),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            ...state.when(
              loading: () => [const LinearProgressIndicator()],
              error: (_, _) => [
                TextButton(
                  onPressed: () => ref.invalidate(portfolioProvider),
                  child: const Text('Unable to read the ledger. Retry'),
                ),
              ],
              data: (p) => widget.insights ? charts(p) : overview(p),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> payBill(Portfolio p) async {
    final bills = {
      for (final card in p.cards)
        card: BillingCycleUtils.resolveCardCycle(
          card,
          now: p.today,
        ).remainingDue,
    }..removeWhere((_, due) => due <= 0);
    if (bills.isEmpty) {
      FolioToast.info(context, 'No outstanding card bills.');
      return;
    }
    final card = bills.length == 1
        ? bills.keys.first
        : await showMoneySheet<CreditCardEntry>(
            context,
            'Choose a bill',
            (ctx) => [
              for (final bill in bills.entries)
                ListTile(
                  leading: const Icon(LucideIcons.creditCard),
                  title: Text(
                    '${bill.key.bankName} \u2022\u2022 ${bill.key.last4}',
                    style: type.titleMedium!.tabular,
                  ),
                  subtitle: Text(
                    CurrencyFormatter.formatInr(bill.value),
                    style: type.bodyMedium!.tabular,
                  ),
                  trailing: const Icon(LucideIcons.chevronRight),
                  onTap: () => Navigator.pop(ctx, bill.key),
                ),
            ],
          );
    if (card != null && mounted) {
      await UpiPaySheet.show(
        context,
        card: card,
        remainingAmount: bills[card]!,
      );
    }
  }

  Future<void> quickEntry(Portfolio p, {required bool transfer}) async {
    try {
      if (transfer) {
        if (p.banks.length < 2) {
          FolioToast.info(
            context,
            'Add two bank accounts to record a transfer.',
          );
          return;
        }
        await planTransfer(context, ref, p);
      } else {
        await addCashEntry(context, ref.read(appDatabaseProvider), false);
      }
    } catch (_) {
      if (mounted) FolioToast.error(context, 'Check the details and amount.');
    }
  }

  Widget actions(Portfolio p) {
    Widget tile(
      String label,
      IconData icon,
      VoidCallback action, {
      bool primary = false,
    }) => Expanded(
      child: TactileActionTile(
        icon: icon,
        label: label,
        onTap: action,
        isPrimary: primary,
        accentColor: context.folioAccent,
        foregroundColor: primary
            ? context.folioOnPrimaryCta
            : context.folioTextPrimary,
        surfaceColor: primary
            ? null
            : context.isDark
            ? context.folioSurface2
            : context.folioSurface,
      ),
    );
    return Row(
      spacing: FolioSpacing.xxs,
      children: [
        tile(
          'Pay Bill',
          LucideIcons.creditCard,
          () => payBill(p),
          primary: true,
        ),
        tile(
          'Add Spend',
          LucideIcons.plus,
          () => quickEntry(p, transfer: false),
        ),
        tile(
          'Transfer',
          LucideIcons.arrowLeftRight,
          () => quickEntry(p, transfer: true),
        ),
        tile(
          'Import PDF',
          LucideIcons.fileText,
          () => StatementImportCoordinator.pickAndImport(context, ref),
        ),
      ],
    );
  }

  List<Widget> overview(Portfolio p) {
    final pending = ref.watch(pendingSmsUpdatesProvider).updates;
    final buffer = p.buffer;
    final unknown = p.banks.where((b) => b.balanceKnown == false).length;
    final known = p.banks.length - unknown;
    final timeline = p.events;
    final color = buffer == null
        ? context.folioTextSecondary
        : context.folioTextPrimary;
    Widget metric(String name, String value, int tab) => Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => go(tab, spends: tab == 1),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          decoration: BoxDecoration(
            color: context.folioSurface2,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              FittedBox(child: Text(value, style: type.titleSmall!.tabular)),
              const SizedBox(height: 5),
              FittedBox(child: small(name)),
            ],
          ),
        ),
      ),
    );
    return [
      if (!widget.demo &&
          p.cards.isEmpty &&
          p.banks.isEmpty &&
          p.events.isEmpty)
        panel([
          Text('Get started', style: type.titleLarge),
          Wrap(
            spacing: 8,
            children: [
              FilledButton(
                onPressed: () => open(const DiscoverScreen()),
                child: const Text('Discover from SMS'),
              ),
              TextButton(
                onPressed: () => DemoVault.show(context),
                child: const Text('Try demo'),
              ),
              TextButton(
                onPressed: () =>
                    StatementImportCoordinator.pickAndImport(context, ref),
                child: const Text('Import statement'),
              ),
            ],
          ),
          small('Set up manually'),
          Wrap(
            children: [
              TextButton(
                onPressed: () => BankFormSheet.show(context),
                child: const Text('Add bank'),
              ),
              TextButton(
                onPressed: () => CardFormSheet.show(context),
                child: const Text('Add card'),
              ),
              TextButton(
                onPressed: () => LoanFormSheet.show(context),
                child: const Text('Add loan'),
              ),
            ],
          ),
        ]),
      SlidingPillTrack(
        labels: const ['14 days', '30 days', 'Custom'],
        selectedIndex: p.days == 14
            ? 0
            : p.days == 30
            ? 1
            : 2,
        allowReselect: true,
        trackColor: context.folioSurface2,
        pillColor: context.folioPrimaryCta,
        activeTextColor: context.folioOnPrimaryCta,
        inactiveTextColor: context.folioTextPrimary,
        onChanged: (index) async {
          if (index != 2) {
            await window(index == 0 ? 14 : 30);
            return;
          }
          final date = await showDatePicker(
            context: context,
            firstDate: p.today.add(const Duration(days: 1)),
            lastDate: p.today.add(const Duration(days: 366)),
          );
          if (date != null && mounted) {
            await window(date.difference(p.today).inDays);
          }
        },
      ),
      if (p.plans.any((e) => e.kind == 'income' && e.at.isAfter(p.today)))
        ActionChip(
          label: const Text('Until payday'),
          onPressed: () => window(
            (p.plans
                    .where((e) => e.kind == 'income' && e.at.isAfter(p.today))
                    .map((e) => e.at.difference(p.today).inDays)
                    .toList()
                  ..sort())
                .first
                .clamp(1, 366),
          ),
        ),
      const SizedBox(height: 12),
      small(
        buffer == null
            ? 'COMMITTED \u00B7 CASH INCOMPLETE'
            : buffer < 0
            ? 'PROJECTED SHORTFALL'
            : 'SAFE TO SPEND',
      ),
      const SizedBox(height: 4),
      ValueListenableBuilder<bool>(
        valueListenable: hiddenVault,
        builder: (context, hidden, _) {
          if (hidden) {
            return Text('\u2022\u2022\u2022\u2022', style: type.displayMedium);
          }
          final amount = (buffer?.abs() ?? p.due) / 100;
          final parts = CurrencyFormatter.formatInr(
            amount,
            forceDecimals: true,
          ).split('.');
          return SplitDecimalAmount(
            value: amount,
            wholeFormattedText: parts.first,
            decimalText: '.${parts.last}',
            wholeStyle: type.displayMedium!.tabular.copyWith(
              letterSpacing: -2,
              fontWeight: FontWeight.w700,
            ),
            decimalStyle: type.headlineSmall!.tabular.copyWith(
              color: context.folioTextSecondary,
            ),
          );
        },
      ),
      const SizedBox(height: FolioSpacing.sm),
      if (!widget.demo) ...[
        actions(p),
        const SizedBox(height: FolioSpacing.md),
      ],
      if (known == 0)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            icon: const Icon(LucideIcons.landmark),
            onPressed: () => go(2),
            label: const Text('Add an account to check coverage'),
          ),
        )
      else
        panel([
          Row(
            spacing: FolioSpacing.sm,
            children: [
              RadialTickGauge(
                size: 68,
                tickLength: 7,
                tickWidth: 2,
                tickCount: 36,
                progress: p.due == 0 ? 1.0 : (p.cash / p.due).clamp(0.0, 1.0),
                activeColor: context.folioAccent,
                centerBuilder: (_, v) => Text(
                  '${(100 * v).round()}%',
                  style: type.labelSmall!.tabular,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    small('Bill coverage \u00B7 ${_money(p.cash)} known'),
                    if (unknown > 0)
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: context.folioSurface2,
                          borderRadius: BorderRadius.circular(FolioRadius.pill),
                        ),
                        child: small(
                          'Incomplete \u00B7 $unknown ${unknown == 1 ? "bank" : "banks"} unknown',
                        ),
                      ),
                    Text(
                      unknown == 0 && p.firstGap != null
                          ? 'First shortfall \u00B7 ${_day(p.firstGap!.date.isBefore(p.today) ? p.today : p.firstGap!.date)} \u00B7 ${p.label(p.firstGap!)}'
                          : 'Committed  ${_money(p.due)}',
                      style: type.titleMedium!.tabular.copyWith(color: color),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ]),
      const SizedBox(height: 12),
      Row(
        children: [
          metric('Utilization', _percent(p.utilization), 3),
          const SizedBox(width: 8),
          metric('Unbilled', _compact(p.unbilled), 1),
          const SizedBox(width: 8),
          metric('Liquid cash', known == 0 ? '\u2014' : _compact(p.cash), 2),
        ],
      ),
      const SizedBox(height: 16),
      if (pending.isNotEmpty)
        FilledButton.tonalIcon(
          icon: const Icon(LucideIcons.inbox),
          label: Text('Review ${pending.length} updates'),
          onPressed: () => SmsReviewSheet.show(context, updates: pending),
        ),
      for (final c in p.cards.where((c) => p.review.contains(c.id)))
        TextButton(
          onPressed: () => open(CardDetailScreen(cardId: c.id)),
          child: Text('Check imported payments \u00B7 ${c.last4}'),
        ),
      ExpansionTile(
        title: const Text('See calculation'),
        trailing: const Icon(LucideIcons.chevronDown),
        children: [
          if (buffer != null)
            Plot(
              kind: PlotKind.coverage,
              values: [p.cash.clamp(0, 0x7fffffffffffffff), p.due],
              labels: [
                'Liquid cash   ${_money(p.cash)}',
                'Total due   ${_money(p.due)}',
              ],
              selected: coverage,
              onSelect: (v) => setState(() => coverage = v),
            ),
          ListTile(
            title: Text(
              'Cash ${_money(p.cash)} less reserve ${_money(p.reserve)} and bills ${_money(p.due)}',
              style: type.bodyMedium!.tabular,
            ),
            subtitle: const Text(
              'Unbilled purchases and expected income are excluded. Missing balances make the projection incomplete.',
            ),
          ),
          for (final b in p.banks)
            ListTile(
              title: Text(b.accountNickname),
              subtitle: Text(
                b.balanceKnown == false
                    ? 'Balance unknown'
                    : '${_money((b.currentBalance * 100).round())} \u00B7 ${b.lastBalanceSource} \u00B7 ${_day(b.balanceUpdatedAt)}',
              ),
            ),
          if (p.income.isNotEmpty)
            ListTile(
              title: Text(
                'With dated income, lowest cash ${_money((p.scenario.toList()..sort()).first)}',
              ),
              subtitle: Text(
                p.income
                    .map(
                      (i) => '${_day(i.at)} ${i.payload} ${_money(i.paise!)}',
                    )
                    .join('\n'),
              ),
            ),
          for (final e in timeline)
            ListTile(
              title: Text('${p.label(e)}  ${_money(e.amount)}'),
              subtitle: Text(
                '${_day(e.date)} \u00B7 ${p.banks.where((b) => b.id == p.funding(e)).firstOrNull?.accountNickname ?? "Unassigned"}',
              ),
            ),
        ],
      ),
      for (final gap in p.gaps().entries)
        Text(
          '${p.banks.firstWhere((b) => b.id == gap.key).accountNickname} short ${_money(gap.value.$2)} on ${_day(gap.value.$1.date)} for ${p.label(gap.value.$1)}',
          style: type.titleMedium!.tabular,
        ),
      title('Next ${p.days} days'),
      if (timeline.isEmpty)
        panel([
          Text(
            p.cards.isEmpty
                ? 'Start with a card or loan'
                : 'No payments due in this period.',
            style: type.titleMedium,
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => go(1),
            child: const Text('Open Wallet'),
          ),
        ])
      else
        panel([
          for (final e in timeline) ...[
            if (e != timeline.first)
              Divider(color: context.folioBorder, height: 28),
            obligation(e, p.today),
          ],
        ]),
    ];
  }

  Widget obligation(Obligation e, DateTime today) {
    if (e.plan != null) {
      return ListTile(
        title: Text(e.plan!.payload),
        subtitle: Text(_day(e.date)),
        trailing: Text(_money(e.amount), style: type.bodyMedium!.tabular),
      );
    }
    final c = e.card, l = e.loan;
    final d = e.date.difference(today).inDays;
    final status = d < 0
        ? '${-d}d overdue'
        : d == 0
        ? 'Today'
        : 'In ${d}d';
    final label = c == null
        ? l!.loanName
        : '${c.bankName} \u2022\u2022 ${c.last4}';
    final future =
        l != null && (e.date.month != today.month || e.date.year != today.year);
    void details() => open(
      c != null
          ? CardDetailScreen(cardId: c.id)
          : LoanDetailScreen(loanId: l!.id),
    );
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: details,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: type.titleSmall!.tabular),
                const SizedBox(height: 4),
                Text(
                  '${_day(e.date)} \u00B7 $status',
                  style: type.labelMedium!.tabular.copyWith(
                    color: d <= 0
                        ? context.folioError
                        : context.folioTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 104),
          child: FittedBox(
            child: Text(_money(e.amount), style: type.titleSmall!.tabular),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            minimumSize: const Size(48, 42),
          ),
          onPressed: future
              ? () async {
                  final input = await fields(
                    context,
                    'Record for ${_day(e.date)}',
                    ['Amount already paid (INR)'],
                    initial: [(e.amount / 100).toString()],
                  );
                  if (input == null || !mounted) return;
                  try {
                    await ref
                        .read(folioRepositoryProvider)
                        .payInstalment(
                          l,
                          e.date,
                          positive(input.first),
                          reminders: ref
                              .read(appSettingsProvider)
                              .remindersEnabled,
                        );
                  } catch (_) {
                    if (mounted) {
                      FolioToast.error(
                        context,
                        'Review the amount and instalment.',
                      );
                    }
                  }
                }
              : () => c != null
                    ? UpiPaySheet.show(
                        context,
                        card: c,
                        remainingAmount: e.amount / 100,
                      )
                    : confirmEmi(
                        context,
                        ref,
                        l!,
                        ref.read(appSettingsProvider).remindersEnabled,
                      ),
          child: Text(
            future
                ? 'Log'
                : c == null
                ? 'Log'
                : 'Pay',
          ),
        ),
      ],
    );
  }

  Widget transaction(CardTransactionEntry tx) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tx.merchant),
              small('${_day(tx.txDate)} \u00B7 ${tx.source.toUpperCase()}'),
            ],
          ),
        ),
        Text(
          CurrencyFormatter.formatInr(tx.amount),
          style: type.bodyMedium!.tabular,
        ),
      ],
    ),
  );
  List<Widget> charts(Portfolio p) {
    final groups = p.categories.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final sum = groups.fold<int>(0, (s, e) => s + e.value);
    final active = groups.isEmpty
        ? null
        : groups[category.clamp(0, groups.length - 1)].key;
    final u = p.utilization;
    final totalFees = p.fees.fold<double>(0, (s, t) => s + t.amount);
    final months = p.periods
        .map((e) => DateFormat('MMM').format(e.month))
        .toList();
    return [
      title('${p.days}-day runway'),
      if (p.buffer == null)
        panel([small('Add a bank balance to forecast your cash.')])
      else
        panel([
          small('Starting cash   ${_money(p.cash)}'),
          const SizedBox(height: 12),
          Plot(
            kind: PlotKind.runway,
            values: p.runway,
            selected: runway.clamp(0, p.days),
            onSelect: (v) => setState(() => runway = v),
            labels: [
              for (int i = 0; i <= p.days; i++)
                '${_day(DateTime(p.today.year, p.today.month, p.today.day + i))}   \u00B7   ${_money(p.runway[i])}',
            ],
            caption: ['Today', 'Day ${p.days ~/ 2}', 'Day ${p.days}'],
          ),
          const SizedBox(height: 12),
          small(
            'Dashed line marks zero. Includes overdue bills and scheduled EMIs. Assumes no income or new purchases.',
          ),
        ]),
      title('Credit utilization'),
      panel([
        if (u == null)
          small('Add a credit limit to see utilization.')
        else ...[
          Plot(
            kind: PlotKind.utilization,
            values: [p.blocked, p.capacity],
            selected: utilization,
            onSelect: (v) => setState(() => utilization = v),
            labels: [
              '${_percent(u)}   \u00B7   ${u < .30
                  ? "Healthy"
                  : u < .7
                  ? "Elevated"
                  : "High"}',
              'Total limit  ${_money(p.capacity)}',
            ],
          ),
          for (final r in p.limits)
            InkWell(
              onTap: () => open(CardDetailScreen(cardId: r.card.id)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${r.card.bankName} \u2022\u2022 ${r.card.last4}   \u00B7   ${_percent(r.used / r.limit)}',
                      style: type.titleSmall!.tabular,
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: (r.used / r.limit).clamp(0, 1),
                      borderRadius: BorderRadius.circular(8),
                      color: context.folioChampagne,
                    ),
                    const SizedBox(height: 6),
                    small(
                      '${_money(r.used)} blocked \u00B7 ${_money(r.limit - r.used)} available${r.estimated ? " (estimated)" : ""}',
                    ),
                  ],
                ),
              ),
            ),
        ],
      ]),
      title('Spend by category'),
      panel([
        small('Six calendar months \u00B7 gross card debits'),
        if (active == null)
          small('Log a purchase or import a statement.')
        else ...[
          Plot(
            kind: PlotKind.categories,
            values: groups.map((e) => e.value).toList(),
            selected: category,
            onSelect: (v) => setState(() => category = v),
            labels: [
              for (final g in groups)
                '${g.key}\n${_money(g.value)}\n${_percent(g.value / sum)}',
            ],
          ),
          for (final g in groups)
            InkWell(
              onTap: () => setState(() => category = groups.indexOf(g)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(g.key)),
                        Text(_money(g.value), style: type.labelLarge!.tabular),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: g.value / sum,
                      color: g.key == active
                          ? context.folioChampagne
                          : context.folioTextSecondary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ],
                ),
              ),
            ),
          const Divider(),
          for (final tx
              in p.transactions.where((t) => t.category == active).take(5))
            transaction(tx),
          if (p.transactions.where((t) => t.category == active).length > 5)
            TextButton(
              onPressed: () => open(
                Scaffold(
                  appBar: AppBar(title: Text(active)),
                  body: Builder(
                    builder: (ctx) {
                      final filtered = p.transactions
                          .where((t) => t.category == active)
                          .toList();
                      return ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: filtered.length,
                        itemBuilder: (_, i) => transaction(filtered[i]),
                      );
                    },
                  ),
                ),
              ),
              child: const Text('View all transactions'),
            ),
        ],
      ]),
      title('Spend and bills'),
      panel([
        small('Gold shows spending. Green shows billed totals.'),
        const SizedBox(height: 12),
        if (p.periods.every((e) => e.billed == 0 && e.spend == 0))
          small('No bills or spending in the last six months.')
        else
          Plot(
            kind: PlotKind.trend,
            values: p.periods.map((e) => e.spend).toList(),
            secondary: p.periods.map((e) => e.billed).toList(),
            selected: month,
            onSelect: (v) => setState(() => month = v),
            caption: months,
            labels: [
              for (final e in p.periods)
                '${DateFormat('MMM').format(e.month)}   ${_money(e.spend)} spent \u00B7 ${_money(e.billed)} billed',
            ],
          ),
      ]),
      title('Fees and charges'),
      panel([
        small('Six months \u00B7 flagged charges including GST and interest'),
        if (p.fees.isEmpty)
          const Text('No charges detected.')
        else ...[
          Text(
            CurrencyFormatter.formatInr(totalFees),
            style: type.headlineSmall!.tabular,
          ),
          for (final tx in p.fees) transaction(tx),
        ],
      ]),
    ];
  }
}
