import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons_500.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/folio_theme.dart';
import '../../../core/ui/folio_toast.dart';
import '../../../data/providers/folio_providers.dart';
import '../banks/screens/banks_screen.dart';
import '../cards/screens/cards_home_screen.dart';
import '../loans/screens/loans_screen.dart';
import '../settings/screens/settings_screen.dart';

/// Main 4-tab shell (Cards, Loans, Banks, Settings) with crisp light haptics
/// and uniform Lucide iconography (2.0 stroke inactive, 2.5 stroke active).
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  /// Matches `NavigationBar` height (`66dp`) for [FolioToastInsets] clearance.
  static const double navBarHeight = 66.0;

  /// Matches `CardDock` approximate height (`104dp`) so toasts clear `ALL (N)`.
  static const double cardDockHeight = 104.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabIndex = ref.watch(selectedTabProvider);
    final summary = ref.watch(cashFlowSummaryProvider);
    final hasCards =
        (ref.watch(creditCardsProvider).value ?? const []).isNotEmpty;
    final cascadeProgress = ref.watch(walletCascadeProgressProvider);
    final navOpacity = tabIndex == 0
        ? (1.0 - (cascadeProgress / 0.35)).clamp(0.0, 1.0)
        : 1.0;

    final bottomChrome = tabIndex == 0 && hasCards
        ? navBarHeight + cardDockHeight
        : (navOpacity > 0.1 ? navBarHeight : 0.0);

    return FolioToastInsets(
      bottomChromeHeight: bottomChrome,
      child: Scaffold(
        extendBody: navOpacity < 0.99,
        body: IndexedStack(
          index: tabIndex,
          children: const [
            CardsHomeScreen(),
            LoansScreen(),
            BanksScreen(),
            SettingsScreen(),
          ],
        ),
        bottomNavigationBar: navOpacity <= 0.01
            ? const SizedBox.shrink()
            : IgnorePointer(
                ignoring: navOpacity < 0.08,
                child: Opacity(
                  opacity: navOpacity,
                  child: Container(
                    decoration: BoxDecoration(
                      color: context.folioSurface,
                      border: Border(
                        top: BorderSide(color: context.folioBorder),
                      ),
                    ),
                    child: NavigationBar(
                      height: navBarHeight,
                      backgroundColor: context.folioSurface,
                      indicatorColor:
                          context.folioAccent.withValues(alpha: 0.14),
                      labelBehavior:
                          NavigationDestinationLabelBehavior.alwaysShow,
                      selectedIndex: tabIndex,
                      onDestinationSelected: (idx) {
                        if (idx != tabIndex) {
                          HapticFeedback.lightImpact();
                          ref.read(selectedTabProvider.notifier).setTab(idx);
                        }
                      },
                      destinations: [
                        NavigationDestination(
                          icon: Badge(
                            isLabelVisible: summary.unpaidCardCount > 0,
                            label: Text('${summary.unpaidCardCount}'),
                            child: Icon(
                              LucideIcons.creditCard,
                              size: 21,
                              color: context.folioTextMuted,
                            ),
                          ),
                          selectedIcon: Badge(
                            isLabelVisible: summary.unpaidCardCount > 0,
                            label: Text('${summary.unpaidCardCount}'),
                            child: Icon(
                              LucideIcons500.creditCard,
                              size: 21,
                              color: context.folioAccent,
                            ),
                          ),
                          label: 'Cards',
                        ),
                        NavigationDestination(
                          icon: Badge(
                            isLabelVisible: summary.unpaidLoanCount > 0,
                            label: Text('${summary.unpaidLoanCount}'),
                            child: Icon(
                              LucideIcons.receiptIndianRupee,
                              size: 21,
                              color: context.folioTextMuted,
                            ),
                          ),
                          selectedIcon: Badge(
                            isLabelVisible: summary.unpaidLoanCount > 0,
                            label: Text('${summary.unpaidLoanCount}'),
                            child: Icon(
                              LucideIcons500.receiptIndianRupee,
                              size: 21,
                              color: context.folioAccent,
                            ),
                          ),
                          label: 'Loans',
                        ),
                        NavigationDestination(
                          icon: Icon(
                            LucideIcons.landmark,
                            size: 21,
                            color: context.folioTextMuted,
                          ),
                          selectedIcon: Icon(
                            LucideIcons500.landmark,
                            size: 21,
                            color: context.folioAccent,
                          ),
                          label: 'Banks',
                        ),
                        NavigationDestination(
                          icon: Icon(
                            LucideIcons.settings,
                            size: 21,
                            color: context.folioTextMuted,
                          ),
                          selectedIcon: Icon(
                            LucideIcons500.settings,
                            size: 21,
                            color: context.folioAccent,
                          ),
                          label: 'Settings',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
