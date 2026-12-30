import '../../v4/review_panel.dart';
import 'package:drift/drift.dart'
    show BooleanExpressionOperators, Value, OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../core/services/platform_channel_service.dart';
import '../../../core/theme/folio_tokens.dart';
import '../../../core/ui/folio_toast.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/folio_providers.dart';
import '../../cards/widgets/card_form_sheet.dart';
import '../../loans/widgets/loan_form_sheet.dart';
import '../domain/discovery.dart';
import '../widgets/sms_review_sheet.dart';
import '../../standard/activity.dart' show agree;

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});
  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverState();
}

class _DiscoverState extends ConsumerState<DiscoverScreen> {
  int days = 90;
  bool automaticBills=false;
  bool busy = false,
      cancel = false,
      live = false,
      settlement = false,
      emi = false;
  String? message;
  int last = 0;
  Map<String, dynamic>? scanMeta;
  final selected = <String>{};
  late final db = ref.read(appDatabaseProvider);
  late final service = Discovery(db, ref.read(folioRepositoryProvider));
  late final items =
      (db.select(db.standardRecords)
            ..where(
              (r) => r.kind.equals('evidence') & r.status.equals('unmatched'),
            )
            ..orderBy([(r) => OrderingTerm.desc(r.at)]))
          .watch();
  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    automaticBills=await service.billAutomation();
    settlement = await service.automaticSettlement();
    emi = await service.automaticSettlement(emi: true);
    if (!mounted) return;
    final time = await ref
        .read(settingsServiceProvider)
        .readLastSmsScanTimestamp();
    final meta = await service.lastScanMeta('history-$days');
    try {
      live = await PlatformChannelService.live();
    } catch (_) {
      live = false;
    }
    if (mounted) {
      setState(() {
        last = time;
        scanMeta = meta;
      });
    }
  }

  Future<void> run(bool restart) async {
    setState(() {
      busy = true;
      cancel = false;
      message = 'Checking access';
    });
    try {
      final platform = ref.read(platformChannelProvider),
          settings = ref.read(settingsServiceProvider);
      if (!await platform.requestSmsPermission()) {
        message =
            'Access denied. Manual setup and PDF import remain available.';
        return;
      }
      if (!mounted) return;
      await ref.read(appSettingsProvider.notifier).setSmsSyncEnabled(true);
      final stats = await service.scan(
        read: platform.readInboxSmsSince,
        allowed: () async =>
            mounted && !cancel && await settings.readSmsSyncEnabled(),
        since: days == 0
            ? 0
            : DateTime.now()
                  .subtract(Duration(days: days))
                  .millisecondsSinceEpoch,
        restart: restart,
        scope: 'history-$days',
        progress: (n, m) {
          if (mounted) setState(() => message = '$n scanned, $m recognised');
        },
      );
      if (stats.complete) {
        await settings.writeLastSmsScanTimestamp(
          DateTime.now().millisecondsSinceEpoch,
        );
      }
      await service.recordScanMeta(
        scope: 'history-$days',
        stats: stats,
        rangeDays: days,
      );
      message = stats.complete
          ? (stats.scanned == 0
                ? 'No messages in this range after the checkpoint.'
                : '${stats.scanned} scanned, ${stats.identified} identified, ${stats.scanned - stats.identified} ignored or unsupported.')
          : 'Partial scan paused. Resume from the last completed page.';
      if (mounted) {
        ref.invalidate(pendingSmsUpdatesProvider);
        await refresh();
      }
    } catch (_) {
      await service.recordScanMeta(
        scope: 'history-$days',
        stats: (scanned: 0, identified: 0, complete: false),
        rangeDays: days,
        failureCode: 'scan_interrupted',
      );
      message = 'Scan interrupted. Check SMS access and resume.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> confirm(Map<String, List<StandardRow>> groups) async {
    setState(() => busy = true);
    try {
      await service.confirm(
        groups,
        reminders: ref.read(appSettingsProvider).remindersEnabled,
      );
      if (mounted) {
        ref.invalidate(pendingSmsUpdatesProvider);
        selected.clear();
        FolioToast.info(
          context,
          'Confirmed exact matches. Check unresolved items below.',
        );
      }
    } catch (_) {
      if (mounted) {
        FolioToast.error(context, 'No changes saved. Check account details.');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider),
        prefs = ref.read(appSettingsProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Discover from SMS')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(FolioSpacing.md),
          children: [
            const Text(
              'Folio scans inbox messages locally for financial alerts. It saves structured dates, amounts, masked tails and fingerprints in your encrypted vault. No raw messages are stored. Discovery queues matches for review. Only confirm accounts you own.',
            ),
            const Text(
              'Turn off access here to stop scans and queued work. Remove suggestions below or clear the vault in Settings. Android may restrict delivery.',
            ),
            DropdownButtonFormField<int>(
              initialValue: days,
              items: [
                for (final n in [30, 90, 365, 0])
                  DropdownMenuItem(
                    value: n,
                    child: Text(
                      n == 0 ? 'All accessible history' : 'Last $n days',
                    ),
                  ),
              ],
              onChanged: busy ? null : (n) => setState(() => days = n!),
            ),
            if (busy) ...[
              const LinearProgressIndicator(),
              TextButton(
                onPressed: () => cancel = true,
                child: const Text('Pause scan'),
              ),
            ] else
              Wrap(
                spacing: 8,
                children: [
                  FilledButton(
                    onPressed: () => run(false),
                    child: const Text('Allow & resume'),
                  ),
                  TextButton(
                    onPressed: () => run(true),
                    child: const Text('Rescan period'),
                  ),
                ],
              ),
            if (message != null) Text(message!),
            Text(
              last == 0
                  ? 'No completed scan'
                  : 'Last completed ${DateFormat.yMMMd().add_jm().format(DateTime.fromMillisecondsSinceEpoch(last))}',
            ),
            if (scanMeta != null)
              Padding(
                padding: const EdgeInsets.only(top: FolioSpacing.xs),
                child: Text(
                  'Range: ${scanMeta!['rangeDays'] == 0 ? 'All history' : 'Last ${scanMeta!['rangeDays']}d'}'
                  ' \u00B7 Status: ${scanMeta!['status'] == 'partial' ? 'Partial scan' : scanMeta!['status']}'
                  ' \u00B7 Ignored: ${scanMeta!['ignored']}'
                  ' \u00B7 Unresolved: ${scanMeta!['unresolved']}'
                  '${scanMeta!['failure'] != null ? ' \u00B7 Last failure: ${scanMeta!['failure']}' : ''}',
                  style: Theme.of(context).textTheme.bodySmall?.tabular,
                ),
              ),
            if (settings.smsSyncEnabled) ...[
              SwitchListTile(
                title: const Text('Live tracking'),
                subtitle: const Text(
                  'Receive SMS signals and check recent alerts after unlock.',
                ),
                value: live,
                onChanged: (on) async {
                  try {
                    if (on && !await PlatformChannelService.requestLive()) {
                      if (mounted) {
                        FolioToast.info(this.context, 'Live permission denied');
                      }
                      return;
                    }
                    await PlatformChannelService.live(on);
                    await refresh();
                  } catch (_) {
                    if (mounted) {
                      FolioToast.error(
                        this.context,
                        'Live tracking unavailable',
                      );
                    }
                  }
                },
              ),
              SwitchListTile(
                title: const Text('Post exact matches on catch-up'),
                subtitle: const Text(
                  'Only confirmed instruments. Repayments require separate consent.',
                ),
                value: settings.smsAutoApplyUpdates,
                onChanged: (v) async {
                  if (!v) {
                    await service.setBillAutomation(false);
                    automaticBills=false;
                    await service.setSettlement(false);
                    await service.setSettlement(false, emi: true);
                    emi = false;
                    settlement = false;
                  }
                  await prefs.setSmsAutoApplyUpdates(v);
                },
              ),
              if (settings.smsAutoApplyUpdates)
                SwitchListTile(
                  title:const Text('Fill missing card bills'),
                  subtitle:const Text('Only for empty cards with a matching schedule. Never marks a payment paid.'),
                  value:automaticBills,
                  onChanged:(v)async{
                    if (v &&
                        !await agree(
                          context,
                          'Use matching statement alerts?',
                          'A sender name can be imitated. Check new bills before paying. Auto fill can change a forecast, never a bank balance.',
                          'Allow bill updates',
                        )) {
                      return;
                    }
                    if(!mounted)return;
                    await service.setBillAutomation(v);
                    if(mounted)setState(()=>automaticBills=v);
                  },
                ),
              if(settings.smsAutoApplyUpdates)
                SwitchListTile(
                  title: const Text('Settle matched repayments'),
                  subtitle: const Text(
                    'Only an exact issuer receipt plus one independent matching debit from the assigned bank. This never moves money.',
                  ),
                  value: settlement,
                  onChanged: (v) async {
                    if (v &&
                        !await agree(
                          context,
                          'Allow automatic settlement?',
                          'During catch-up, Folio can link a pending issuer receipt to its unique funding debit and lower the matching bill. Review or undo the entry in Wallet.',
                          'Allow',
                        )) {
                      return;
                    }
                    await service.setSettlement(v);
                    if (mounted) setState(() => settlement = v);
                  },
                ),

              if (settings.smsAutoApplyUpdates)
                SwitchListTile(
                  title: const Text('Link verified EMI receipts'),
                  subtitle: const Text(
                    'Requires a lender receipt and matching EMI debit with the same reference from the assigned bank.',
                  ),
                  value: emi,
                  onChanged: (v) async {
                    if (v &&
                        !await agree(
                          context,
                          'Record matching instalments?',
                          'Mark a current instalment paid only when the lender, assigned account, dates, amount and reference agree. This never sends money.',
                          'Allow',
                        )) {
                      return;
                    }
                    await service.setSettlement(v, emi: true);
                    if (mounted) setState(() => emi = v);
                  },
                ),
              TextButton(
                onPressed: () async {
                  cancel = true;
                  await prefs.setSmsSyncEnabled(false);
                  await refresh();
                },
                child: const Text('Stop all SMS collection'),
              ),
            ],
            const ReviewPanel(),
            Text(
              'Review inbox \u00B7 ${ref.watch(pendingSmsUpdatesProvider).updates.length} pending',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (ref.watch(pendingSmsUpdatesProvider).updates.isNotEmpty)
              FilledButton.tonal(
                onPressed: () => SmsReviewSheet.show(
                  context,
                  updates: ref.read(pendingSmsUpdatesProvider).updates,
                ),
                child: const Text('Review matched alerts'),
              ),
            TextButton(
              onPressed: busy
                  ? null
                  : () async {
                      final result = await service.impact();
                      if (!context.mounted ||
                          !await agree(
                            context,
                            'Remove imported SMS activity?',
                            'Stops SMS collection. Remove ${result.bank} bank entries, ${result.card} unbilled card entries and pending SMS evidence. Revert ${result.payments} SMS repayments. Related bank balances may become unknown. Manual records, statement lines, bills and suppressed alert fingerprints stay.',
                            'Stop and remove',
                          )) {
                        return;
                      }
                      if (!mounted) return;
                      setState(() => busy = true);
                      try {
                        await prefs.setSmsSyncEnabled(false);
                        await service.eraseImported(
                          reminders: settings.remindersEnabled,
                        );
                        if (mounted) {
                          ref.invalidate(pendingSmsUpdatesProvider);
                          await refresh();
                        }
                      } catch (_) {
                        if (context.mounted) {
                          FolioToast.error(
                            context,
                            'Could not remove imported entries.',
                          );
                        }
                      } finally {
                        if (mounted) setState(() => busy = false);
                      }
                    },
              child: const Text('Remove SMS activity'),
            ),
            StreamBuilder<List<StandardRow>>(
              stream: items,
              builder: (ctx, state) {
                if (state.hasError) {
                  return const Text(
                    'Suggestions unavailable. Reopen to retry.',
                  );
                }
                if (!state.hasData) return const LinearProgressIndicator();
                final groups = <String, List<StandardRow>>{};
                for (final r in state.data!) {
                  (groups[r.owner] ??= []).add(r);
                }
                if (groups.isEmpty) {
                  return const Text('No unconfirmed instruments yet.');
                }
                return Column(
                  children: [
                    FilledButton.tonal(
                      onPressed: busy || selected.isEmpty
                          ? null
                          : () => confirm({
                              for (final g in groups.entries)
                                if (selected.contains(g.key)) g.key: g.value,
                            }),
                      child: Text(
                        'Confirm ${selected.length} accounts & import',
                      ),
                    ),
                    for (final entry in groups.entries)
                      Builder(
                        builder: (ctx) {
                          final parts = entry.key.split('|'),
                              rows = entry.value;
                          final reliable =
                              parts.first == 'Bank' &&
                              parts.last.length == 4 &&
                              rows.length > 1 &&
                              !parts[1].toLowerCase().contains('unknown');
                          return ExpansionTile(
                            title: Text(parts.join(' \u00B7 ')),
                            subtitle: Text(
                              '${rows.length} alerts, last ${DateFormat.yMMMd().format(rows.first.at)}. ${reliable ? "Repeated tail. Verify ownership." : "Needs review"}',
                            ),
                            leading: reliable
                                ? Checkbox(
                                    value: selected.contains(entry.key),
                                    onChanged: (v) => setState(() {
                                      if (v == true) {
                                        selected.add(entry.key);
                                      } else {
                                        selected.remove(entry.key);
                                      }
                                    }),
                                  )
                                : null,
                            children: [
                              if (parts.first == 'Card')
                                TextButton(
                                  onPressed: () async {
                                    await CardFormSheet.show(context);
                                    if (mounted) {
                                      await confirm({entry.key: rows});
                                    }
                                  },
                                  child: const Text(
                                    'Enter card details & match',
                                  ),
                                ),
                              if (parts.first == 'Loan')
                                TextButton(
                                  onPressed: () => LoanFormSheet.show(context),
                                  child: const Text('Review loan terms'),
                                ),
                              if (parts.first == 'Bank' &&
                                  parts.last.length == 4)
                                TextButton(
                                  onPressed: busy
                                      ? null
                                      : () => confirm({entry.key: rows}),
                                  child: const Text(
                                    'Confirm this bank account',
                                  ),
                                ),
                              for (final r in rows.take(12))
                                ListTile(
                                  title: Text(
                                    '${DateFormat.yMMMd().format(r.at)}  \u20B9${(r.paise! / 100).toStringAsFixed(2)}',
                                  ),
                                  subtitle: parts.first != 'Loan'
                                      ? null
                                      : TextButton(
                                          onPressed: busy
                                              ? null
                                              : () async {
                                                  if (!await agree(
                                                    context,
                                                    'Check this instalment?',
                                                    'Match an existing EMI debit by account, lender, reference, date and amount. A unique match may close a previous month. No second debit will be created.',
                                                    'Check and link',
                                                  )) {
                                                    return;
                                                  }
                                                  if (!mounted) return;
                                                  try {
                                                    final linked = await service
                                                        .matchEmiReceipts(
                                                          reminders: settings
                                                              .remindersEnabled,
                                                          selected: r.token,
                                                        );
                                                    if (context.mounted) {
                                                      FolioToast.info(
                                                        context,
                                                        linked == 1
                                                            ? 'Linked existing EMI debit'
                                                            : 'No unique instalment match',
                                                      );
                                                    }
                                                  } catch (_) {
                                                    if (context.mounted) {
                                                      FolioToast.error(
                                                        context,
                                                        'Could not link instalment',
                                                      );
                                                    }
                                                  }
                                                },
                                          child: const Text(
                                            'Match existing debit',
                                          ),
                                        ),
                                  trailing: TextButton(
                                    onPressed: () => exclude([r]),
                                    child: const Text('Ignore'),
                                  ),
                                ),
                              TextButton(
                                onPressed: () => exclude(rows),
                                child: const Text('Exclude group'),
                              ),
                            ],
                          );
                        },
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> exclude(List<StandardRow> rows) async {
    await (db.update(db.standardRecords)..where(
          (r) =>
              r.kind.equals('evidence') &
              r.token.isIn(rows.map((e) => e.token)),
        ))
        .write(
          const StandardRecordsCompanion(
            status: Value('excluded'),
            payload: Value('{}'),
          ),
        );
    if (mounted) setState(() => selected.remove(rows.first.owner));
  }
}
