import 'dart:convert';

import 'package:drift/drift.dart' show BooleanExpressionOperators, Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/ui/folio_toast.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/folio_providers.dart';
import '../../v4/alert_rules.dart';
import '../domain/sms_apply_service.dart';
import '../domain/sms_decision.dart';
import '../domain/sms_payment_guard.dart';
import '../parser/sms_models.dart';

class _ReviewRow {
  const _ReviewRow({
    required this.key,
    required this.update,
    required this.decision,
  });

  final String key;
  final SmsParsedUpdate update;
  final SmsVaultDecision decision;
}

/// Review-First batch confirmation sheet for on-device parsed SMS & IMAP alerts.
/// Selection is keyed strictly by stable SHA-256 digest (never list index).
/// Raw message bodies are never stored and never leave your device.
class SmsReviewSheet extends ConsumerStatefulWidget {
  const SmsReviewSheet({super.key, required this.updates});

  final List<SmsParsedUpdate> updates;

  static Future<void> show(
    BuildContext context, {
    required List<SmsParsedUpdate> updates,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => SmsReviewSheet(updates: updates),
    );
  }

  @override
  ConsumerState<SmsReviewSheet> createState() => _SmsReviewSheetState();
}

class _SmsReviewSheetState extends ConsumerState<SmsReviewSheet> {
  final Set<String> _selectedKeys = <String>{};
  final Map<String, SmsParsedUpdate> _editedByKey = <String, SmsParsedUpdate>{};
  final Map<String, String> _outcomes = <String, String>{};
  List<_ReviewRow> _rows = const [];
  bool _loading = true;
  bool _applying = false;
  bool _initializedSelection = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadRows);
  }

  Future<void> _loadRows() async {
    final db = ref.read(appDatabaseProvider);
    final repo = ref.read(folioRepositoryProvider);
    final cards = await db.select(db.creditCards).get();
    final banks = await db.select(db.bankAccounts).get();
    final statuses = await repo.getProcessedSmsKeyStatuses();
    final liveRows = await db.select(db.syncReviewItems).get();
    final liveDigests = liveRows.map((e) => e.digest).toSet();

    final rows = <_ReviewRow>[];
    for (final raw in widget.updates) {
      final key = await SmsPaymentGuard.dedupeKeyForUpdate(raw);
      if (liveDigests.isNotEmpty && !liveDigests.contains(key)) {
        continue;
      }
      final current = _editedByKey[key] ?? raw;
      final diag = SmsParseDiagnostic(
        smsId: current.smsId,
        smsDateMs: current.smsDateMs,
        sender: '',
        status: SmsDiagnosticStatus.matched,
        update: current,
      );
      final decision = SmsDecisionEvaluator.evaluate(
        diag: diag,
        banks: banks,
        cards: cards,
        processedStatuses: statuses,
        dedupeKey: key,
      );
      rows.add(_ReviewRow(key: key, update: current, decision: decision));
      if (!_initializedSelection &&
          !decision.blocked &&
          current.type != SmsUpdateType.paymentConfirmation &&
          current.type != SmsUpdateType.cardBillDue) {
        _selectedKeys.add(key);
      }
    }
    _initializedSelection = true;
    if (mounted) {
      setState(() {
        _rows = rows;
        _loading = false;
      });
    }
  }

  Future<void> _editRow(_ReviewRow row) async {
    final u = row.update;
    final now = DateTime.now();
    var due = u.dueDate;
    var amountText = u.amount.toStringAsFixed(2);
    final isBill = u.type == SmsUpdateType.cardBillDue;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          title: const Text('Correct details before saving'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Impact preview: updates only this review item until you apply it.',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: FolioSpacing.sm),
              TextFormField(
                initialValue: amountText,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Amount (INR)'),
                onChanged: (v) => amountText = v,
              ),
              if (isBill) ...[
                const SizedBox(height: FolioSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        due == null
                            ? 'Due date: Not set'
                            : 'Due date: ${MaterialLocalizations.of(ctx).formatMediumDate(due!)}',
                        style: Theme.of(ctx).textTheme.bodyMedium?.tabular,
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: due ?? now,
                          firstDate: DateTime(now.year - 1),
                          lastDate: DateTime(now.year + 2),
                        );
                        if (picked != null) {
                          refresh(() => due = picked);
                        }
                      },
                      child: const Text('Pick date'),
                    ),
                  ],
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final paise = AlertRules.paise(amountText.trim());
                if (paise == null || paise <= 0) {
                  FolioToast.error(ctx, 'Enter a positive INR amount.');
                  return;
                }
                if (isBill && due == null) {
                  FolioToast.error(ctx, 'Choose a valid due date.');
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: const Text('Save correction'),
            ),
          ],
        ),
      ),
    );
    if (saved != true || !mounted) return;
    final paise = AlertRules.paise(amountText.trim())!;
    final map = u.toReview()
      ..['amount'] = paise / 100
      ..['due'] = due?.millisecondsSinceEpoch
      ..['day'] = due?.day;
    final corrected = SmsParsedUpdate.fromReview(map);
    final db = ref.read(appDatabaseProvider);
    await (db.update(db.syncReviewItems)
          ..where((r) => r.digest.equals(row.key)))
        .write(ReviewEntry(digest: row.key, payload: jsonEncode(map)).toCompanion(false));
    setState(() {
      _editedByKey[row.key] = corrected;
      _outcomes.remove(row.key);
    });
    await _loadRows();
  }

  Future<void> _ignoreSelected() async {
    final chosen = _rows.where((r) => _selectedKeys.contains(r.key)).toList();
    if (chosen.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Ignore ${chosen.length} selected alerts?'),
        content: const Text(
          'These alerts will stay hidden on subsequent scans. Unchecked items remain pending.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ignore'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _applying = true);
    try {
      final db = ref.read(appDatabaseProvider);
      final repo = ref.read(folioRepositoryProvider);
      await db.transaction(() async {
        for (final row in chosen) {
          final n = await (db.delete(db.syncReviewItems)
                ..where((r) => r.digest.equals(row.key)))
              .go();
          if (n != 1) continue;
          if (row.update.type == SmsUpdateType.paymentConfirmation &&
              !(await repo.getProcessedSmsKeyStatuses()).containsKey(row.key)) {
            await repo.upsertProcessedSmsKey(
              dedupeKey: row.key,
              status: 'dismissed',
              smsDateMs: row.update.smsDateMs,
              cardId: null,
            );
          }
          await (db.update(db.standardRecords)
                ..where(
                  (r) => r.kind.equals('evidence') & r.token.equals(row.key),
                ))
              .write(
            const StandardRecordsCompanion(
              status: Value('excluded'),
              payload: Value('{}'),
              owner: Value(''),
              paise: Value(null),
            ),
          );
          _selectedKeys.remove(row.key);
        }
      });
      if (mounted) {
        ref.invalidate(pendingSmsUpdatesProvider);
        await _loadRows();
        if (mounted && _rows.isEmpty) {
          Navigator.pop(context);
        }
      }
    } catch (_) {
      if (mounted) {
        FolioToast.error(context, 'Could not ignore the selection.');
      }
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  Future<void> _applySelected() async {
    final chosen = _rows.where((r) => _selectedKeys.contains(r.key)).toList();
    if (chosen.isEmpty) return;
    setState(() => _applying = true);
    try {
      final repo = ref.read(folioRepositoryProvider);
      final reminders = ref.read(appSettingsProvider).remindersEnabled;
      final db = ref.read(appDatabaseProvider);
      final newOutcomes = <String, String>{};
      final done = await db.transaction(() async {
        final live = (await db.select(db.syncReviewItems).get())
            .map((e) => e.digest)
            .toSet();
        final eligible = <SmsParsedUpdate>[];
        final keyByUpdate = <SmsParsedUpdate, String>{};
        for (final row in chosen) {
          if (!live.contains(row.key)) {
            newOutcomes[row.key] = 'Alert changed or already handled.';
            continue;
          }
          if (row.decision.blocked) {
            newOutcomes[row.key] = 'Blocked: ${row.decision.reason}';
            continue;
          }
          eligible.add(row.update);
          keyByUpdate[row.update] = row.key;
        }
        final result = await SmsApplyService.applyUpdates(
          repo: repo,
          updates: eligible,
          cards: await db.select(db.creditCards).get(),
          banks: await db.select(db.bankAccounts).get(),
          remindersEnabled: reminders,
        );
        final appliedSet = result.applied.toSet();
        for (final u in eligible) {
          final key = keyByUpdate[u]!;
          if (appliedSet.contains(u)) {
            await (db.delete(db.syncReviewItems)
                  ..where((r) => r.digest.equals(key)))
                .go();
            await (db.update(db.standardRecords)
                  ..where(
                    (r) => r.kind.equals('evidence') & r.token.equals(key),
                  ))
                .write(
              const StandardRecordsCompanion(status: Value('posted')),
            );
            _selectedKeys.remove(key);
            newOutcomes[key] = 'Applied';
          } else {
            newOutcomes[key] = 'Needs review \u2014 kept pending.';
          }
        }
        return result;
      });
      if (!mounted) return;
      setState(() => _outcomes.addAll(newOutcomes));
      ref.invalidate(pendingSmsUpdatesProvider);
      await _loadRows();
      if (!mounted) return;
      final remaining = _rows.length;
      FolioToast.info(
        context,
        '${done.totalApplied} applied. $remaining unresolved kept pending.',
      );
      if (remaining == 0) {
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        FolioToast.error(
          context,
          'Could not apply. Refresh to check pending alerts.',
        );
      }
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedCount = _rows
        .where((r) => _selectedKeys.contains(r.key))
        .length;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          FolioSpacing.lg,
          FolioSpacing.sm,
          FolioSpacing.lg,
          FolioSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.folioBorderFocused,
                  borderRadius: BorderRadius.circular(FolioRadius.pill),
                ),
              ),
            ),
            const SizedBox(height: FolioSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Review alerts (${_rows.length})',
                    style: Theme.of(context).textTheme.titleLarge?.tabular,
                  ),
                ),
                TextButton(
                  onPressed:
                      _applying || selectedCount == 0 ? null : _ignoreSelected,
                  child: const Text('Ignore selected'),
                ),
              ],
            ),
            const SizedBox(height: FolioSpacing.xxs),
            Text(
              'Only checked, unblocked items are applied. Unchecked, blocked, or deferred items stay safely pending.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: FolioSpacing.sm),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(FolioSpacing.xl),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_rows.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: FolioSpacing.lg),
                child: Text(
                  'All reviewed items are up to date.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _rows.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: FolioSpacing.xs),
                  itemBuilder: (context, idx) {
                    final row = _rows[idx];
                    final u = row.update;
                    final d = row.decision;
                    final checked = _selectedKeys.contains(row.key);
                    final outcome = _outcomes[row.key];
                    final icon = switch (u.type) {
                      SmsUpdateType.cardBillDue => LucideIcons.creditCard,
                      SmsUpdateType.cardSpend => LucideIcons.receiptText,
                      SmsUpdateType.paymentConfirmation =>
                        LucideIcons.circleCheck,
                      SmsUpdateType.loanEmiDue => LucideIcons.repeat,
                      SmsUpdateType.bankBalance => LucideIcons.landmark,
                      SmsUpdateType.bankDebit => LucideIcons.arrowUpRight,
                      SmsUpdateType.bankCredit => LucideIcons.arrowDownLeft,
                    };
                    final color = d.blocked
                        ? context.folioWarning
                        : u.type == SmsUpdateType.paymentConfirmation ||
                              u.isCredit
                        ? context.folioSuccess
                        : (u.type == SmsUpdateType.bankDebit
                              ? context.folioError
                              : context.folioAccent);
                    final sourceBadge = u.source == 'imap' ? 'IMAP' : 'SMS';
                    final extraText = u.availableBalance != null
                        ? ' \u00B7 Bal ${CurrencyFormatter.formatInr(u.availableBalance!)}'
                        : (u.availableLimit != null
                              ? ' \u00B7 Avl Lmt ${CurrencyFormatter.formatCompact(u.availableLimit!)}'
                              : '');
                    return Container(
                      key: ValueKey('review_${row.key}'),
                      decoration: BoxDecoration(
                        color: context.folioSurface1,
                        borderRadius: BorderRadius.circular(FolioRadius.md),
                        border: Border.all(
                          color: d.blocked
                              ? context.folioWarning.withValues(alpha: 0.45)
                              : context.folioBorder,
                          width: FolioBorders.hairline,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CheckboxListTile(
                            value: checked,
                            onChanged: _applying
                                ? null
                                : (v) {
                                    HapticFeedback.selectionClick();
                                    setState(() {
                                      if (v == true) {
                                        _selectedKeys.add(row.key);
                                      } else {
                                        _selectedKeys.remove(row.key);
                                      }
                                    });
                                  },
                            secondary: Icon(icon, color: color, size: 19),
                            title: Text(
                              u.type == SmsUpdateType.cardBillDue
                                  ? '${u.summary} \u00B7 ${u.dueDate == null ? "Check date" : MaterialLocalizations.of(context).formatMediumDate(u.dueDate!)}'
                                  : u.summary,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ).tabular,
                            ),
                            subtitle: Text(
                              '$sourceBadge \u00B7 ${u.displayTypeLabel} \u00B7 ${d.confidenceLabel} \u00B7 ${CurrencyFormatter.formatInr(u.amount)}$extraText',
                              style: Theme.of(
                                context,
                              ).textTheme.bodySmall?.tabular,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              FolioSpacing.md,
                              0,
                              FolioSpacing.sm,
                              FolioSpacing.xs,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    outcome ??
                                        (d.blocked
                                            ? '${d.reason}. ${d.nextStep}'
                                            : d.nextStep),
                                    style: TextStyle(
                                      color: d.blocked || outcome != null
                                          ? context.folioWarning
                                          : context.folioTextSecondary,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: _applying
                                      ? null
                                      : () => _editRow(row),
                                  child: const Text('Edit'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: FolioSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _applying ? null : () => Navigator.pop(context),
                    child: const Text('Later'),
                  ),
                ),
                const SizedBox(width: FolioSpacing.sm),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: (_applying || selectedCount == 0)
                        ? null
                        : _applySelected,
                    child: Text(
                      _applying
                          ? 'Applying\u2026'
                          : 'Apply $selectedCount Selected',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
