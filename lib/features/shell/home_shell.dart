import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons_500.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/folio_floating_dock.dart';
import '../../../core/ui/folio_toast.dart';
import '../../../data/providers/folio_providers.dart';
import '../banks/screens/banks_screen.dart';
import '../cards/screens/cards_home_screen.dart';
import '../loans/screens/loans_screen.dart';
import '../settings/screens/settings_screen.dart';

/// Main 4-tab shell (Cards, Loans, Banks, Settings) floating a frosted glass
/// pill dock edge-to-edge above scrollable content.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabIndex = ref.watch(selectedTabProvider);
    final summary = ref.watch(cashFlowSummaryProvider);
    final cascadeProgress = ref.watch(walletCascadeProgressProvider);
    final dockOpacity = tabIndex == 0
        ? (1.0 - (cascadeProgress / 0.35)).clamp(0.0, 1.0)
        : 1.0;

    final viewPaddingBottom = MediaQuery.viewPaddingOf(context).bottom;
    final bottomChrome =
        dockOpacity > 0.1 ? FolioFloatingDock.totalChromeHeight : 0.0;

    return FolioToastInsets(
      bottomChromeHeight: bottomChrome,
      child: Scaffold(
        extendBody: true,
        body: Stack(
          children: [
            Positioned.fill(
              child: IndexedStack(
                index: tabIndex,
                children: const [
                  CardsHomeScreen(),
                  LoansScreen(),
                  BanksScreen(),
                  SettingsScreen(),
                ],
              ),
            ),
            if (dockOpacity > 0.01)
              Positioned(
                left: FolioFloatingDock.horizontalMargin,
                right: FolioFloatingDock.horizontalMargin,
                bottom: viewPaddingBottom + FolioFloatingDock.bottomMargin,
                child: IgnorePointer(
                  ignoring: dockOpacity < 0.08,
                  child: Opacity(
                    opacity: dockOpacity,
                    child: FolioFloatingDock(
                      selectedIndex: tabIndex,
                      onSelected: (idx) {
                        ref.read(selectedTabProvider.notifier).setTab(idx);
                      },
                      items: [
                        FolioDockItem(
                          icon: LucideIcons.creditCard,
                          activeIcon: LucideIcons500.creditCard,
                          label: 'Cards',
                          badgeCount: summary.unpaidCardCount,
                        ),
                        FolioDockItem(
                          icon: LucideIcons.receiptIndianRupee,
                          activeIcon: LucideIcons500.receiptIndianRupee,
                          label: 'Loans',
                          badgeCount: summary.unpaidLoanCount,
                        ),
                        const FolioDockItem(
                          icon: LucideIcons.landmark,
                          activeIcon: LucideIcons500.landmark,
                          label: 'Banks',
                        ),
                        const FolioDockItem(
                          icon: LucideIcons.settings,
                          activeIcon: LucideIcons500.settings,
                          label: 'Settings',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
