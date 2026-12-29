import 'package:drift/drift.dart'
    show BooleanExpressionOperators, ComparableExpr;
import 'package:flutter/services.dart';
import 'package:flutter_motion_kit/flutter_motion_kit.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/platform_channel_service.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/ui/folio_toast.dart';
import '../../../core/ui/money_controls.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/money.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/folio_providers.dart';

class UpiPaySheet extends ConsumerStatefulWidget {
  const UpiPaySheet({
    super.key,
    required this.card,
    required this.remainingAmount,
    this.log = false,
  });
  final CreditCardEntry card;
  final double remainingAmount;
  final bool log;

  static Future<void> show(
    BuildContext context, {
    required CreditCardEntry card,
    required double remainingAmount,
    bool log = false,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.folioSurface,
    builder: (_) =>
        UpiPaySheet(card: card, remainingAmount: remainingAmount, log: log),
  );

  @override
  ConsumerState<UpiPaySheet> createState() => _PayState();
}

class _PayState extends ConsumerState<UpiPaySheet> with WidgetsBindingObserver {
  late bool logging = widget.log;
  final custom = TextEditingController(), note = TextEditingController();
  int selection = 0;
  int? bank;
  MoneyReceipt? receipt;
  DateTime date = DateTime.now();
  bool busy = false, awaitingReturn = false, returned = false;
  List<UpiAppInfo> apps = [];
  CreditCardEntry get card => widget.card;
  double get full => Money.exact(widget.remainingAmount);
  double get minimum =>
      Money.remaining(card.minDue, card.paidAmount).clamp(0.0, full);
  double get amount => switch (selection) {
    0 => full,
    1 => minimum,
    _ => double.tryParse(custom.text) ?? 0,
  };
  bool get valid =>
      amount > 0 &&
      amount <= full &&
      amount.isFinite &&
      (selection != 2 || RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(custom.text));
  String get vpa => card.billPayVpa?.trim() ?? '';
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadApps();
  }

  Future<void> _loadApps() async {
    try {
      final installed = await ref
          .read(upiQuickPayServiceProvider)
          .getInstalledApps();
      if (mounted) setState(() => apps = installed);
    } on PlatformException {
      /* System chooser remains available. */
    } on MissingPluginException {
      /* No Android host. */
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    custom.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && awaitingReturn) {
      setState(() {
        awaitingReturn = false;
        returned = true;
        logging = true;
        date = DateTime.now();
      });
    }
  }

  Future<void> copy(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (mounted) FolioToast.info(context, 'Copied $value');
  }

  Future<void> launch({String? package, bool direct = false}) async {
    if (!valid || busy) return;
    if (ref.read(demoModeProvider)) {
      FolioToast.info(context, 'External payments are disabled in demo mode.');
      return;
    }
    setState(() => busy = true);
    try {
      final service = ref.read(upiQuickPayServiceProvider);
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Review handoff'),
          content: Text(
            direct
                ? 'Send \u20B9${Money.edit(amount)} and the payee $vpa to the app you choose. Verify the recipient there. The chosen app controls these details.'
                : 'Open ${package ?? "a payment app"} without sharing payment details. Check the bill there.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Continue'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      if (!mounted) return;
      final ok = direct
          ? await service.launchPay(
              vpa: vpa,
              bankName: card.bankName,
              amount: amount,
              last4: card.last4,
            )
          : await service.launchAppOnly(packageName: package);
      if (!mounted) return;
      if (!ok) throw StateError('Unavailable');
      awaitingReturn = true;
    } catch (_) {
      if (mounted) {
        FolioToast.error(
          context,
          'Could not open the app. Copy the amount and pay in your bank app.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> save() async {
    if (!valid || busy) return;
    setState(() => busy = true);
    try {
      int? existing;
      String source = 'None';
      if (bank != null) {
        final db = ref.read(appDatabaseProvider);
        final rows =
            await (db.select(db.bankTransactions)..where(
                  (t) =>
                      t.accountId.equals(bank!) &
                      t.direction.equals('debit') &
                      t.amount.equals(Money.paise(amount)) &
                      t.txDate.isBiggerOrEqualValue(
                        card.activeStatementDate ?? DateTime(1970),
                      ),
                ))
                .get();
        final account = await (db.select(
          db.bankAccounts,
        )..where((b) => b.id.equals(bank!))).getSingle();
        if (!mounted) return;
        source = '\u2022\u2022 ${account.last4}';
        final choice = await showDialog<int>(
          context: context,
          builder: (ctx) => SimpleDialog(
            title: Text('Bill left \u20B9${Money.edit(full - amount)}'),
            children: [
              for (final row in rows)
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(ctx, row.id),
                  child: Text(
                    'Link ${row.counterparty} on ${row.txDate.toString().split(" ").first}. Balance unchanged.',
                  ),
                ),
              SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, 0),
                child: Text(
                  'Record missing debit. ${account.balanceKnown == false ? "Balance unknown" : "New balance \u20B9${Money.edit(account.currentBalance - amount)}"}',
                ),
              ),
              SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
            ],
          ),
        );
        if (!mounted || choice == null) return;
        if (choice != 0) existing = choice;
      }
      final ok = await ref
          .read(folioRepositoryProvider)
          .recordPayment(
            card,
            amount: amount,
            paidAt: date,
            bankId: bank,
            existingDebitId: existing,
            note: note.text,
            remindersEnabled: ref.read(appSettingsProvider).remindersEnabled,
          );
      if (!mounted) return;
      if (!ok) {
        FolioToast.warning(
          context,
          'Check the current bill, amount and payment date.',
        );
        return;
      }
      HapticFeedback.selectionClick();
      setState(
        () => receipt = MoneyReceipt(
          title: 'Payment recorded',
          amount: amount,
          subtitle: card.bankName,
          progressLabel: 'Cycle paid',
          progress: (card.paidAmount + amount) / (card.paidAmount + full),
          rows: [
            ReceiptSummaryRow(
              label: 'Card',
              value: '\u2022\u2022 ${card.last4}',
            ),
            ReceiptSummaryRow(label: 'Bank', value: source),
            ReceiptSummaryRow(
              label: 'Bill left',
              value: CurrencyFormatter.formatInr(Money.remaining(full, amount)),
            ),
          ],
        ),
      );
    } catch (_) {
      if (mounted) {
        FolioToast.error(
          context,
          'Could not confirm. Check Payments This Cycle before retrying.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> pickDate() async {
    final now = DateTime.now();
    final first = card.activeStatementDate ?? DateTime(2000);
    if (first.isAfter(now)) return;
    final chosen = await showDatePicker(
      context: context,
      firstDate: first,
      lastDate: now,
      initialDate: date,
    );
    if (chosen != null && mounted) setState(() => date = chosen);
  }

  @override
  Widget build(BuildContext context) {
    if (receipt != null) return receipt!;
    final banks = ref.watch(bankAccountsProvider).value ?? <BankAccountEntry>[];
    final type = Theme.of(context).textTheme;
    final can = valid && !busy;
    final selected = banks.indexWhere((b) => b.id == bank);
    final payLabel = valid
        ? 'Pay ${CurrencyFormatter.formatInr(amount)}'
        : 'Pay';

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${card.bankName}  \u2022\u2022 ${card.last4}',
              style: type.titleMedium!.tabular,
            ),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: false, label: Text('Pay Bill')),
                ButtonSegment(value: true, label: Text('Log Payment')),
              ],
              selected: {logging},
              onSelectionChanged: busy
                  ? null
                  : (v) => setState(() => logging = v.single),
            ),
            const SizedBox(height: 16),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                valid ? '\u20B9${amount.toStringAsFixed(2)}' : 'Enter amount',
                style: type.displaySmall!.tabular,
              ),
            ),
            Wrap(
              spacing: 6,
              children: [
                for (final i in [0, if (minimum > 0) 1, 2])
                  ChoiceChip(
                    showCheckmark: false,
                    label: Text(
                      [
                        'Full Due \u20B9${Money.edit(full)}',
                        'Min Due \u20B9${Money.edit(minimum)}',
                        'Custom',
                      ][i],
                      style: type.labelMedium!.tabular,
                    ),
                    selected: selection == i,
                    onSelected: busy
                        ? null
                        : (_) => setState(() => selection = i),
                  ),
              ],
            ),
            if (selection == 2) ...[
              TextField(
                controller: custom,
                keyboardType: TextInputType.none,
                enabled: !busy,
                style: type.titleLarge!.tabular,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Amount',
                  prefixText: '\u20B9 ',
                  errorText: valid
                      ? null
                      : 'Enter up to \u20B9${Money.edit(full)} with at most 2 decimals',
                ),
              ),
              IgnorePointer(
                ignoring: busy,
                child: MoneyControls(
                  controller: custom,
                  limit: full,
                  onChanged: () => setState(() {}),
                ),
              ),
              if (!logging && vpa.isNotEmpty)
                Text('Verify $vpa and the recipient in your UPI app.'),
              if (!logging)
                FilledButton(
                  onPressed: can ? () => launch(direct: vpa.isNotEmpty) : null,
                  child: Text(payLabel, style: type.labelLarge!.tabular),
                ),
            ],
            const SizedBox(height: 16),
            if (logging) ...[
              if (returned)
                Wrap(
                  children: [
                    TextButton(
                      onPressed: () => setState(() => returned = false),
                      child: const Text('Paid'),
                    ),
                    for (final label in ['Pending', 'Cancelled'])
                      TextButton(
                        onPressed: () {
                          FolioToast.info(context, '$label. Bill left open.');
                          Navigator.pop(context);
                        },
                        child: Text(label),
                      ),
                  ],
                ),
              if (selected >= 0)
                IgnorePointer(
                  ignoring: busy,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: 330,
                      child: WalletPocketCarousel(
                        selectedIndex: selected,
                        onSelected: (i) => setState(() => bank = banks[i].id),
                        accentColor: context.folioAccent,
                        cards: [
                          for (final b in banks)
                            WalletPocketCard(
                              id: b.id.toString(),
                              title: b.bankName,
                              subtitle: b.accountNickname,
                              last4: b.last4,
                              gradientColors: const [
                                FolioColors.darkTextMuted,
                                FolioColors.darkSurfaceHighest,
                              ],
                              badgeLabel: 'Bank',
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              DropdownButtonFormField<int>(
                key: ValueKey(bank),
                isExpanded: true,
                initialValue: bank != null && banks.any((b) => b.id == bank)
                    ? bank
                    : 0,
                decoration: const InputDecoration(labelText: 'Paid from'),
                items: [
                  const DropdownMenuItem(
                    value: 0,
                    child: Text('No bank deduction'),
                  ),
                  for (final b in banks)
                    DropdownMenuItem(
                      value: b.id,
                      child: Text(
                        '${b.bankName} \u2022\u2022 ${b.last4}',
                        style: type.bodyMedium!.tabular,
                      ),
                    ),
                ],
                onChanged: busy
                    ? null
                    : (id) => setState(() => bank = id == 0 ? null : id),
              ),
              if (bank != null)
                const Text(
                  'Only deduct if this debit is missing from your balance.',
                ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(LucideIcons.calendar),
                title: const Text('Payment date'),
                trailing: Text(
                  MaterialLocalizations.of(context).formatMediumDate(date),
                  style: type.bodyMedium!.tabular,
                ),
                onTap: pickDate,
              ),
              TextField(
                controller: note,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Reference or note (optional)',
                  helperText: 'Omit sensitive account details.',
                ),
              ),
              FilledButton(
                onPressed: can && !returned ? save : null,
                child: const Text('Record payment'),
              ),
            ] else ...[
              if (vpa.isNotEmpty && selection != 2) ...[
                Text('Verify $vpa and the recipient in your UPI app.'),
                FilledButton(
                  onPressed: can ? () => launch(direct: true) : null,
                  child: const Text('Open UPI App'),
                ),
                const Divider(height: 28),
              ],
              Text('Quick Pay via App', style: type.titleMedium),
              const Text(
                'Choose credit card bill payment in your app and verify the bill there.',
              ),
              Wrap(
                children: [
                  TextButton(
                    onPressed: can
                        ? () => copy(amount.toStringAsFixed(2))
                        : null,
                    child: const Text('Copy Amount'),
                  ),
                  TextButton(
                    onPressed: () => copy(card.last4),
                    child: const Text('Copy Last 4'),
                  ),
                ],
              ),
              if (apps.isEmpty && selection != 2)
                OutlinedButton(
                  onPressed: can ? () => launch() : null,
                  child: const Text('Choose payment app'),
                ),
              for (final app in apps)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(app.appName),
                  trailing: const Icon(LucideIcons.arrowUpRight),
                  onTap: can ? () => launch(package: app.packageName) : null,
                ),
            ],
          ],
        ),
      ),
    );
  }
}
