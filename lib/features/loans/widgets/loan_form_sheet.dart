import '../../../core/utils/money.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/folio_theme.dart';
import '../../../core/theme/folio_tokens.dart';
import '../../../core/ui/folio_bubble_switch.dart';
import '../../../core/utils/validators.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/folio_providers.dart';
import '../../cards/skins/card_skin.dart';
import '../../cards/skins/skin_carousel_picker.dart';

const List<String> kLoanTypes = ['Home', 'Personal', 'Auto', 'Education', 'Other'];

class LoanFormSheet extends ConsumerStatefulWidget {
  const LoanFormSheet({super.key, this.existing});

  final LoanEntry? existing;

  static Future<void> show(BuildContext context, {LoanEntry? existing}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => LoanFormSheet(existing: existing),
    );
  }

  @override
  ConsumerState<LoanFormSheet> createState() => _LoanFormSheetState();
}

class _LoanFormSheetState extends ConsumerState<LoanFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _lenderCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emiAmountCtrl;
  late final TextEditingController _emiDayCtrl;
  late final TextEditingController _totalEmisCtrl;
  late final TextEditingController _paidEmisCtrl;

  late String _loanType;
  late int? _linkedBankId;
  late String _skinId;
  late bool _skinManuallyPicked;
  late bool _isPaid;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _lenderCtrl = TextEditingController(text: e?.lenderName ?? '');
    _nameCtrl = TextEditingController(text: e?.loanName ?? '');
    _emiAmountCtrl = TextEditingController(
      text: e != null && e.emiAmount > 0 ? Money.edit(e.emiAmount) : '',
    );
    _emiDayCtrl = TextEditingController(text: (e?.emiDay ?? 5).toString());
    _totalEmisCtrl = TextEditingController(text: (e?.totalEmis ?? 60).toString());
    _paidEmisCtrl = TextEditingController(text: (e?.paidEmis ?? 0).toString());
    _loanType = e?.loanType ?? 'Home';
    _linkedBankId = e?.linkedBankAccountId;
    _skinId = e?.skinId ??
        CardSkins.suggestSkinId(
          institutionName: e?.lenderName ?? '',
          productName: e?.loanName ?? '',
        );
    _skinManuallyPicked = e != null;
    _isPaid = e?.isPaidThisMonth ?? false;

    _lenderCtrl.addListener(_onNameChanged);
    _nameCtrl.addListener(_onNameChanged);
  }

  void _onNameChanged() {
    if (_skinManuallyPicked) return;
    setState(() {
      _skinId = CardSkins.suggestSkinId(
        institutionName: _lenderCtrl.text,
        productName: _nameCtrl.text,
      );
    });
  }

  @override
  void dispose() {
    _lenderCtrl.dispose();
    _nameCtrl.dispose();
    _emiAmountCtrl.dispose();
    _emiDayCtrl.dispose();
    _totalEmisCtrl.dispose();
    _paidEmisCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final totalEmis = int.parse(_totalEmisCtrl.text.trim());
      final paidEmis = int.tryParse(_paidEmisCtrl.text.trim()) ?? 0;
      await ref.read(folioRepositoryProvider).saveLoan(
            id: widget.existing?.id,
            lenderName: _lenderCtrl.text,
            loanName: _nameCtrl.text,
            loanType: _loanType,
            emiAmount: FolioValidators.parseAmount(_emiAmountCtrl.text),
            emiDay: int.parse(_emiDayCtrl.text.trim()),
            totalEmis: totalEmis,
            paidEmis: paidEmis.clamp(0, totalEmis),
            linkedBankAccountId: _linkedBankId,
            isPaidThisMonth: _isPaid,
            skinId: _skinId,
            remindersEnabled: ref.read(appSettingsProvider).remindersEnabled,
          );
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final banks = ref.watch(bankAccountsProvider).value ?? const [];
    final validLinkedBankId =
        banks.any((b) => b.id == _linkedBankId) ? _linkedBankId : null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.55,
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
                    widget.existing == null ? 'Add Loan / EMI' : 'Edit Loan / EMI',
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
                      previewHeader: _lenderCtrl.text.trim(),
                      previewLast4: 'EMI',
                      onSelected: (id) {
                        setState(() {
                          _skinId = id;
                          _skinManuallyPicked = true;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _lenderCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Lender Name',
                        hintText: 'e.g. HDFC Home Loans, SBI Auto',
                      ),
                      validator: (v) =>
                          FolioValidators.requiredText(v, label: 'lender name'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Loan Name',
                        hintText: 'e.g. Residence Mortgage',
                      ),
                      validator: (v) =>
                          FolioValidators.requiredText(v, label: 'loan name'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _loanType,
                      decoration: const InputDecoration(labelText: 'Loan Type'),
                      items: kLoanTypes
                          .map(
                            (t) => DropdownMenuItem(value: t, child: Text(t)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _loanType = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _emiAmountCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'EMI Amount (\u20B9)',
                              prefixText: '\u20B9 ',
                            ),
                            validator: (v) => FolioValidators.amount(
                              v,
                              label: 'EMI amount',
                              allowZero: false,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _emiDayCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(2),
                            ],
                            decoration: const InputDecoration(
                              labelText: 'EMI Day (1\u201331)',
                            ),
                            validator: (v) => FolioValidators.dayOfMonth(
                              v,
                              label: 'EMI day',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _totalEmisCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Total EMIs',
                            ),
                            validator: (v) => FolioValidators.positiveInt(
                              v,
                              label: 'Total EMIs',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _paidEmisCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'EMIs Paid',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int?>(
                      initialValue: validLinkedBankId,
                      decoration: const InputDecoration(
                        labelText: 'Linked Auto-Debit Bank (Optional)',
                      ),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('None'),
                        ),
                        ...banks.map(
                          (b) => DropdownMenuItem<int?>(
                            value: b.id,
                            child: Text(
                              '${b.bankName} \u00B7 ${b.accountNickname} (\u2022\u2022 ${b.last4})',
                            ),
                          ),
                        ),
                      ],
                      onChanged: (v) => setState(() => _linkedBankId = v),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Paid This Month',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          FolioBubbleSwitch(
                            value: _isPaid,
                            onChanged: (v) => setState(() => _isPaid = v),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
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
                                ? 'Save Loan'
                                : 'Update Loan'),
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
