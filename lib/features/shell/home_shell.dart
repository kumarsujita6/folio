import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/folio_theme.dart';
import '../../../data/providers/folio_providers.dart';
import '../banks/screens/banks_screen.dart';
import '../cards/screens/cards_home_screen.dart';
import '../loans/screens/loans_screen.dart';
import '../settings/screens/settings_screen.dart';

/// Main 4-tab shell (Cards, Loans, Banks, Settings) with crisp light haptics.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabIndex = ref.watch(selectedTabProvider);
    final summary = ref.watch(cashFlowSummaryProvider);
    final cascadeProgress = ref.watch(walletCascadeProgressProvider);
    final navOpacity = tabIndex == 0
        ? (1.0 - (cascadeProgress / 0.35)).clamp(0.0, 1.0)
        : 1.0;

    return Scaffold(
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
          border: Border(top: BorderSide(color: context.folioBorder)),
        ),
        child: NavigationBar(
          height: 66,
          backgroundColor: context.folioSurface,
          indicatorColor: context.folioAccent.withValues(alpha: 0.16),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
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
                child: const Icon(Icons.credit_card_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: summary.unpaidCardCount > 0,
                label: Text('${summary.unpaidCardCount}'),
                child: Icon(Icons.credit_card_rounded, color: context.folioAccent),
              ),
              label: 'Cards',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: summary.unpaidLoanCount > 0,
                label: Text('${summary.unpaidLoanCount}'),
                child: const Icon(Icons.receipt_long_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: summary.unpaidLoanCount > 0,
                label: Text('${summary.unpaidLoanCount}'),
                child:
                    Icon(Icons.receipt_long_rounded, color: context.folioAccent),
              ),
              label: 'Loans',
            ),
            NavigationDestination(
              icon: const Icon(Icons.account_balance_outlined),
              selectedIcon: Icon(
                Icons.account_balance_rounded,
                color: context.folioAccent,
              ),
              label: 'Banks',
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: Icon(
                Icons.settings_rounded,
                color: context.folioAccent,
              ),
              label: 'Settings',
            ),
          ],
        ),
      ),
              ),
            ),
    );
  }
}
