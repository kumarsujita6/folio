import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/providers/folio_providers.dart';
import '../parser/sms_models.dart';

/// Review-First batch confirmation sheet for on-device parsed SMS alerts.
/// Raw SMS bodies are never stored and are never passed to the AI assistant.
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
      final cards = ref.read(creditCardsProvider).value ?? const [];
      final banks = ref.read(bankAccountsProvider).value ?? const [];
      final reminders = ref.read(appSettingsProvider).remindersEnabled;

      var appliedCount = 0;
      for (final idx in _selectedIndices) {
        final u = widget.updates[idx];
        switch (u.type) {
          case SmsUpdateType.cardBillDue:
            final card = _matchCard(cards, u.bankName, u.last4);
            if (card != null) {
              await repo.updateCardBillDueFromSms(
                cardId: card.id,
                totalDue: u.amount,
                minDue: u.minDue,
                dueDay: u.dueDay,
                remindersEnabled: reminders,
              );
              appliedCount++;
            }
          case SmsUpdateType.paymentConfirmation:
            final card = _matchCard(cards, u.bankName, u.last4);
            if (card != null && !card.isPaidThisCycle) {
              await repo.toggleCardPaid(
                card,
                markPaid: true,
                remindersEnabled: reminders,
                note: 'Confirmed via on-device SMS sync',
              );
              appliedCount++;
            }
          case SmsUpdateType.bankBalance:
            final bank = _matchBank(banks, u.bankName, u.last4);
            if (bank != null && u.availableBalance != null) {
              await repo.updateBankBalance(bank.id, u.availableBalance!);
              appliedCount++;
            }
          case SmsUpdateType.loanEmiDue:
            break;
        }
      }

      await ref
          .read(pendingSmsUpdatesProvider.notifier)
          .dismissAllAndAdvanceCheckpoint();
      HapticFeedback.mediumImpact();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              appliedCount > 0
                  ? 'Applied $appliedCount SMS update${appliedCount == 1 ? '' : 's'} locally.'
                  : 'Checkpoint saved. No matching accounts needed updates.',
            ),
          ),
        );
        Navigator.pop(context);
      }
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  T? _matchCard<T>(List<dynamic> cards, String bank, String? last4) {
    final bLower = bank.toLowerCase();
    for (final c in cards) {
      if (last4 != null && c.last4 == last4) return c as T;
    }
    for (final c in cards) {
      if ((c.bankName as String).toLowerCase().contains(bLower)) return c as T;
    }
    return null;
  }

  T? _matchBank<T>(List<dynamic> banks, String bank, String? last4) {
    final bLower = bank.toLowerCase();
    for (final b in banks) {
      if (last4 != null && b.last4 == last4) return b as T;
    }
    for (final b in banks) {
      if ((b.bankName as String).toLowerCase().contains(bLower)) return b as T;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.folioBorder,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Review SMS Updates (${widget.updates.length})',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Parsed strictly on-device. Raw SMS text is never stored or sent to AI.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: widget.updates.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, idx) {
                  final u = widget.updates[idx];
                  final checked = _selectedIndices.contains(idx);
                  final icon = switch (u.type) {
                    SmsUpdateType.cardBillDue => Icons.credit_card_rounded,
                    SmsUpdateType.paymentConfirmation =>
                      Icons.check_circle_rounded,
                    SmsUpdateType.loanEmiDue => Icons.event_repeat_rounded,
                    SmsUpdateType.bankBalance => Icons.account_balance_rounded,
                  };
                  final color = u.type == SmsUpdateType.paymentConfirmation
                      ? FolioColors.emerald
                      : context.folioAccent;
                  return Container(
                    decoration: BoxDecoration(
                      color: context.folioSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: context.folioBorder),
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
                      secondary: Icon(icon, color: color, size: 20),
                      title: Text(
                        u.summary,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        CurrencyFormatter.formatInr(u.amount),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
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
                const SizedBox(width: 12),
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
