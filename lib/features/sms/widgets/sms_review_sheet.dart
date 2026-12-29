import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/ui/folio_toast.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/providers/folio_providers.dart';
import '../../banks/domain/bank_balance_engine.dart';
import '../domain/sms_apply_service.dart';
import '../domain/sms_payment_guard.dart';
import '../parser/sms_models.dart';

/// Review-First batch confirmation sheet for on-device parsed SMS & IMAP alerts.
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
  late final Set<int> _selectedIndices;
  bool _applying = false;

  @override
  void initState() {
    super.initState();
    _selectedIndices = {for (var i = 0; i < widget.updates.length; i++) i};
  }

  Future<void> _applySelected() async {
    setState(() => _applying = true);
    try {
      final repo = ref.read(folioRepositoryProvider);
      final reminders = ref.read(appSettingsProvider).remindersEnabled;
      final cards = await repo.watchCards().first;
      final banks = await repo.watchBankAccounts().first;
      if (!mounted) return;

      final selected = [
        for (final idx in _selectedIndices) widget.updates[idx],
      ];
      final unselected = [
        for (var i = 0; i < widget.updates.length; i++)
          if (!_selectedIndices.contains(i)) widget.updates[i],
      ];
      final result = await SmsApplyService.applyUpdates(
        repo: repo,
        updates: selected,
        cards: cards,
        banks: banks,
        remindersEnabled: reminders,
      );

      // Persist dismissed keys for any unchecked CC Payment items so they are
      // not re-prompted on subsequent scans.
      for (final u in unselected) {
        if (u.type == SmsUpdateType.paymentConfirmation) {
          final key = await SmsPaymentGuard.dedupeKeyForUpdate(u);
          final matchedCard = BankBalanceEngine.matchCreditCard(
            cards,
            bankName: u.bankName,
            last4: u.last4,
            requireExactLast4: true,
          );
          await repo.upsertProcessedSmsKey(
            dedupeKey: key,
            cardId: matchedCard?.id,
            status: 'dismissed',
            smsDateMs: u.smsDateMs,
          );
        }
      }

      await ref
          .read(pendingSmsUpdatesProvider.notifier)
          .dismissAllAndAdvanceCheckpoint(persistDismissedKeys: false);
      if (mounted) {
        if (result.totalApplied > 0) {
          FolioToast.success(context, result.toToastMessage());
        } else {
          FolioToast.info(
            context,
            'Checkpoint saved. No matching accounts needed updates.',
          );
        }
        Navigator.pop(context);
      }
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
            Text(
              'Review Alerts (${widget.updates.length})',
              style: Theme.of(context).textTheme.titleLarge?.tabular,
            ),
            const SizedBox(height: FolioSpacing.xxs),
            Text(
              'Parsed strictly on-device. Raw SMS/email bodies are never stored or sent off-device.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: FolioSpacing.sm),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 340),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: widget.updates.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: FolioSpacing.xs),
                itemBuilder: (context, idx) {
                  final u = widget.updates[idx];
                  final checked = _selectedIndices.contains(idx);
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
                  final color =
                      u.type == SmsUpdateType.paymentConfirmation || u.isCredit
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
                    decoration: BoxDecoration(
                      color: context.folioSurface1,
                      borderRadius: BorderRadius.circular(FolioRadius.md),
                      border: Border.all(
                        color: context.folioBorder,
                        width: FolioBorders.hairline,
                      ),
                    ),
                    child: CheckboxListTile(
                      value: checked,
                      onChanged: (v) {
                        HapticFeedback.selectionClick();
                        setState(() {
                          if (v == true) {
                            _selectedIndices.add(idx);
                          } else {
                            _selectedIndices.remove(idx);
                          }
                        });
                      },
                      secondary: Icon(icon, color: color, size: 19),
                      title: Text(
                        u.summary,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ).tabular,
                      ),
                      subtitle: Text(
                        '$sourceBadge \u00B7 ${u.displayTypeLabel} \u00B7 ${CurrencyFormatter.formatInr(u.amount)}$extraText',
                        style: Theme.of(context).textTheme.bodySmall?.tabular,
                      ),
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
                    onPressed: _applying
                        ? null
                        : () async {
                            await ref
                                .read(pendingSmsUpdatesProvider.notifier)
                                .dismissAllAndAdvanceCheckpoint();
                            if (context.mounted) Navigator.pop(context);
                          },
                    child: const Text('Dismiss'),
                  ),
                ),
                const SizedBox(width: FolioSpacing.sm),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: (_applying || _selectedIndices.isEmpty)
                        ? null
                        : _applySelected,
                    child: Text(
                      _applying
                          ? 'Applying\u2026'
                          : 'Apply ${_selectedIndices.length} Selected',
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
