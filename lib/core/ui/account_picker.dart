import 'package:flutter_motion_kit/flutter_motion_kit.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../theme/folio_colors.dart';
import '../theme/folio_theme.dart';

Future<int?> pickAccount(
  BuildContext context,
  List<BankAccountEntry> accounts, {
  required String title,
  int? linkedId,
  String? emptyChoice,
}) {
  var index = accounts.indexWhere((b) => b.id == linkedId);
  if (index < 0) index = 0;
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => StatefulBuilder(
      builder: (context, refresh) {
        final type = Theme.of(context).textTheme;
        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: type.titleLarge),
                if (accounts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Add a bank account in Money to link a payment.',
                    ),
                  )
                else ...[
                  const SizedBox(height: FolioSpacing.sm),
                  AccountPocket(
                    accounts: accounts,
                    index: index,
                    linked: linkedId == accounts[index].id,
                    onChanged: (i) => refresh(() => index = i),
                  ),
                  const SizedBox(height: FolioSpacing.sm),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: FolioSpacing.xs,
                    children: [
                      for (final (i, b) in accounts.indexed)
                        ChoiceChip(
                          showCheckmark: false,
                          selected: index == i,
                          label: Text(
                            '${b.bankName} \u2022\u2022 ${b.last4}',
                            style: type.labelMedium!.tabular.copyWith(
                              color: index == i
                                  ? context.folioOnPrimaryCta
                                  : context.folioTextPrimary,
                            ),
                          ),
                          onSelected: (_) => refresh(() => index = i),
                        ),
                    ],
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, accounts[index].id),
                    child: const Text('Use account'),
                  ),
                ],
                if (emptyChoice != null)
                  TextButton(
                    onPressed: () => Navigator.pop(context, 0),
                    child: Text(emptyChoice),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class AccountPocket extends StatelessWidget {
  const AccountPocket({
    super.key,
    required this.accounts,
    required this.index,
    required this.onChanged,
    this.linked = false,
  });
  final List<BankAccountEntry> accounts;
  final int index;
  final ValueChanged<int> onChanged;
  final bool linked;

  static const palettes = [
    [Color(0xFF305BB0), Color(0xFF17326A)],
    [Color(0xFF427B9F), Color(0xFF16385E)],
    [Color(0xFF755093), Color(0xFF34254F)],
    [Color(0xFF316784), Color(0xFF122345)],
  ];

  @override
  Widget build(BuildContext context) => ClipRect(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: 330,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.25,
          child: WalletPocketCarousel(
            selectedIndex: index,
            onSelected: onChanged,
            isLinked: linked,
            accentColor: context.folioAccent,
            linkedColor: context.folioSuccess,
            pocketColor: const Color(0xFF1A2234),
            cards: [
              for (final b in accounts)
                WalletPocketCard(
                  id: b.id.toString(),
                  title: b.bankName,
                  subtitle: b.accountNickname,
                  last4: b.last4,
                  gradientColors:
                      palettes[b.bankName.codeUnits.fold<int>(
                            0,
                            (n, c) => n + c,
                          ) %
                          palettes.length],
                  badgeColor: context.folioTextPrimary,
                  badgeLabel: '${b.bankName} \u2022\u2022 ${b.last4}',
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
