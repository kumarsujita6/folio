import '../v4/bill_calendar_screen.dart';
import '../v4/premium.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_motion_kit/flutter_motion_kit.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion/folio_tactile_ui.dart';
import '../../core/motion/folio_transitions.dart';
import '../../core/theme/folio_colors.dart';
import '../../core/theme/folio_tactile_theme.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/ui/account_picker.dart';
import '../../core/ui/folio_floating_dock.dart';
import '../../core/ui/folio_toast.dart';
import '../../core/ui/money_controls.dart';
import '../../core/ui/privacy_curtain.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/db/app_database.dart';
import '../../data/providers/folio_providers.dart';
import '../banks/screens/bank_detail_screen.dart';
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
import '../standard/ledger.dart';
import '../standard/planning.dart';
import '../statements/statement_import_coordinator.dart';
import 'plot.dart';
import 'portfolio.dart';

String _money(int paise) => CurrencyFormatter.formatInr(paise / 100);
String _signedMoney(int paise) {
  final sign = paise > 0
      ? '+'
      : paise < 0
      ? '-'
      : '';
  return '$sign${_money(paise.abs())}';
}

String _compact(int paise) => CurrencyFormatter.formatCompact(paise / 100);
String _day(DateTime day) => DateFormat('d MMM').format(day);
String _percent(double? u) =>
    u == null ? '\u2014' : '${(u * 100).toStringAsFixed(1)}%';

final _recentEntries = StreamProvider.autoDispose<List<Entry>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final ledger = Ledger(db);
  return db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          db.standardRecords,
          db.cardTransactions,
          db.bankTransactions,
          db.creditCards,
          db.bankAccounts,
          db.paymentHistory,
        },
      )
      .watch()
      .asyncMap((_) => ledger.page(limit: 3));
});

class Dashboard extends ConsumerStatefulWidget {
  const Dashboard({
    super.key,
    this.insights = false,
    this.demo = false,
    this.profile = "Personal",
  });
  final bool insights, demo;
  final String profile;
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
    Navigator.push(context, FolioSmoothRoute<void>(builder: (_) => screen));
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
  FolioTactilePalette get palette => FolioTactilePalette.of(context);
  TextStyle get figure =>
      type.titleSmall!.tabular.copyWith(color: palette.textPrimary);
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
                if (!widget.insights) ...[
                  const FolioBrandMark(size: 28),
                  const SizedBox(width: FolioSpacing.xs),
                ],
                Expanded(
                  child: widget.insights
                      ? Text('Insights', style: type.headlineSmall)
                      : Text(
                          widget.profile == 'Personal'
                              ? 'Folio'
                              : widget.profile,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.headlineSmall!.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                          ),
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
                    icon: const Icon(LucideIcons.eyeOff, size: 20),
                  ),
                if (!widget.demo)
                  IconButton.filledTonal(
                    tooltip: 'Settings',
                    icon: const Icon(LucideIcons.settings, size: 20),
                    onPressed: () => open(const SettingsScreen()),
                  ),
              ],
            ),
            if (widget.insights) links(),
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
    return TactileSquircleActionRow(
      items: [
        TactileActionItem(
          label: 'Pay Bill',
          icon: LucideIcons.creditCard,
          isPrimary: true,
          onTap: () => payBill(p),
        ),
        TactileActionItem(
          label: 'Add Spend',
          icon: LucideIcons.plus,
          onTap: () => quickEntry(p, transfer: false),
        ),
        TactileActionItem(
          label: 'Transfer',
          icon: LucideIcons.arrowLeftRight,
          onTap: () => quickEntry(p, transfer: true),
        ),
        TactileActionItem(
          label: 'Import PDF',
          icon: LucideIcons.fileText,
          onTap: () => StatementImportCoordinator.pickAndImport(context, ref),
        ),
      ],
    );
  }

  Future<void> bankDetails(Portfolio p) async {
    if (p.banks.isEmpty) {
      await BankFormSheet.show(context);
      return;
    }
    final id = await pickAccount(
      context,
      p.banks,
      title: 'Bank accounts',
      emptyChoice: 'Add bank',
    );
    if (!mounted || id == null) return;
    if (id == 0) {
      await BankFormSheet.show(context);
    } else {
      open(BankDetailScreen(accountId: id));
    }
  }

  Widget links() => Padding(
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
                child: FittedBox(fit: BoxFit.scaleDown, child: Text(entry.key)),
              ),
            ),
        ],
      ),
    ),
  );

  Widget recentActivity() {
    final entries = ref.watch(_recentEntries);
    void viewAll() => open(const ActivityScreen());
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Text('Recent Activity', style: type.titleMedium)),
            TextButton(
              onPressed: viewAll,
              child: Text(
                'View all',
                style: TextStyle(
                  color: context.folioAccent,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        ...entries.when(
          loading: () => [const LinearProgressIndicator()],
          error: (_, _) => [
            TextButton(
              onPressed: () => ref.invalidate(_recentEntries),
              child: const Text('Retry activity'),
            ),
          ],
          data: (rows) => [
            if (rows.isEmpty) small('No activity recorded yet'),
            for (final entry in rows)
              TactileActivityRow(
                icon: entry.flow == 'settlement'
                    ? LucideIcons.arrowLeftRight
                    : entry.paise > 0
                    ? LucideIcons.arrowDownLeft
                    : LucideIcons.arrowUpRight,
                iconBg: context.folioSurface2,
                iconColor: context.folioTextPrimary,
                title: entry.name,
                subtitle: DateFormat('d MMM \u00B7 h:mm a').format(entry.at),
                amountText: _signedMoney(entry.paise),
                isCredit: entry.paise > 0,
                onTap: viewAll,
              ),
          ],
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
            color: palette.tile,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              FittedBox(child: Text(value, style: figure)),
              const SizedBox(height: 5),
              FittedBox(
                child: Text(
                  name,
                  style: type.bodySmall!.copyWith(color: palette.textMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    void calculation() => showMoneySheet<void>(
      context,
      'See calculation',
      (ctx) => [
        if (buffer != null)
          StatefulBuilder(
            builder: (_, refresh) => Plot(
              kind: PlotKind.coverage,
              values: [p.cash.clamp(0, 0x7fffffffffffffff), p.due],
              labels: [
                'Liquid cash   ${_money(p.cash)}',
                'Total due   ${_money(p.due)}',
              ],
              selected: coverage,
              onSelect: (v) => refresh(() => coverage = v),
            ),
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
                  .map((i) => '${_day(i.at)} ${i.payload} ${_money(i.paise!)}')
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
    );

    final unresolved = pending.isNotEmpty || p.review.isNotEmpty || p.missing.isNotEmpty ||
        p.suggestions>0 || p.cards.any((c)=>c.billSource=='none' && c.totalDue<=0);
    return [
      const SizedBox(height: FolioSpacing.xl),
      ValueListenableBuilder<bool>(
        valueListenable: hiddenVault,
        builder: (_, hidden, _) {
          if (hidden) {
            return Center(
              child: Text(
                '\u2022\u2022\u2022\u2022',
                style: type.displayMedium!.copyWith(color: palette.textPrimary),
              ),
            );
          }
          return OverviewBalance(
            p: p,
            review: unresolved,
            calculation: calculation,
            accounts: () => bankDetails(p),
            onDaysTap: () => showMoneySheet<void>(
              context,
              'Forecast window',
              (ctx) => [
                for (final d in const [7, 15, 30, 90])
                  ListTile(
                    title: Text('$d days'),
                    trailing: p.days == d
                        ? const Icon(LucideIcons.check)
                        : null,
                    onTap: () {
                      Navigator.pop(ctx);
                      window(d);
                    },
                  ),
                ListTile(
                  title: const Text('Custom date'),
                  onTap: () async {
                    Navigator.pop(ctx);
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
              ],
            ),
          );
        },
      ),
      const SizedBox(height: FolioSpacing.xl),
      if (!widget.demo) ...[
        actions(p),
        const SizedBox(height: FolioSpacing.xl),
      ],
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
      if(p.due == 0 && known > 0)
        small(unresolved ? 'No confirmed dues. Check pending bills.' :
          'No payments recorded as due in this period.')
      else if (known == 0)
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
              MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.05,
                child: TactileRadialTickGauge(
                  size: 96,
                  progress: (p.cash / p.due).clamp(0.0, 1.0),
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
                        child: small('$unknown unknown'),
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
      if (!widget.demo && (pending.isNotEmpty || p.suggestions > 0 || p.missingBills.isNotEmpty))
        Padding(
          padding: const EdgeInsets.only(bottom: FolioSpacing.sm),
          child: Material(
            color: context.folioSurface,
            borderRadius: BorderRadius.circular(FolioRadius.md),
            child: InkWell(
              borderRadius: BorderRadius.circular(FolioRadius.md),
              onTap: () => pending.isNotEmpty
                  ? SmsReviewSheet.show(context, updates: pending)
                  : p.suggestions > 0
                  ? open(const DiscoverScreen())
                  : open(const BillCalendarScreen()),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: FolioSpacing.md,
                  vertical: FolioSpacing.sm,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(FolioRadius.md),
                  border: Border.all(
                    color: context.folioWarning.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.circleAlert,
                      size: 16,
                      color: context.folioWarning,
                    ),
                    const SizedBox(width: FolioSpacing.xs),
                    Expanded(
                      child: Text(
                        pending.isNotEmpty
                            ? 'Needs review \u00B7 ${pending.length} pending alerts'
                            : p.suggestions > 0
                            ? 'Check ${p.suggestions} possible bills or payments'
                            : '${p.missingBills.length} expected bill${p.missingBills.length == 1 ? '' : 's'} missing',
                        style: type.bodySmall!.copyWith(
                          color: context.folioTextPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      LucideIcons.chevronRight,
                      size: 16,
                      color: context.folioTextSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      if (!widget.demo && p.suggestions > 0)
        TextButton(
          onPressed: () => open(const DiscoverScreen()),
          child: Text('Check ${p.suggestions} possible bills or payments'),
        ),
      for (final mb in p.missingBills)
        ListTile(
          title: Text('${mb.label} expected'),
          subtitle: Text(
            'Usually around ${_day(mb.expectedDate)}. '
            '${mb.estimatedPaise != null ? 'Estimate ${_money(mb.estimatedPaise!)} (separate from confirmed total).' : 'No amount assumed.'}',
          ),
          onTap: () => mb.cardId != null
              ? open(CardDetailScreen(cardId: mb.cardId!))
              : open(const BillCalendarScreen()),
        ),
      Row(
        children: [
          Expanded(child: title('Next ${p.days} days')),
          TextButton(
            onPressed: () => open(const BillCalendarScreen()),
            child: Text(
              'View all',
              style: TextStyle(
                color: context.folioChampagne,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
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
      recentActivity(),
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
      TextButton(onPressed: calculation, child: const Text('See calculation')),
      links(),
      for (final gap in p.gaps().entries)
        Text(
          '${p.banks.firstWhere((b) => b.id == gap.key).accountNickname} short ${_money(gap.value.$2)} on ${_day(gap.value.$1.date)} for ${p.label(gap.value.$1)}',
          style: type.titleMedium!.tabular,
        ),
    ];
  }

  Widget obligation(Obligation e, DateTime today) {
    if (e.plan != null) {
      return ListTile(
        title: Text(e.plan!.payload, style: figure),
        onTap: ()async{
          final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
            title:const Text('Already paid outside Folio?'),
            content:Text('Remove ${e.plan!.payload} due ${_day(e.date)} from forecasts. This does not change the bank balance.'),
            actions:[
              TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),
              FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Mark paid')),
            ]));
          if(ok!=true||!mounted)return;
          final db=ref.read(appDatabaseProvider);
          final key=e.plan!.kind=='monthly4'?'${e.plan!.token}/${e.date.year}/${e.date.month}':'single/${e.plan!.token}';
          await db.into(db.standardRecords).insertOnConflictUpdate(StandardRecordsCompanion.insert(
            kind:'cleared4',token:key,at:e.date,owner:Value(e.plan!.token)));
          if (!mounted) return;
          FolioToast.success(context, 'Payment marked in plan.');
        },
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < 290 ||
            MediaQuery.textScalerOf(context).scale(1) > 1.25;
        final infoRow = InkWell(
          onTap: details,
          child: Row(
            children: [
              if (!compact)
                Container(
                  width: 44,
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  margin: const EdgeInsets.only(right: FolioSpacing.sm),
                  decoration: BoxDecoration(
                    color: context.folioSurface2,
                    borderRadius: BorderRadius.circular(FolioRadius.sm),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        DateFormat('MMM').format(e.date).toUpperCase(),
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: context.folioTextMuted,
                        ),
                      ),
                      Text(
                        '${e.date.day}'.padLeft(2, '0'),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: d <= 0
                              ? context.folioError
                              : context.folioTextPrimary,
                        ).tabular,
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: figure),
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
            ],
          ),
        );
        final amountWidget = ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 104),
          child: FittedBox(child: Text(_money(e.amount), style: figure)),
        );
        final actionBtn = FilledButton(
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
                    if (context.mounted) {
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
        );
        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              infoRow,
              const SizedBox(height: FolioSpacing.xs),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [amountWidget, actionBtn],
              ),
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: infoRow),
            const SizedBox(width: 8),
            amountWidget,
            const SizedBox(width: 8),
            actionBtn,
          ],
        );
      },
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
      ScenarioPanel(portfolio:p),
      if (p.periods.length >= 2 && p.periods[p.periods.length - 2].spend > 0)
        panel([
          small(
            'Gross card purchases this month so far compared with all of last month (partial month)',
          ),
          Text(
            '${_money(p.periods.last.spend)} \u00B7 ${((p.periods.last.spend / p.periods[p.periods.length - 2].spend - 1) * 100).toStringAsFixed(1)}%',
            style: type.titleLarge!.tabular,
          ),
        ])
      else
        panel([
          small(
            'Month-over-month percentage unavailable until prior-month spend history exists.',
          ),
        ]),
      title('${p.days}-day runway'),
      if (p.buffer == null)
        panel([small('Add a bank balance to forecast your cash.')])
      else
        panel([
          small('Starting cash   ${_money(p.cash)}'),
          const SizedBox(height: 12),
          if(p.runway.every((v)=>v==p.runway.first))
            small('No change projected after known commitments. Expected income is excluded.')
          else Plot(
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
          if(p.runway.any((v)=>v!=p.runway.first)) small(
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
                      style: figure,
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
          Wrap(children:[
            small('Log a purchase or import a statement.'),
            if(!widget.demo) TextButton(onPressed:()=>StatementImportCoordinator.pickAndImport(context,ref),
                child:const Text('Import PDF')),
          ])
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
        const SpendLegend(),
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
