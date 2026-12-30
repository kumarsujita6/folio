import 'package:material_ui/material_ui.dart';

import '../motion/folio_tactile_ui.dart';
import '../../data/db/app_database.dart';
import '../theme/folio_colors.dart';

Future<int?> pickAccount(
  BuildContext context,
  List<BankAccountEntry> accounts, {
  required String title,
  int? linkedId,
  String? emptyChoice,
}) {
  var index = accounts.indexWhere((b) => b.id == linkedId);
  if (index < 0) index = 0;
  var phase = PocketLinkPhase.idle;
  const palettes = [
    [Color(0xFF305BB0), Color(0xFF17326A)],
    [Color(0xFF427B9F), Color(0xFF16385E)],
    [Color(0xFF755093), Color(0xFF34254F)],
    [Color(0xFF316784), Color(0xFF122345)],
  ];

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
                  ClipRect(
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.25,
                      child: TactileWalletPocketPicker(
                        selectedIndex: index,
                        phase: phase,
                        cards: [
                          for (final (i, b) in accounts.indexed)
                            PocketAccountCard(
                              id: b.id.toString(),
                              title: b.bankName,
                              subtitle: b.accountNickname,
                              last4: b.last4,
                              colors: palettes[i % palettes.length],
                            ),
                        ],
                        onSelected: (i) {
                          if (phase == PocketLinkPhase.idle) {
                            refresh(() => index = i);
                          }
                        },
                        primaryActionLabel: switch (phase) {
                          PocketLinkPhase.idle => 'Use account',
                          PocketLinkPhase.connecting => 'Selecting\u2026',
                          PocketLinkPhase.linked => 'Selected',
                        },
                        onPrimaryAction: () async {
                          if (phase != PocketLinkPhase.idle) return;
                          final id = accounts[index].id;
                          if (!MediaQuery.disableAnimationsOf(context)) {
                            refresh(() => phase = PocketLinkPhase.connecting);
                            await Future<void>.delayed(
                              const Duration(milliseconds: 360),
                            );
                            if (!context.mounted ||
                                ModalRoute.of(context)?.isCurrent != true) {
                              return;
                            }
                            refresh(() => phase = PocketLinkPhase.linked);
                            await Future<void>.delayed(
                              const Duration(milliseconds: 420),
                            );
                            if (!context.mounted ||
                                ModalRoute.of(context)?.isCurrent != true) {
                              return;
                            }
                          }
                          Navigator.pop(context, id);
                        },
                      ),
                    ),
                  ),
                ],
                if (emptyChoice != null)
                  TextButton(
                    onPressed: phase == PocketLinkPhase.idle
                        ? () => Navigator.pop(context, 0)
                        : null,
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
