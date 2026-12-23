import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/ui/folio_bubble_switch.dart';

class PdfPasswordSubmission {
  const PdfPasswordSubmission({
    required this.password,
    required this.rememberForCard,
  });

  final String password;
  final bool rememberForCard;
}

/// Sleek bottom sheet prompting for a password-protected bank statement PDF.
/// Includes a "Remember for this card" toggle and Indian bank format hints.
class PdfPasswordSheet extends StatefulWidget {
  const PdfPasswordSheet({
    super.key,
    required this.fileName,
    this.cardLabel,
    this.showWrongPasswordError = false,
  });

  final String fileName;
  final String? cardLabel;
  final bool showWrongPasswordError;

  static Future<PdfPasswordSubmission?> show(
    BuildContext context, {
    required String fileName,
    String? cardLabel,
    bool showWrongPasswordError = false,
  }) {
    return showModalBottomSheet<PdfPasswordSubmission>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => PdfPasswordSheet(
        fileName: fileName,
        cardLabel: cardLabel,
        showWrongPasswordError: showWrongPasswordError,
      ),
    );
  }

  @override
  State<PdfPasswordSheet> createState() => _PdfPasswordSheetState();
}

class _PdfPasswordSheetState extends State<PdfPasswordSheet> {
  final _ctrl = TextEditingController();
  bool _obscure = true;
  bool _remember = true;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _ctrl.text.trim();
    if (value.isEmpty) return;
    HapticFeedback.lightImpact();
    Navigator.pop(
      context,
      PdfPasswordSubmission(
        password: value,
        rememberForCard: _remember,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.of(context).viewInsets;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        FolioSpacing.lg,
        FolioSpacing.sm,
        FolioSpacing.lg,
        FolioSpacing.xl + insets.bottom,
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
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: context.folioAccent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(FolioRadius.sm),
                  border: Border.all(
                    color: context.folioAccent.withValues(alpha: 0.30),
                    width: FolioBorders.hairline,
                  ),
                ),
                child: Icon(
                  LucideIcons.lock,
                  color: context.folioAccent,
                  size: 19,
                ),
              ),
              const SizedBox(width: FolioSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Unlock Statement PDF',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      widget.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: FolioSpacing.md),
          if (widget.showWrongPasswordError)
            Container(
              margin: const EdgeInsets.only(bottom: FolioSpacing.sm),
              padding: const EdgeInsets.symmetric(
                horizontal: FolioSpacing.sm,
                vertical: FolioSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: context.folioError.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(FolioRadius.sm),
                border: Border.all(
                  color: context.folioError.withValues(alpha: 0.30),
                  width: FolioBorders.hairline,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.circleAlert,
                    size: 16,
                    color: context.folioError,
                  ),
                  const SizedBox(width: FolioSpacing.xs),
                  Expanded(
                    child: Text(
                      'That password did not unlock this PDF. Please try again.',
                      style: TextStyle(
                        color: context.folioError,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          TextField(
            controller: _ctrl,
            autofocus: true,
            obscureText: _obscure,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'PDF Password',
              hintText: 'Enter statement password',
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure ? LucideIcons.eye : LucideIcons.eyeOff,
                  size: 19,
                ),
              ),
            ),
          ),
          const SizedBox(height: FolioSpacing.sm),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'COMMON INDIAN BANK FORMATS',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                      ),
                ),
                const SizedBox(height: FolioSpacing.xxs),
                Text(
                  'HDFC / ICICI / Axis: FIRST4NAME+DDMM (e.g. AMIT1408)\nSBI / Kotak / IDFC: DDMMYYYY or FIRST4NAME+YYYY\nDecrypted 100% locally \u2014 raw PDF is never stored.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        height: 1.45,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: FolioSpacing.xs),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.cardLabel != null
                            ? 'Remember for ${widget.cardLabel}'
                            : 'Remember for matched card',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Stored encrypted on this device',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                FolioBubbleSwitch(
                  value: _remember,
                  onChanged: (v) => setState(() => _remember = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: FolioSpacing.sm),
          Row(
            children: [
              Expanded(
                child: FolioPressScale(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: FolioSpacing.sm,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(FolioRadius.sm),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
              ),
              const SizedBox(width: FolioSpacing.sm),
              Expanded(
                flex: 2,
                child: FolioPressScale(
                  child: FilledButton.icon(
                    onPressed: _submit,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: FolioSpacing.sm,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(FolioRadius.sm),
                      ),
                    ),
                    icon: const Icon(LucideIcons.lockOpen, size: 17),
                    label: const Text(
                      'Unlock & Parse',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
