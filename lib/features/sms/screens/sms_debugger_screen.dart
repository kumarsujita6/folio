import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/folio_theme.dart';
import '../../../core/theme/folio_tokens.dart';
import '../../../core/ui/folio_toast.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/folio_providers.dart';
import '../../banks/domain/bank_balance_engine.dart';
import '../../cards/domain/billing_cycle_utils.dart';
import '../domain/sms_payment_guard.dart';
import '../parser/sms_models.dart';
import '../parser/sms_parser.dart';

class _EvaluatedSmsItem {
  const _EvaluatedSmsItem({
    required this.diagnostic,
    required this.effectiveStatus,
    required this.reason,
    required this.matchedTarget,
    required this.redactedSnippet,
  });

  final SmsParseDiagnostic diagnostic;
  final SmsDiagnosticStatus effectiveStatus;
  final String reason;
  final String? matchedTarget;
  final String redactedSnippet;
}

/// Strictly RAM-only diagnostic inspector reading the latest ~40 inbox SMS,
/// running them through [BankSmsParser], and showing exact match/ignore reasons
/// plus a redacted clipboard debug log. Never persists raw SMS text.
class SmsDebuggerScreen extends ConsumerStatefulWidget {
  const SmsDebuggerScreen({super.key});

  @override
  ConsumerState<SmsDebuggerScreen> createState() => _SmsDebuggerScreenState();
}

class _SmsDebuggerScreenState extends ConsumerState<SmsDebuggerScreen> {
  List<_EvaluatedSmsItem> _items = const [];
  bool _loading = false;
  bool _hasPermission = false;
  String? _filter; // null = All, 'matched' | 'unmatched' | 'ignored'

  @override
  void initState() {
    super.initState();
    Future.microtask(_runDiagnosis);
  }

  Future<void> _runDiagnosis() async {
    setState(() => _loading = true);
    try {
      final platform = ref.read(platformChannelProvider);
      var granted = await platform.hasSmsPermission();
      if (!granted) {
        granted = await platform.requestSmsPermission();
      }
      if (!granted) {
        if (mounted) {
          setState(() {
            _hasPermission = false;
            _items = const [];
            _loading = false;
          });
        }
        return;
      }

      final envelopes = await platform.readRecentInboxSms(limit: 40);
      final db = ref.read(appDatabaseProvider);
      final banks = await db.select(db.bankAccounts).get();
      final cards = await db.select(db.creditCards).get();
      final keyRows = await db.select(db.processedSmsKeys).get();
      final processedStatuses = {
        for (final row in keyRows) row.dedupeKey: row.status,
      };

      final evaluated = <_EvaluatedSmsItem>[];
      for (final env in envelopes) {
        final diag = BankSmsParser.parseDiagnostic(
          id: env.id,
          sender: env.sender,
          body: env.body,
          dateMs: env.dateMs,
        );
        final redacted = SmsRedactor.redact(env.body);
        final dedupeKey = diag.update?.type == SmsUpdateType.paymentConfirmation
            ? await SmsPaymentGuard.dedupeKeyForUpdate(diag.update!)
            : null;
        final item = _evaluateAgainstVault(
          diag: diag,
          banks: banks,
          cards: cards,
          processedStatuses: processedStatuses,
          dedupeKey: dedupeKey,
          redactedSnippet: redacted,
        );
        evaluated.add(item);
      }
      // Raw envelope list goes out of scope immediately after evaluation.

      if (mounted) {
        setState(() {
          _hasPermission = true;
          _items = evaluated;
          _loading = false;
        });
      }
    } finally {
      if (mounted && _loading) {
        setState(() => _loading = false);
      }
    }
  }

  _EvaluatedSmsItem _evaluateAgainstVault({
    required SmsParseDiagnostic diag,
    required List<BankAccountEntry> banks,
    required List<CreditCardEntry> cards,
    required Map<String, String> processedStatuses,
    String? dedupeKey,
    required String redactedSnippet,
  }) {
    final u = diag.update;
    if (u == null) {
      return _EvaluatedSmsItem(
        diagnostic: diag,
        effectiveStatus: diag.status,
        reason: diag.reason ?? 'Non-Financial',
        matchedTarget: null,
        redactedSnippet: redactedSnippet,
      );
    }

    switch (u.type) {
      case SmsUpdateType.bankDebit:
      case SmsUpdateType.bankCredit:
      case SmsUpdateType.bankBalance:
        final bank = BankBalanceEngine.matchBankAccount(
          banks,
          bankName: u.bankName,
          tailDigits: u.matchTail,
        );
        if (bank == null) {
          return _EvaluatedSmsItem(
            diagnostic: diag,
            effectiveStatus: SmsDiagnosticStatus.unmatched,
            reason: 'Account tail not found',
            matchedTarget: null,
            redactedSnippet: redactedSnippet,
          );
        }
        final txTime = u.txDate ?? DateTime.fromMillisecondsSinceEpoch(u.smsDateMs);
        if (u.availableBalance == null &&
            !txTime.isAfter(bank.balanceUpdatedAt)) {
          return _EvaluatedSmsItem(
            diagnostic: diag,
            effectiveStatus: SmsDiagnosticStatus.unmatched,
            reason: 'Older than balanceUpdatedAt',
            matchedTarget: '${bank.bankName} \u2022\u2022 ${bank.last4}',
            redactedSnippet: redactedSnippet,
          );
        }
        return _EvaluatedSmsItem(
          diagnostic: diag,
          effectiveStatus: SmsDiagnosticStatus.matched,
          reason: u.displayTypeLabel,
          matchedTarget: '${bank.bankName} \u2022\u2022 ${bank.last4}',
          redactedSnippet: redactedSnippet,
        );

      case SmsUpdateType.paymentConfirmation:
        final eval = SmsPaymentGuard.evaluatePayment(
          update: u,
          dedupeKey: dedupeKey ?? '',
          cards: cards,
          processedStatuses: processedStatuses,
        );
        final matchedTarget = eval.card != null
            ? '${eval.card!.bankName} \u2022\u2022 ${eval.card!.last4}'
            : null;
        if (!eval.allowed) {
          return _EvaluatedSmsItem(
            diagnostic: diag,
            effectiveStatus: eval.skipReason == SmsSkipReasons.missingExactCardLast4
                ? SmsDiagnosticStatus.unmatched
                : SmsDiagnosticStatus.ignored,
            reason: eval.skipReason ?? SmsSkipReasons.accountTailNotFound,
            matchedTarget: matchedTarget,
            redactedSnippet: redactedSnippet,
          );
        }
        return _EvaluatedSmsItem(
          diagnostic: diag,
          effectiveStatus: SmsDiagnosticStatus.matched,
          reason: u.displayTypeLabel,
          matchedTarget: matchedTarget,
          redactedSnippet: redactedSnippet,
        );

      case SmsUpdateType.cardBillDue:
      case SmsUpdateType.cardSpend:
        final card = BankBalanceEngine.matchCreditCard(
          cards,
          bankName: u.bankName,
          last4: u.last4,
        );
        if (card == null) {
          return _EvaluatedSmsItem(
            diagnostic: diag,
            effectiveStatus: SmsDiagnosticStatus.unmatched,
            reason: SmsSkipReasons.accountTailNotFound,
            matchedTarget: null,
            redactedSnippet: redactedSnippet,
          );
        }
        if (u.type == SmsUpdateType.cardBillDue) {
          final smsDate = DateTime.fromMillisecondsSinceEpoch(u.smsDateMs);
          if (card.manualBillAnchorAt != null &&
              !smsDate.isAfter(card.manualBillAnchorAt!)) {
            return _EvaluatedSmsItem(
              diagnostic: diag,
              effectiveStatus: SmsDiagnosticStatus.ignored,
              reason: SmsSkipReasons.beforeManualEdit,
              matchedTarget: '${card.bankName} \u2022\u2022 ${card.last4}',
              redactedSnippet: redactedSnippet,
            );
          }
          final inferredStmt = u.dueDate != null
              ? BillingCycleUtils.inferStatementDateFromDueDate(
                  dueDate: u.dueDate!,
                  statementDay: card.statementDay,
                  dueDay: u.dueDay ?? card.dueDay,
                )
              : null;
          final decision = BillingCycleUtils.evaluateBillUpdate(
            currentActiveStatementDate: card.activeStatementDate,
            currentBillSource: card.billSource,
            currentIsPaid: card.isPaidThisCycle,
            newStatementDate: inferredStmt,
            incomingSource: 'sms',
          );
          if (decision == BillUpdateDecision.blockedOlderCycle) {
            return _EvaluatedSmsItem(
              diagnostic: diag,
              effectiveStatus: SmsDiagnosticStatus.ignored,
              reason: SmsSkipReasons.beforeStatementDate,
              matchedTarget: '${card.bankName} \u2022\u2022 ${card.last4}',
              redactedSnippet: redactedSnippet,
            );
          }
          if (decision == BillUpdateDecision.blockedAlreadyPaid) {
            return _EvaluatedSmsItem(
              diagnostic: diag,
              effectiveStatus: SmsDiagnosticStatus.ignored,
              reason: SmsSkipReasons.cycleAlreadyPaid,
              matchedTarget: '${card.bankName} \u2022\u2022 ${card.last4}',
              redactedSnippet: redactedSnippet,
            );
          }
          if (decision == BillUpdateDecision.blockedLowerPriority) {
            return _EvaluatedSmsItem(
              diagnostic: diag,
              effectiveStatus: SmsDiagnosticStatus.unmatched,
              reason: 'Blocked by higher-priority ${card.billSource.toUpperCase()}',
              matchedTarget: '${card.bankName} \u2022\u2022 ${card.last4}',
              redactedSnippet: redactedSnippet,
            );
          }
        }
        return _EvaluatedSmsItem(
          diagnostic: diag,
          effectiveStatus: SmsDiagnosticStatus.matched,
          reason: u.displayTypeLabel,
          matchedTarget: '${card.bankName} \u2022\u2022 ${card.last4}',
          redactedSnippet: redactedSnippet,
        );

      case SmsUpdateType.loanEmiDue:
        return _EvaluatedSmsItem(
          diagnostic: diag,
          effectiveStatus: SmsDiagnosticStatus.matched,
          reason: u.displayTypeLabel,
          matchedTarget: u.bankName,
          redactedSnippet: redactedSnippet,
        );
    }
  }

  Future<void> _copyRedactedLog() async {
    final buf = StringBuffer()
      ..writeln('Folio SMS Debugger Report (Redacted, RAM Only)')
      ..writeln('Inspected: ${_items.length} recent SMS')
      ..writeln('---');
    for (final item in _items) {
      final d = item.diagnostic;
      final dt = DateTime.fromMillisecondsSinceEpoch(d.smsDateMs);
      final status = item.effectiveStatus.name.toUpperCase();
      buf.writeln('[${dt.toIso8601String()}] $status | Sender: ${d.sender}');
      buf.writeln('  Reason/Type: ${item.reason}'
          '${item.matchedTarget != null ? ' | Target: ${item.matchedTarget}' : ''}');
      final u = d.update;
      if (u != null) {
        buf.writeln(
          '  Parsed: bank=${u.bankName} amt=${u.amount}'
          '${u.availableBalance != null ? ' bal=${u.availableBalance}' : ''}'
          '${u.availableLimit != null ? ' avlLmt=${u.availableLimit}' : ''}'
          '${u.dueDate != null ? ' due=${DueDateUtils.formatFull(u.dueDate!)}' : ''}',
        );
      }
      buf.writeln('  Body: ${item.redactedSnippet.replaceAll('\n', ' ')}');
    }
    await Clipboard.setData(ClipboardData(text: buf.toString()));
    if (mounted) {
      FolioToast.success(context, 'Redacted debug log copied.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final matchedCount = _items
        .where((e) => e.effectiveStatus == SmsDiagnosticStatus.matched)
        .length;
    final unmatchedCount = _items
        .where((e) => e.effectiveStatus == SmsDiagnosticStatus.unmatched)
        .length;
    final ignoredCount = _items
        .where((e) => e.effectiveStatus == SmsDiagnosticStatus.ignored)
        .length;

    final visible = _filter == null
        ? _items
        : _items.where((e) => e.effectiveStatus.name == _filter).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('SMS Debugger (RAM Only)'),
        actions: [
          IconButton(
            tooltip: 'Rescan',
            onPressed: _loading ? null : _runDiagnosis,
            icon: const Icon(LucideIcons.refreshCw, size: 19),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          FolioSpacing.lg,
          FolioSpacing.sm,
          FolioSpacing.lg,
          FolioSpacing.xxl,
        ),
        physics: const BouncingScrollPhysics(),
        children: [
          Container(
            padding: const EdgeInsets.all(FolioSpacing.md),
            decoration: BoxDecoration(
              color: context.folioSurface1,
              borderRadius: BorderRadius.circular(FolioRadius.md),
              border: Border.all(
                color: context.folioBorder,
                width: FolioBorders.hairline,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  LucideIcons.shieldCheck,
                  size: 18,
                  color: context.folioSuccess,
                ),
                const SizedBox(width: FolioSpacing.sm),
                Expanded(
                  child: Text(
                    'Latest ~40 inbox SMS are parsed strictly in RAM and never written to disk or sent anywhere.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: FolioSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _items.isEmpty ? null : _copyRedactedLog,
              style: FilledButton.styleFrom(
                backgroundColor: context.folioSurface2,
                foregroundColor: context.folioTextPrimary,
                side: BorderSide(
                  color: context.folioGlassBorder,
                  width: FolioBorders.hairline,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(FolioRadius.pill),
                ),
              ),
              icon: const Icon(LucideIcons.copy, size: 16),
              label: const Text('Copy Redacted Debug Log'),
            ),
          ),
          const SizedBox(height: FolioSpacing.md),
          Wrap(
            spacing: FolioSpacing.xs,
            runSpacing: FolioSpacing.xs,
            children: [
              ChoiceChip(
                label: Text('All (${_items.length})'),
                selected: _filter == null,
                onSelected: (_) => setState(() => _filter = null),
              ),
              ChoiceChip(
                label: Text('Matched ($matchedCount)'),
                selected: _filter == 'matched',
                onSelected: (_) => setState(() => _filter = 'matched'),
              ),
              ChoiceChip(
                label: Text('Unmatched ($unmatchedCount)'),
                selected: _filter == 'unmatched',
                onSelected: (_) => setState(() => _filter = 'unmatched'),
              ),
              ChoiceChip(
                label: Text('Ignored ($ignoredCount)'),
                selected: _filter == 'ignored',
                onSelected: (_) => setState(() => _filter = 'ignored'),
              ),
            ],
          ),
          const SizedBox(height: FolioSpacing.md),
          if (_loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(FolioSpacing.xl),
                child: CircularProgressIndicator(),
              ),
            )
          else if (!_hasPermission)
            Container(
              padding: const EdgeInsets.all(FolioSpacing.lg),
              decoration: BoxDecoration(
                color: context.folioSurface1,
                borderRadius: BorderRadius.circular(FolioRadius.md),
                border: Border.all(
                  color: context.folioBorder,
                  width: FolioBorders.hairline,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'SMS permission is required to inspect recent inbox alerts locally.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: FolioSpacing.sm),
                  FilledButton(
                    onPressed: _runDiagnosis,
                    child: const Text('Grant & Diagnose'),
                  ),
                ],
              ),
            )
          else if (visible.isEmpty)
            Container(
              padding: const EdgeInsets.all(FolioSpacing.lg),
              decoration: BoxDecoration(
                color: context.folioSurface1,
                borderRadius: BorderRadius.circular(FolioRadius.md),
                border: Border.all(
                  color: context.folioBorder,
                  width: FolioBorders.hairline,
                ),
              ),
              child: Text(
                'No messages in this filter.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          else
            for (final item in visible) _DiagnosticTile(item: item),
        ],
      ),
    );
  }
}

class _DiagnosticTile extends StatelessWidget {
  const _DiagnosticTile({required this.item});

  final _EvaluatedSmsItem item;

  @override
  Widget build(BuildContext context) {
    final (badgeLabel, badgeColor) = switch (item.effectiveStatus) {
      SmsDiagnosticStatus.matched => ('MATCHED', context.folioSuccess),
      SmsDiagnosticStatus.unmatched => ('UNMATCHED', context.folioWarning),
      SmsDiagnosticStatus.ignored => ('IGNORED', context.folioTextMuted),
    };
    final d = item.diagnostic;
    final u = d.update;
    final dt = DateTime.fromMillisecondsSinceEpoch(d.smsDateMs);

    return Container(
      margin: const EdgeInsets.only(bottom: FolioSpacing.xs),
      padding: const EdgeInsets.all(FolioSpacing.md),
      decoration: BoxDecoration(
        color: context.folioSurface1,
        borderRadius: BorderRadius.circular(FolioRadius.md),
        border: Border.all(
          color: context.folioBorder,
          width: FolioBorders.hairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: FolioSpacing.xs,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(FolioRadius.pill),
                ),
                child: Text(
                  badgeLabel,
                  style: TextStyle(
                    color: badgeColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: FolioSpacing.xs),
              Expanded(
                child: Text(
                  '${d.sender} \u00B7 ${DueDateUtils.formatShort(dt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.tabular,
                ),
              ),
            ],
          ),
          const SizedBox(height: FolioSpacing.xs),
          Text(
            item.matchedTarget != null
                ? '${item.reason} \u00B7 ${item.matchedTarget}'
                : item.reason,
            style: TextStyle(
              color: context.folioTextPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (u != null) ...[
            const SizedBox(height: 2),
            Text(
              'Amount ${CurrencyFormatter.formatInr(u.amount)}'
              '${u.availableBalance != null ? ' \u00B7 Bal ${CurrencyFormatter.formatInr(u.availableBalance!)}' : ''}'
              '${u.dueDate != null ? ' \u00B7 Due ${DueDateUtils.formatShort(u.dueDate!)}' : ''}',
              style: Theme.of(context).textTheme.bodySmall?.tabular,
            ),
          ],
          const SizedBox(height: FolioSpacing.xxs),
          Text(
            item.redactedSnippet,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: context.folioTextMuted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
