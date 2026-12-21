import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/folio_providers.dart';
import '../skins/card_skin.dart';
import '../skins/procedural_card_widget.dart';
import '../skins/skin_carousel_picker.dart';

const List<String> kCardNetworks = [
  'Visa',
  'Mastercard',
  'RuPay',
  'Amex',
  'Other',
];

/// Modal sheet to add or edit a credit card.
/// Strictly enforces Last 4 Digits Only -- never asks for full numbers, CVV,
/// PIN, or expiry dates.
class CardFormSheet extends ConsumerStatefulWidget {
  const CardFormSheet({super.key, this.existing});

  final CreditCardEntry? existing;

  static Future<void> show(BuildContext context, {CreditCardEntry? existing}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => CardFormSheet(existing: existing),
    );
  }

  @override
  ConsumerState<CardFormSheet> createState() => _CardFormSheetState();
}

class _CardFormSheetState extends ConsumerState<CardFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _bankCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _last4Ctrl;
  late final TextEditingController _limitCtrl;
  late final TextEditingController _statementDayCtrl;
  late final TextEditingController _dueDayCtrl;
  late final TextEditingController _totalDueCtrl;
  late final TextEditingController _minDueCtrl;
  late final TextEditingController _paidCtrl;

  late String _network;
  late String _skinId;
  late String _suggestedSkinId;
  late bool _skinManuallyPicked;
  late bool _isPaid;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _bankCtrl = TextEditingController(text: e?.bankName ?? '');
    _nameCtrl = TextEditingController(text: e?.cardName ?? '');
    _last4Ctrl = TextEditingController(text: e?.last4 ?? '');
    _limitCtrl = TextEditingController(
      text: e != null && e.creditLimit > 0 ? e.creditLimit.toStringAsFixed(0) : '',
    );
    _statementDayCtrl = TextEditingController(
      text: (e?.statementDay ?? 15).toString(),
    );
    _dueDayCtrl = TextEditingController(text: (e?.dueDay ?? 5).toString());
    _totalDueCtrl = TextEditingController(
      text: e != null && e.totalDue > 0 ? e.totalDue.toStringAsFixed(0) : '',
    );
    _minDueCtrl = TextEditingController(
      text: e != null && e.minDue > 0 ? e.minDue.toStringAsFixed(0) : '',
    );
    _paidCtrl = TextEditingController(
      text: e != null && e.paidAmount > 0 ? e.paidAmount.toStringAsFixed(0) : '',
    );

    _network = e?.network ?? 'Visa';
    _suggestedSkinId = CardSkins.suggestSkinId(
      institutionName: e?.bankName ?? '',
      productName: e?.cardName ?? '',
    );
    _skinId = e?.skinId ?? _suggestedSkinId;
    _skinManuallyPicked = e != null;
    _isPaid = e?.isPaidThisCycle ?? false;

    _bankCtrl.addListener(_onIdentityChanged);
    _nameCtrl.addListener(_onIdentityChanged);
    _last4Ctrl.addListener(() => setState(() {}));
  }

  void _onIdentityChanged() {
    final suggestion = CardSkins.suggestSkinId(
      institutionName: _bankCtrl.text,
      productName: _nameCtrl.text,
    );
    setState(() {
      _suggestedSkinId = suggestion;
      if (!_skinManuallyPicked) {
        _skinId = suggestion;
      }
    });
  }

  @override
  void dispose() {
    _bankCtrl.dispose();
    _nameCtrl.dispose();
    _last4Ctrl.dispose();
    _limitCtrl.dispose();
    _statementDayCtrl.dispose();
    _dueDayCtrl.dispose();
    _totalDueCtrl.dispose();
    _minDueCtrl.dispose();
    _paidCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final remindersEnabled = ref.read(appSettingsProvider).remindersEnabled;
      final id = await ref.read(folioRepositoryProvider).saveCard(
            id: widget.existing?.id,
            bankName: _bankCtrl.text,
            cardName: _nameCtrl.text,
            network: _network,
            last4: _last4Ctrl.text,
            creditLimit: FolioValidators.parseAmount(_limitCtrl.text),
            statementDay: int.parse(_statementDayCtrl.text.trim()),
            dueDay: int.parse(_dueDayCtrl.text.trim()),
            totalDue: FolioValidators.parseAmount(_totalDueCtrl.text),
            minDue: FolioValidators.parseAmount(_minDueCtrl.text),
            paidAmount: FolioValidators.parseAmount(_paidCtrl.text),
            isPaidThisCycle: _isPaid,
            skinId: _skinId,
            remindersEnabled: remindersEnabled,
          );
      ref.read(selectedCardIdProvider.notifier).select(id);
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets;
    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: DraggableScrollableSheet(
        initialChildSize: 0.9,
        maxChildSize: 0.96,
        minChildSize: 0.6,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.folioBorder,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
                child: Row(
                  children: [
                    Text(
                      widget.existing == null
                          ? 'Add Credit Card'
                          : 'Edit Credit Card',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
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
                      // Live procedural preview
                      ProceduralCardWidget(
                        skinId: _skinId,
                        headerTitle: _bankCtrl.text.trim().isEmpty
                            ? 'BANK NAME'
                            : _bankCtrl.text.trim(),
                        subtitle: _nameCtrl.text.trim().isEmpty
                            ? 'Card Name'
                            : _nameCtrl.text.trim(),
                        last4: _last4Ctrl.text.trim().isEmpty
                            ? '\u2022\u2022\u2022\u2022'
                            : _last4Ctrl.text.trim(),
                        network: _network,
                      ),
                      const SizedBox(height: 16),

                      // Privacy reassurance banner
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: FolioColors.emerald.withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: FolioColors.emerald.withValues(alpha: 0.25),
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.shield_outlined,
                              size: 16,
                              color: FolioColors.emerald,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Last 4 digits only. Never enter full card numbers, CVV, PIN, or expiry.',
                                style: TextStyle(
                                  color: FolioColors.emerald,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      Text(
                        'CARD SKIN',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: 8),
                      SkinCarouselPicker(
                        selectedSkinId: _skinId,
                        suggestedSkinId: _suggestedSkinId,
                        previewHeader: _bankCtrl.text.trim(),
                        previewLast4: _last4Ctrl.text.trim(),
                        onSelected: (id) {
                          setState(() {
                            _skinId = id;
                            _skinManuallyPicked = true;
                          });
                        },
                      ),
                      const SizedBox(height: 18),

                      TextFormField(
                        controller: _bankCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Bank / Issuer',
                          hintText: 'e.g. HDFC, Axis, SBI, ICICI',
                        ),
                        validator: (v) =>
                            FolioValidators.requiredText(v, label: 'bank name'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nameCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Card Name',
                          hintText: 'e.g. Infinia, Cashback, Coral',
                        ),
                        validator: (v) =>
                            FolioValidators.requiredText(v, label: 'card name'),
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
                                hintText: '4682',
                                counterText: '',
                              ),
                              validator: (v) => FolioValidators.last4(v),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _network,
                              decoration:
                                  const InputDecoration(labelText: 'Network'),
                              items: kCardNetworks
                                  .map(
                                    (n) => DropdownMenuItem(
                                      value: n,
                                      child: Text(n),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _network = v);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _statementDayCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(2),
                              ],
                              decoration: const InputDecoration(
                                labelText: 'Statement Day',
                                hintText: '1\u201331',
                              ),
                              validator: (v) => FolioValidators.dayOfMonth(
                                v,
                                label: 'Statement day',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _dueDayCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(2),
                              ],
                              decoration: const InputDecoration(
                                labelText: 'Due Day',
                                hintText: '1\u201331',
                              ),
                              validator: (v) => FolioValidators.dayOfMonth(
                                v,
                                label: 'Due day',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: _limitCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Credit Limit (\u20B9)',
                          prefixText: '\u20B9 ',
                        ),
                        validator: (v) => FolioValidators.amount(
                          v,
                          label: 'credit limit',
                        ),
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _totalDueCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Total Due (\u20B9)',
                                prefixText: '\u20B9 ',
                              ),
                              validator: (v) => FolioValidators.amount(
                                v,
                                label: 'total due',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _minDueCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Min Due (\u20B9)',
                                prefixText: '\u20B9 ',
                              ),
                              validator: (v) => FolioValidators.amount(
                                v,
                                label: 'min due',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: _paidCtrl,
                        enabled: !_isPaid,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Already Paid This Cycle (\u20B9)',
                          prefixText: '\u20B9 ',
                        ),
                        validator: (v) => FolioValidators.amount(
                          v,
                          label: 'paid amount',
                        ),
                      ),
                      const SizedBox(height: 8),

                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Mark Paid This Cycle',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: const Text(
                          'Cancels scheduled due-date reminders for this card',
                        ),
                        value: _isPaid,
                        onChanged: (v) => setState(() => _isPaid = v),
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
                                  ? 'Save to Vault'
                                  : 'Update Card'),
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
          );
        },
      ),
    );
  }
}
