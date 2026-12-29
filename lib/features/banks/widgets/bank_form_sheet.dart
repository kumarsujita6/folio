import '../../../core/utils/money.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/folio_theme.dart';
import '../../../core/theme/folio_tokens.dart';
import '../../../core/utils/validators.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/folio_providers.dart';
import '../../cards/skins/card_skin.dart';
import '../../cards/skins/skin_carousel_picker.dart';

const List<String> kAccountTypes = ['Savings', 'Salary', 'Current'];

class BankFormSheet extends ConsumerStatefulWidget {
  const BankFormSheet({super.key, this.existing});

  final BankAccountEntry? existing;

  static Future<void> show(BuildContext context, {BankAccountEntry? existing}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BankFormSheet(existing: existing),
    );
  }

  @override
  ConsumerState<BankFormSheet> createState() => _BankFormSheetState();
}

class _BankFormSheetState extends ConsumerState<BankFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _bankCtrl;
  late final TextEditingController _nicknameCtrl;
  late final TextEditingController _last4Ctrl;
  late final TextEditingController _balanceCtrl;

  late String _accountType;
  late String _skinId;
  late bool _skinManuallyPicked;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _bankCtrl = TextEditingController(text: e?.bankName ?? '');
    _nicknameCtrl = TextEditingController(text: e?.accountNickname ?? '');
    _last4Ctrl = TextEditingController(text: e?.last4 ?? '');
    _balanceCtrl = TextEditingController(
      text: e != null && e.balanceKnown != false
          ? Money.edit(e.currentBalance)
          : '',
    );
    _accountType = e?.accountType ?? 'Savings';
    _skinId =
        e?.skinId ??
        CardSkins.suggestSkinId(institutionName: e?.bankName ?? '');
    _skinManuallyPicked = e != null;

    _bankCtrl.addListener(() {
      if (_skinManuallyPicked) return;
      setState(() {
        _skinId = CardSkins.suggestSkinId(institutionName: _bankCtrl.text);
      });
    });
    _last4Ctrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _bankCtrl.dispose();
    _nicknameCtrl.dispose();
    _last4Ctrl.dispose();
    _balanceCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(folioRepositoryProvider)
          .saveBankAccount(
            id: widget.existing?.id,
            bankName: _bankCtrl.text,
            accountNickname: _nicknameCtrl.text,
            accountType: _accountType,
            last4: _last4Ctrl.text,
            originalBalance: widget.existing?.currentBalance,
            balanceKnown: _balanceCtrl.text.trim().isNotEmpty,
            currentBalance: _balanceCtrl.text.trim().isEmpty
                ? 0
                : FolioValidators.parseAmount(_balanceCtrl.text),
            skinId: _skinId,
          );
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.78,
        maxChildSize: 0.92,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: context.folioBorderFocused,
                borderRadius: BorderRadius.circular(FolioRadius.pill),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                FolioSpacing.lg,
                FolioSpacing.sm,
                FolioSpacing.sm,
                FolioSpacing.xs,
              ),
              child: Row(
                children: [
                  Text(
                    widget.existing == null
                        ? 'Add Bank Account'
                        : 'Edit Bank Account',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(LucideIcons.x, size: 20),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
                  children: [
                    Text(
                      'CARD PALETTE',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 8),
                    SkinCarouselPicker(
                      selectedSkinId: _skinId,
                      previewHeader: _bankCtrl.text.trim(),
                      previewLast4: _last4Ctrl.text.trim(),
                      onSelected: (id) {
                        setState(() {
                          _skinId = id;
                          _skinManuallyPicked = true;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _bankCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Bank Name',
                        hintText: 'e.g. HDFC Bank, SBI, Federal Bank',
                      ),
                      validator: (v) =>
                          FolioValidators.requiredText(v, label: 'bank name'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nicknameCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Account Nickname',
                        hintText: 'e.g. Primary Salary, Emergency Fund',
                      ),
                      validator: (v) =>
                          FolioValidators.requiredText(v, label: 'nickname'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _last4Ctrl,
                            keyboardType: TextInputType.number,
                            maxLength: 4,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Last 4 Digits Only',
                              counterText: '',
                            ),
                            validator: (v) => FolioValidators.last4(v),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _accountType,
                            decoration: const InputDecoration(
                              labelText: 'Account Type',
                            ),
                            items: kAccountTypes
                                .map(
                                  (t) => DropdownMenuItem(
                                    value: t,
                                    child: Text(t),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _accountType = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _balanceCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Balance if known (\u20B9)',
                        prefixText: '\u20B9 ',
                      ),
                      validator: (v) => (v ?? '').trim().isEmpty
                          ? null
                          : FolioValidators.amount(v, label: 'balance'),
                    ),
                    const SizedBox(height: 22),
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        _saving
                            ? 'Encrypting & Saving\u2026'
                            : (widget.existing == null
                                  ? 'Save Account'
                                  : 'Update Account'),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
