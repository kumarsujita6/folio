import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';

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
      padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + insets.bottom),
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
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: FolioColors.champagneGold.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: FolioColors.champagneGold.withValues(alpha: 0.35),
                  ),
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  color: FolioColors.champagneGold,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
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
          const SizedBox(height: 16),
          if (widget.showWrongPasswordError)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: FolioColors.crimson.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: FolioColors.crimson.withValues(alpha: 0.35),
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 16,
                    color: FolioColors.crimson,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'That password did not unlock this PDF. Please try again.',
                      style: TextStyle(
                        color: FolioColors.crimson,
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
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.folioElevated,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: context.folioBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'COMMON INDIAN BANK FORMATS',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        letterSpacing: 1.0,
                      ),
                ),
                const SizedBox(height: 5),
                Text(
                  'HDFC / ICICI / Axis: FIRST4NAME+DDMM (e.g. AMIT1408)\nSBI / Kotak / IDFC: DDMMYYYY or FIRST4NAME+YYYY\nDecrypted 100% locally \u2014 raw PDF is never stored.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        height: 1.45,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(
              widget.cardLabel != null
                  ? 'Remember for ${widget.cardLabel}'
                  : 'Remember for matched card',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              'Stored inside the AES-256 SQLCipher vault',
              style: TextStyle(fontSize: 12),
            ),
            value: _remember,
            onChanged: (v) => setState(() => _remember = v),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.lock_open_rounded, size: 18),
                  label: const Text(
                    'Unlock & Parse',
                    style: TextStyle(fontWeight: FontWeight.w700),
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
