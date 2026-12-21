import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/platform_channel_service.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/folio_providers.dart';

/// Offline UPI Quick-Pay picker sheet.
/// Returns `true` if a UPI app was launched so the caller can show the advisory
/// return confirmation prompt upon resume (never blindly auto-marking Paid).
class UpiPaySheet extends ConsumerStatefulWidget {
  const UpiPaySheet({
    super.key,
    required this.card,
    required this.remainingAmount,
  });

  final CreditCardEntry card;
  final double remainingAmount;

  static Future<bool> show(
    BuildContext context, {
    required CreditCardEntry card,
    required double remainingAmount,
  }) async {
    final launched = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => UpiPaySheet(
        card: card,
        remainingAmount: remainingAmount,
      ),
    );
    return launched ?? false;
  }

  @override
  ConsumerState<UpiPaySheet> createState() => _UpiPaySheetState();
}

class _UpiPaySheetState extends ConsumerState<UpiPaySheet> {
  List<UpiAppInfo> _apps = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadApps);
  }

  Future<void> _loadApps() async {
    final apps = await ref.read(upiQuickPayServiceProvider).getInstalledApps();
    if (!mounted) return;
    setState(() {
      _apps = apps;
      _loading = false;
    });
  }

  Future<void> _copyAmount() async {
    final plain = CurrencyFormatter.formatForClipboard(widget.remainingAmount);
    await Clipboard.setData(ClipboardData(text: plain));
  }

  Future<void> _launchWithVpa(String? packageName) async {
    HapticFeedback.lightImpact();
    final vpa = widget.card.billPayVpa?.trim() ?? '';
    final service = ref.read(upiQuickPayServiceProvider);
    final ok = await service.launchPay(
      vpa: vpa,
      bankName: widget.card.bankName,
      amount: widget.remainingAmount,
      last4: widget.card.last4,
      packageName: packageName,
    );
    if (packageName != null) {
      await ref
          .read(folioRepositoryProvider)
          .updateCardPreferredUpiApp(widget.card.id, packageName);
    }
    if (mounted) {
      Navigator.pop(context, ok);
    }
  }

  Future<void> _launchBbpsFallback(String? packageName) async {
    HapticFeedback.lightImpact();
    await _copyAmount();
    final ok = await ref
        .read(upiQuickPayServiceProvider)
        .launchAppOnly(packageName: packageName);
    if (packageName != null) {
      await ref
          .read(folioRepositoryProvider)
          .updateCardPreferredUpiApp(widget.card.id, packageName);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Copied \u20B9${CurrencyFormatter.formatForClipboard(widget.remainingAmount)} \u2014 finish via BBPS inside your UPI app.',
          ),
        ),
      );
      Navigator.pop(context, ok);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasVpa =
        widget.card.billPayVpa != null && widget.card.billPayVpa!.trim().isNotEmpty;
    final formatted = CurrencyFormatter.formatInr(widget.remainingAmount);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
              'Pay ${widget.card.bankName} \u2022\u2022 ${widget.card.last4}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Exact remaining due: $formatted',
              style: TextStyle(
                color: context.folioAccent,
                fontSize: 14,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 12),

            if (hasVpa) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: FolioColors.amber.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: FolioColors.amber.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.verified_user_outlined,
                          size: 16,
                          color: FolioColors.amber,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            'VPA: ${widget.card.billPayVpa}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: FolioColors.amber,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Always verify the recipient shows ${widget.card.bankName} inside your UPI app before entering your UPI PIN.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.folioElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: context.folioBorder),
                ),
                child: Text(
                  'No bill-pay VPA saved for this card. Folio will copy $formatted to clipboard and open your chosen UPI app for BBPS bill payment.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
            const SizedBox(height: 14),

            if (_loading)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              )
            else if (_apps.isEmpty)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () =>
                      hasVpa ? _launchWithVpa(null) : _launchBbpsFallback(null),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: Text(
                    hasVpa
                        ? 'Open UPI App ($formatted)'
                        : 'Copy \u20B9 & Open UPI App',
                  ),
                ),
              )
            else ...[
              Text(
                'CHOOSE UPI APP',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      letterSpacing: 1.1,
                    ),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _apps.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, idx) {
                    final app = _apps[idx];
                    final isPreferred =
                        app.packageName == widget.card.preferredUpiPackage;
                    return Container(
                      decoration: BoxDecoration(
                        color: context.folioSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isPreferred
                              ? context.folioAccent
                              : context.folioBorder,
                        ),
                      ),
                      child: ListTile(
                        dense: true,
                        leading: Icon(
                          Icons.account_balance_wallet_rounded,
                          color: isPreferred
                              ? context.folioAccent
                              : context.folioTextSecondary,
                        ),
                        title: Text(
                          app.appName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          hasVpa ? 'Pre-fill exact amount' : 'Copy \u20B9 & launch',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => hasVpa
                            ? _launchWithVpa(app.packageName)
                            : _launchBbpsFallback(app.packageName),
                      ),
                    );
                  },
                ),
              ),
              if (hasVpa) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: () => _launchBbpsFallback(
                      widget.card.preferredUpiPackage,
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text('Copy \u20B9 & Pay via BBPS instead'),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
