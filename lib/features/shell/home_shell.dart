import 'package:folio/core/motion/folio_transitions.dart';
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
import '../insights/dashboard.dart';
import '../standard/planning.dart';
import '../insights/portfolio.dart';

import 'dart:async';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, this.demo = false, this.profile = 'Personal'});
  final bool demo;
  final String profile;
  @override
  ConsumerState<HomeShell> createState() => _HomeState();
}

class _HomeState extends ConsumerState<HomeShell> with WidgetsBindingObserver {
  Timer? rollover;
  DateTime? day;
  bool loans = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(refresh);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }

  void refresh() {
    if (!mounted) return;
    final now = DateTime.now(), today = DateUtils.dateOnly(DateTime.now());
    if (day != today) {
      if (day != null) {
        ref.invalidate(portfolioProvider);
        ref.invalidate(creditCardsProvider);
        ref.invalidate(loansProvider);
      }
      day = today;
      ref
          .read(folioRepositoryProvider)
          .refreshLoanMonth(
            today,
            remindersEnabled: ref.read(appSettingsProvider).remindersEnabled,
          );
    }
    rollover?.cancel();
    rollover = Timer(
      DateTime(now.year, now.month, now.day + 1).difference(now),
      refresh,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    rollover?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabIndex = ref.watch(selectedTabProvider);
    final overdue = ref.watch(
      portfolioProvider.select((state) {
        final p = state.value;
        return p == null
            ? 0
            : p.events
                  .where((e) => e.card != null && e.date.isBefore(p.today))
                  .length;
      }),
    );
    final cascadeProgress = ref.watch(walletCascadeProgressProvider);
    final dockOpacity = tabIndex == 1
        ? (1.0 - (cascadeProgress / 0.35)).clamp(0.0, 1.0)
        : 1.0;

    final viewPaddingBottom = MediaQuery.viewPaddingOf(context).bottom;
    final bottomChrome = dockOpacity > 0.1
        ? FolioFloatingDock.totalChromeHeight
        : 0.0;

    return FolioToastInsets(
      bottomChromeHeight: bottomChrome,
      child: Scaffold(
        extendBody: true,
        body: Stack(
          children: [
            Positioned.fill(
              bottom: bottomChrome > 0 ? bottomChrome + viewPaddingBottom : 0,
              child: switch (tabIndex) {
                1 => const CardsHomeScreen(),
                2 => SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: SegmentedButton<bool>(
                                showSelectedIcon: false,
                                segments: const [
                                  ButtonSegment(
                                    value: false,
                                    label: Text('Banks'),
                                  ),
                                  ButtonSegment(
                                    value: true,
                                    label: Text('Loans'),
                                  ),
                                ],
                                selected: {loans},
                                onSelectionChanged: (v) =>
                                    setState(() => loans = v.single),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Savings and goals',
                              icon: const Icon(LucideIcons.piggyBank),
                              onPressed: () => Navigator.push(
                                context,
                                FolioSmoothRoute<void>(
                                  builder: (_) => const Planning(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: loans
                            ? const LoansScreen()
                            : const BanksScreen(),
                      ),
                    ],
                  ),
                ),
                3 => Dashboard(
                  key: const ValueKey('insights'),
                  insights: true,
                  demo: widget.demo,
                  profile: widget.profile,
                ),
                _ => Dashboard(
                  key: const ValueKey('overview'),
                  demo: widget.demo,
                  profile: widget.profile,
                ),
              },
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
                        if (idx == 2) loans = false;
                        ref.read(selectedTabProvider.notifier).setTab(idx);
                      },
                      items: [
                        const FolioDockItem(
                          icon: LucideIcons.house,
                          activeIcon: LucideIcons500.house,
                          label: 'Overview',
                        ),
                        FolioDockItem(
                          icon: LucideIcons.creditCard,
                          activeIcon: LucideIcons500.creditCard,
                          label: 'Wallet',
                          badgeCount: overdue,
                        ),
                        const FolioDockItem(
                          icon: LucideIcons.landmark,
                          activeIcon: LucideIcons500.landmark,
                          label: 'Money',
                        ),
                        const FolioDockItem(
                          icon: LucideIcons.chartNoAxesCombined,
                          activeIcon: LucideIcons500.chartNoAxesCombined,
                          label: 'Insights',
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
