import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/services/platform_channel_service.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/ui/folio_toast.dart';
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
      FolioToast.info(
        context,
        'Copied \u20B9${CurrencyFormatter.formatForClipboard(widget.remainingAmount)} \u2014 finish via BBPS inside your UPI app.',
      );
      Navigator.pop(context, ok);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasVpa = widget.card.billPayVpa != null &&
        widget.card.billPayVpa!.trim().isNotEmpty;
    final formatted = CurrencyFormatter.formatInr(widget.remainingAmount);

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
              'Pay ${widget.card.bankName} \u2022\u2022 ${widget.card.last4}',
              style: Theme.of(context).textTheme.titleLarge?.tabular,
            ),
            const SizedBox(height: FolioSpacing.xxs),
            Text(
              'Exact remaining due: $formatted',
              style: TextStyle(
                color: context.folioAccent,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ).tabular,
            ),
            const SizedBox(height: FolioSpacing.sm),

            if (hasVpa) ...[
              Container(
                padding: const EdgeInsets.all(FolioSpacing.sm),
                decoration: BoxDecoration(
                  color: context.folioWarning.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(FolioRadius.sm),
                  border: Border.all(
                    color: context.folioWarning.withValues(alpha: 0.30),
                    width: FolioBorders.hairline,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          LucideIcons.shieldCheck,
                          size: 16,
                          color: context.folioWarning,
                        ),
                        const SizedBox(width: FolioSpacing.xs),
                        Expanded(
                          child: Text(
                            'VPA: ${widget.card.billPayVpa}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: context.folioWarning,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: FolioSpacing.xxs),
                    Text(
                      'Always verify the recipient shows ${widget.card.bankName} inside your UPI app before entering your UPI PIN.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(FolioSpacing.sm),
                decoration: BoxDecoration(
                  color: context.folioSurface2,
                  borderRadius: BorderRadius.circular(FolioRadius.sm),
                  border: Border.all(
                    color: context.folioBorder,
                    width: FolioBorders.hairline,
                  ),
                ),
                child: Text(
                  'No bill-pay VPA saved for this card. Folio will copy $formatted to clipboard and open your chosen UPI app for BBPS bill payment.',
                  style: Theme.of(context).textTheme.bodySmall?.tabular,
                ),
              ),
            ],
            const SizedBox(height: FolioSpacing.md),

            if (_loading)
              const Padding(
                padding: EdgeInsets.all(FolioSpacing.lg),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              )
            else if (_apps.isEmpty)
              FolioPressScale(
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => hasVpa
                        ? _launchWithVpa(null)
                        : _launchBbpsFallback(null),
                    icon: const Icon(LucideIcons.externalLink, size: 17),
                    label: Text(
                      hasVpa
                          ? 'Open UPI App ($formatted)'
                          : 'Copy \u20B9 & Open UPI App',
                    ),
                  ),
                ),
              )
            else ...[
              Text(
                'CHOOSE UPI APP',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              const SizedBox(height: FolioSpacing.xs),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _apps.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: FolioSpacing.xs),
                  itemBuilder: (context, idx) {
                    final app = _apps[idx];
                    final isPreferred =
                        app.packageName == widget.card.preferredUpiPackage;
                    return Container(
                      decoration: BoxDecoration(
                        color: context.folioSurface1,
                        borderRadius: BorderRadius.circular(FolioRadius.md),
                        border: Border.all(
                          color: isPreferred
                              ? context.folioAccent
                              : context.folioBorder,
                          width: FolioBorders.hairline,
                        ),
                      ),
                      child: ListTile(
                        dense: true,
                        leading: Icon(
                          LucideIcons.wallet,
                          size: 19,
                          color: isPreferred
                              ? context.folioAccent
                              : context.folioTextSecondary,
                        ),
                        title: Text(
                          app.appName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          hasVpa
                              ? 'Pre-fill exact amount'
                              : 'Copy \u20B9 & launch',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        trailing: Icon(
                          LucideIcons.chevronRight,
                          size: 18,
                          color: context.folioTextMuted,
                        ),
                        onTap: () => hasVpa
                            ? _launchWithVpa(app.packageName)
                            : _launchBbpsFallback(app.packageName),
                      ),
                    );
                  },
                ),
              ),
              if (hasVpa) ...[
                const SizedBox(height: FolioSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: () => _launchBbpsFallback(
                      widget.card.preferredUpiPackage,
                    ),
                    icon: const Icon(LucideIcons.copy, size: 15),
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
