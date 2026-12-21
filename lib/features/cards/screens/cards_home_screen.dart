import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/cash_flow_utils.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/folio_providers.dart';
import '../../ai/screens/ai_brainstorm_screen.dart';
import '../../sms/widgets/sms_review_sheet.dart';
import '../../statements/screens/statement_overview_screen.dart';
import '../../statements/statement_import_coordinator.dart';
import '../domain/billing_cycle_utils.dart';
import '../wallet_deck/folio_wallet_deck.dart';
import '../wallet_deck/wallet_cascade_overlay.dart';
import '../wallet_deck/wallet_deck_controller.dart';
import '../widgets/card_dock.dart';
import '../widgets/card_form_sheet.dart';
import '../widgets/cash_flow_pill.dart';
import '../widgets/log_spend_sheet.dart';
import '../widgets/odometer_amount.dart';
import '../widgets/upi_pay_sheet.dart';
import 'card_detail_screen.dart';

/// Month-End Command Center (Home / Cards tab) with 120Hz scroll-linked header
/// compression, sliding spring segmented control, NFC/UPI Quick-Pay, SMS review
/// banner, and AI Insights launcher.
class CardsHomeScreen extends ConsumerStatefulWidget {
  const CardsHomeScreen({super.key});

  @override
  ConsumerState<CardsHomeScreen> createState() => _CardsHomeScreenState();
}

class _CardsHomeScreenState extends ConsumerState<CardsHomeScreen>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  final ScrollController _scrollCtrl = ScrollController();
  late final WalletDeckController _deckCtrl;
  double _headerCollapse = 0.0;
  bool _lastOverlayVisible = false;
  bool _lastDragging = false;
  bool _syncScheduled = false;
  int _lastCardCount = -1;

  // Advisory UPI return confirmation (never blindly auto-marking Paid)
  CreditCardEntry? _pendingUpiCard;
  double _pendingUpiAmount = 0.0;
  bool _awaitingUpiResume = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollCtrl.addListener(_onScroll);
    _deckCtrl = WalletDeckController(vsync: this)..addListener(_onDeckChanged);
  }

  void _onDeckChanged() {
    if (!mounted) return;
    final overlayVis = _deckCtrl.isOverlayVisible;
    final dragging = _deckCtrl.isDragging;
    if (overlayVis != _lastOverlayVisible || dragging != _lastDragging) {
      _lastOverlayVisible = overlayVis;
      _lastDragging = dragging;
      setState(() {});
    }

    if (!_syncScheduled) {
      _syncScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _syncScheduled = false;
        if (!mounted) return;
        final p = (1.0 - _deckCtrl.chromeOpacity).clamp(0.0, 1.0);
        ref.read(walletCascadeProgressProvider.notifier).setProgress(p);
      });
    }
  }

  void _onScroll() {
    final next = (_scrollCtrl.offset / 160.0).clamp(0.0, 1.0);
    if ((next - _headerCollapse).abs() > 0.015) {
      setState(() => _headerCollapse = next);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollCtrl.dispose();
    _deckCtrl.removeListener(_onDeckChanged);
    _deckCtrl.dispose();
    super.dispose();
  }

  void _handleCascadeSelect(
    int tappedId, {
    required CardsFilterMode filter,
    required List<CreditCardEntry> effectiveCards,
  }) {
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    _deckCtrl.collapseWithSelection(
      selectedCardId: tappedId,
      disableAnimations: disableAnim,
      onPromote: () {
        final inDeckFilter = filter != CardsFilterMode.unbilledSpends &&
            effectiveCards.any((c) => c.id == tappedId);
        if (!inDeckFilter) {
          ref
              .read(cardsFilterProvider.notifier)
              .setMode(CardsFilterMode.allAccounts);
        }
        ref.read(selectedCardIdProvider.notifier).select(tappedId);
        if (_scrollCtrl.hasClients && _scrollCtrl.offset > 1) {
          _scrollCtrl.jumpTo(0);
        }
      },
    );
  }

  void _handleCascadeClose({int? activeCardId}) {
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    _deckCtrl.collapseWithSelection(
      selectedCardId: activeCardId,
      disableAnimations: disableAnim,
      onPromote: () {},
    );
  }

  void _maybeTriggerEntryReveal(List<CreditCardEntry> allCards) {
    if (_lastCardCount == allCards.length) return;
    final prev = _lastCardCount;
    _lastCardCount = allCards.length;
    final shouldReveal = (prev == -1 &&
            allCards.isNotEmpty &&
            !_deckCtrl.hasPlayedInitialEntry) ||
        (prev >= 0 && allCards.length > prev);
    if (shouldReveal) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _deckCtrl.isOverlayVisible) return;
        _deckCtrl.triggerEntryReveal(
          disableAnimations: MediaQuery.disableAnimationsOf(context),
        );
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _awaitingUpiResume &&
        _pendingUpiCard != null) {
      final card = _pendingUpiCard!;
      final amount = _pendingUpiAmount;
      _awaitingUpiResume = false;
      _pendingUpiCard = null;
      _pendingUpiAmount = 0.0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showUpiConfirmDialog(card, amount);
      });
    }
  }

  Future<void> _showUpiConfirmDialog(
    CreditCardEntry card,
    double amount,
  ) async {
    final formatted = CurrencyFormatter.formatInr(amount);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm UPI Payment'),
        content: Text(
          'Did your payment of $formatted for ${card.bankName} \u2022\u2022 ${card.last4} succeed?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Not Yet'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: FolioColors.emerald),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Mark as Paid'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      HapticFeedback.mediumImpact();
      final reminders = ref.read(appSettingsProvider).remindersEnabled;
      await ref.read(folioRepositoryProvider).toggleCardPaid(
            card,
            markPaid: true,
            remindersEnabled: reminders,
            note: 'Confirmed after UPI Quick-Pay',
          );
    }
  }

  Future<void> _openUpiPay(CreditCardEntry card) async {
    final remaining = card.isPaidThisCycle
        ? 0.0
        : (card.totalDue - card.paidAmount).clamp(0.0, double.infinity);
    if (remaining <= 0) return;
    _pendingUpiCard = card;
    _pendingUpiAmount = remaining;
    _awaitingUpiResume = false;

    final launched = await UpiPaySheet.show(
      context,
      card: card,
      remainingAmount: remaining,
    );
    if (launched) {
      _awaitingUpiResume = true;
    } else {
      _pendingUpiCard = null;
      _pendingUpiAmount = 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardsAsync = ref.watch(creditCardsProvider);
    final filter = ref.watch(cardsFilterProvider);
    final selectedId = ref.watch(selectedCardIdProvider);
    final summary = ref.watch(cashFlowSummaryProvider);
    final remindersEnabled = ref.watch(appSettingsProvider).remindersEnabled;
    final latestStatements =
        ref.watch(latestStatementsByCardProvider).value ?? const {};
    final pendingSms = ref.watch(pendingSmsUpdatesProvider);
    final unbilledTxs = ref.watch(unbilledTransactionsProvider).value ?? const [];

    final unbilledByCard = <int, double>{};
    double totalUnbilled = 0.0;
    for (final tx in unbilledTxs) {
      final delta = tx.isCredit ? -tx.amount : tx.amount;
      unbilledByCard[tx.cardId] = (unbilledByCard[tx.cardId] ?? 0.0) + delta;
      totalUnbilled += delta;
    }
    if (totalUnbilled < 0) totalUnbilled = 0.0;

    return cardsAsync.when(
      loading: () => const Scaffold(
        body: SafeArea(
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (err, _) => Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Unable to unlock vault: $err'),
            ),
          ),
        ),
      ),
      data: (allCards) {
        _maybeTriggerEntryReveal(allCards);

        final visibleCards = filter == CardsFilterMode.totalDue
            ? allCards.where((c) {
                final rem = c.isPaidThisCycle
                    ? 0.0
                    : (c.totalDue - c.paidAmount).clamp(0.0, double.infinity);
                return !c.isPaidThisCycle && rem > 0;
              }).toList()
            : allCards;

        final effectiveCards =
            visibleCards.isNotEmpty ? visibleCards : allCards;

        final activeCard = effectiveCards.isEmpty
            ? null
            : effectiveCards.firstWhere(
                (c) => c.id == selectedId,
                orElse: () => effectiveCards.first,
              );

        final heroScale = 1.0 - (_headerCollapse * 0.045);
        final heroOpacity = (1.0 - (_headerCollapse * 0.28)).clamp(0.72, 1.0);

        return PopScope(
          canPop: !_deckCtrl.isOverlayVisible,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && _deckCtrl.isOverlayVisible) {
              _handleCascadeClose(activeCardId: activeCard?.id);
            }
          },
          child: Scaffold(
            body: Stack(
              children: [
                SafeArea(
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView(
                          controller: _scrollCtrl,
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                          physics: _deckCtrl.isDragging
                              ? const NeverScrollableScrollPhysics()
                              : const BouncingScrollPhysics(
                                  parent: AlwaysScrollableScrollPhysics(),
                                ),
                          children: [
                            _CascadeChromeFade(
                              controller: _deckCtrl,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Header + AI Insights + PDF Import + Add
                                  Row(
                                    children: [
                                      Text(
                                        'Folio',
                                        style: TextStyle(
                                          color: context.folioTextPrimary,
                                          fontSize: 26,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.8,
                                        ),
                                      ),
                                      const Spacer(),
                                      IconButton.filledTonal(
                                        onPressed: () {
                                          HapticFeedback.lightImpact();
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) =>
                                                  const AiBrainstormScreen(),
                                            ),
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.auto_awesome_outlined,
                                          size: 20,
                                        ),
                                        tooltip: 'AI Insights',
                                      ),
                                      const SizedBox(width: 6),
                                      IconButton.filledTonal(
                                        onPressed: () {
                                          HapticFeedback.lightImpact();
                                          StatementImportCoordinator
                                              .pickAndImport(
                                            context,
                                            ref,
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.picture_as_pdf_outlined,
                                          size: 20,
                                        ),
                                        tooltip: 'Import Statement PDF',
                                      ),
                                      const SizedBox(width: 6),
                                      IconButton.filledTonal(
                                        onPressed: () {
                                          HapticFeedback.lightImpact();
                                          CardFormSheet.show(context);
                                        },
                                        icon: const Icon(
                                          Icons.add_rounded,
                                          size: 22,
                                        ),
                                        tooltip: 'Add Credit Card',
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),

                                  // Optional SMS Review Banner Pill
                                  if (pendingSms.updates.isNotEmpty) ...[
                                    _SmsUpdatesBanner(
                                      count: pendingSms.updates.length,
                                      onTap: () {
                                        HapticFeedback.lightImpact();
                                        SmsReviewSheet.show(
                                          context,
                                          updates: pendingSms.updates,
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                  ],

                                  // Spring-sliding 3-mode segmented pill switcher
                                  _SlidingSegmentedSwitcher(
                                    filter: filter,
                                    unpaidCount: summary.unpaidCardCount,
                                    unbilledCount: unbilledTxs.length,
                                    onChanged: (next) {
                                      HapticFeedback.selectionClick();
                                      ref
                                          .read(cardsFilterProvider.notifier)
                                          .setMode(next);
                                    },
                                  ),
                                  const SizedBox(height: 18),
                                ],
                              ),
                            ),

                            if (filter == CardsFilterMode.unbilledSpends) ...[
                              _UnbilledCycleSection(
                                cards: allCards,
                                unbilledTxs: unbilledTxs,
                                unbilledByCard: unbilledByCard,
                                totalUnbilled: totalUnbilled,
                                onLogSpend: (card) {
                                  HapticFeedback.lightImpact();
                                  LogSpendSheet.show(context, card: card);
                                },
                                onDeleteTx: (id) async {
                                  HapticFeedback.lightImpact();
                                  await ref
                                      .read(folioRepositoryProvider)
                                      .deleteCardTransaction(id);
                                },
                                onOpenCard: (card) =>
                                    _openDetail(context, card),
                              ),
                            ] else ...[
                              // Scroll-linked Hero Summary
                              _CascadeChromeFade(
                                controller: _deckCtrl,
                                child: Opacity(
                                  opacity: heroOpacity,
                                  child: Transform.scale(
                                    scale: heroScale,
                                    alignment: Alignment.topCenter,
                                    child: FolioStaggerEntrance(
                                      index: 0,
                                      child: _HeroSummaryCard(
                                        summary: summary,
                                        onTapCashFlow: () {
                                          HapticFeedback.lightImpact();
                                          ref
                                              .read(selectedTabProvider
                                                  .notifier)
                                              .setTab(2);
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),

                              if (allCards.isEmpty)
                                FolioStaggerEntrance(
                                  index: 1,
                                  child: _EmptyCardsState(
                                    onAdd: () => CardFormSheet.show(context),
                                    onLoadSample: () async {
                                      HapticFeedback.mediumImpact();
                                      await ref
                                          .read(folioRepositoryProvider)
                                          .loadSampleData(
                                            remindersEnabled: remindersEnabled,
                                          );
                                    },
                                  ),
                                )
                              else ...[
                                if (filter == CardsFilterMode.totalDue &&
                                    visibleCards.isEmpty)
                                  _CascadeChromeFade(
                                    controller: _deckCtrl,
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 14),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: FolioColors.emerald
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: FolioColors.emerald
                                              .withValues(alpha: 0.3),
                                        ),
                                      ),
                                      child: const Row(
                                        children: [
                                          Icon(
                                            Icons.celebration_rounded,
                                            size: 18,
                                            color: FolioColors.emerald,
                                          ),
                                          SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              'All credit card bills are paid this cycle! Showing all cards below.',
                                              style: TextStyle(
                                                color: FolioColors.emerald,
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                if (activeCard != null)
                                  FolioWalletDeck(
                                    controller: _deckCtrl,
                                    allCards: allCards,
                                    cycleCards: effectiveCards,
                                    activeCard: activeCard,
                                    latestStatement:
                                        latestStatements[activeCard.id],
                                    unbilledTotal:
                                        (unbilledByCard[activeCard.id] ?? 0.0)
                                            .clamp(0.0, double.infinity),
                                    scrollController: _scrollCtrl,
                                    onOpenCascade: () {
                                      _deckCtrl.openExpandedStack(
                                        disableAnimations:
                                            MediaQuery.disableAnimationsOf(
                                          context,
                                        ),
                                      );
                                    },
                                    onSelectCard: (id) {
                                      ref
                                          .read(selectedCardIdProvider.notifier)
                                          .select(id);
                                    },
                                    onOpenDetail: (card) =>
                                        _openDetail(context, card),
                                    onPayTap: () => _openUpiPay(activeCard),
                                    onTogglePaid: () {
                                      ref
                                          .read(folioRepositoryProvider)
                                          .toggleCardPaid(
                                            activeCard,
                                            markPaid:
                                                !activeCard.isPaidThisCycle,
                                            remindersEnabled: remindersEnabled,
                                          );
                                    },
                                    onLogSpend: () {
                                      LogSpendSheet.show(
                                        context,
                                        card: activeCard,
                                      );
                                    },
                                    onOpenUnbilled: () {
                                      HapticFeedback.selectionClick();
                                      ref
                                          .read(cardsFilterProvider.notifier)
                                          .setMode(
                                            CardsFilterMode.unbilledSpends,
                                          );
                                    },
                                    onOpenStatement:
                                        latestStatements[activeCard.id] == null
                                            ? null
                                            : () {
                                                HapticFeedback.selectionClick();
                                                final stmt = latestStatements[
                                                    activeCard.id]!;
                                                Navigator.of(context).push(
                                                  MaterialPageRoute<void>(
                                                    builder: (_) =>
                                                        StatementOverviewScreen(
                                                      statementId: stmt.id,
                                                      cardId: activeCard.id,
                                                    ),
                                                  ),
                                                );
                                              },
                                  ),
                              ],
                            ],
                          ],
                        ),
                      ),

                      if (allCards.isNotEmpty)
                        _CascadeChromeFade(
                          controller: _deckCtrl,
                          child: CardDock(
                            cards: allCards,
                            activeCardId:
                                filter == CardsFilterMode.unbilledSpends
                                    ? null
                                    : activeCard?.id,
                            filteredCardIds: switch (filter) {
                              CardsFilterMode.totalDue => {
                                  for (final c in effectiveCards) c.id,
                                },
                              CardsFilterMode.unbilledSpends => {
                                  for (final c in allCards)
                                    if ((unbilledByCard[c.id] ?? 0.0) > 0) c.id,
                                },
                              CardsFilterMode.allAccounts => {
                                  for (final c in allCards) c.id,
                                },
                            },
                            onSelectCard: (tappedId) {
                              final inDeckFilter = filter !=
                                      CardsFilterMode.unbilledSpends &&
                                  effectiveCards.any((c) => c.id == tappedId);
                              final isAlreadyActiveHero = filter !=
                                      CardsFilterMode.unbilledSpends &&
                                  activeCard?.id == tappedId;

                              if (isAlreadyActiveHero) {
                                _openDetail(context, activeCard!);
                                return;
                              }

                              if (!inDeckFilter) {
                                ref
                                    .read(cardsFilterProvider.notifier)
                                    .setMode(CardsFilterMode.allAccounts);
                              }
                              ref
                                  .read(selectedCardIdProvider.notifier)
                                  .select(tappedId);

                              if (_scrollCtrl.hasClients &&
                                  _scrollCtrl.offset > 100) {
                                _scrollCtrl.animateTo(
                                  0,
                                  duration: FolioMotion.durationOf(
                                    context,
                                    FolioMotion.standard,
                                  ),
                                  curve: FolioMotion.curveOf(
                                    context,
                                    Curves.easeOutCubic,
                                  ),
                                );
                              }
                            },
                            onAddCard: () => CardFormSheet.show(context),
                          ),
                        ),
                    ],
                  ),
                ),

                if (allCards.isNotEmpty && activeCard != null)
                  WalletCascadeOverlay(
                    controller: _deckCtrl,
                    cards: allCards,
                    activeCardId: activeCard.id,
                    onSelectAndCollapse: (tappedId) => _handleCascadeSelect(
                      tappedId,
                      filter: filter,
                      effectiveCards: effectiveCards,
                    ),
                    onClose: () =>
                        _handleCascadeClose(activeCardId: activeCard.id),
                    onManageAddCard: () {
                      _deckCtrl.collapseWithSelection(
                        selectedCardId: activeCard.id,
                        disableAnimations: true,
                        onPromote: () {},
                      );
                      CardFormSheet.show(context);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openDetail(BuildContext context, CreditCardEntry card) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CardDetailScreen(cardId: card.id),
      ),
    );
  }
}

class _SlidingSegmentedSwitcher extends StatelessWidget {
  const _SlidingSegmentedSwitcher({
    required this.filter,
    required this.unpaidCount,
    required this.unbilledCount,
    required this.onChanged,
  });

  final CardsFilterMode filter;
  final int unpaidCount;
  final int unbilledCount;
  final ValueChanged<CardsFilterMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final dur = FolioMotion.durationOf(context, FolioMotion.standard);
    final curve = FolioMotion.curveOf(context, Curves.easeOutBack);
    final alignment = switch (filter) {
      CardsFilterMode.totalDue => Alignment.centerLeft,
      CardsFilterMode.unbilledSpends => Alignment.center,
      CardsFilterMode.allAccounts => Alignment.centerRight,
    };

    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.folioSurface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: context.folioBorder),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: dur,
            curve: curve,
            alignment: alignment,
            child: FractionallySizedBox(
              widthFactor: 1 / 3,
              heightFactor: 1.0,
              child: Container(
                decoration: BoxDecoration(
                  color: context.folioElevated,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: context.folioBorder),
                ),
              ),
            ),
          ),
          Row(
            children: [
              _SegmentTabButton(
                label: 'TOTAL DUE',
                selected: filter == CardsFilterMode.totalDue,
                badgeCount: unpaidCount,
                badgeColor: FolioColors.crimson,
                onTap: () => onChanged(CardsFilterMode.totalDue),
              ),
              _SegmentTabButton(
                label: 'UNBILLED',
                selected: filter == CardsFilterMode.unbilledSpends,
                badgeCount: unbilledCount,
                badgeColor: context.folioAccent,
                onTap: () => onChanged(CardsFilterMode.unbilledSpends),
              ),
              _SegmentTabButton(
                label: 'ALL',
                selected: filter == CardsFilterMode.allAccounts,
                badgeCount: 0,
                badgeColor: context.folioAccent,
                onTap: () => onChanged(CardsFilterMode.allAccounts),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SegmentTabButton extends StatelessWidget {
  const _SegmentTabButton({
    required this.label,
    required this.selected,
    required this.badgeCount,
    required this.badgeColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final int badgeCount;
  final Color badgeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dur = FolioMotion.durationOf(context, FolioMotion.standard);
    final curve = FolioMotion.curveOf(context, Curves.easeOutBack);
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      color: selected
                          ? context.folioTextPrimary
                          : context.folioTextMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                    ),
                  ),
                  if (badgeCount > 0) ...[
                    const SizedBox(width: 5),
                    AnimatedScale(
                      duration: dur,
                      scale: selected ? 1.05 : 0.92,
                      curve: curve,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5.5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$badgeCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CascadeChromeFade extends StatelessWidget {
  const _CascadeChromeFade({
    required this.controller,
    required this.child,
  });

  final WalletDeckController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final alpha = controller.chromeOpacity;
        return IgnorePointer(
          ignoring: controller.isOverlayVisible || alpha < 0.08,
          child: Opacity(opacity: alpha, child: child),
        );
      },
      child: child,
    );
  }
}

class _UnbilledCycleSection extends StatelessWidget {
  const _UnbilledCycleSection({
    required this.cards,
    required this.unbilledTxs,
    required this.unbilledByCard,
    required this.totalUnbilled,
    required this.onLogSpend,
    required this.onDeleteTx,
    required this.onOpenCard,
  });

  final List<CreditCardEntry> cards;
  final List<CardTransactionEntry> unbilledTxs;
  final Map<int, double> unbilledByCard;
  final double totalUnbilled;
  final ValueChanged<CreditCardEntry> onLogSpend;
  final ValueChanged<int> onDeleteTx;
  final ValueChanged<CreditCardEntry> onOpenCard;

  @override
  Widget build(BuildContext context) {
    final cardMap = {for (final c in cards) c.id: c};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: context.folioSurface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: context.folioBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'UNBILLED SPENDS',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            letterSpacing: 1.2,
                          ),
                    ),
                  ),
                  Text(
                    '${unbilledTxs.length} item${unbilledTxs.length == 1 ? '' : 's'}',
                    style: TextStyle(
                      color: context.folioTextMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              OdometerAmount(
                amount: totalUnbilled,
                style: Theme.of(context).textTheme.displaySmall ??
                    const TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Spends after each card\u2019s last statement date \u00B7 auto-reconciles on PDF import.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (cards.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.folioSurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: context.folioBorder),
            ),
            child: const Text('Add a credit card to track live unbilled usage.'),
          )
        else
          for (final card in cards) ...[
            _UnbilledCardTile(
              card: card,
              unbilled: (unbilledByCard[card.id] ?? 0.0).clamp(0.0, double.infinity),
              onLogSpend: () => onLogSpend(card),
              onTap: () => onOpenCard(card),
            ),
            const SizedBox(height: 10),
          ],
        if (unbilledTxs.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'RECENT UNBILLED LEDGER',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  letterSpacing: 1.2,
                ),
          ),
          const SizedBox(height: 8),
          for (final tx in unbilledTxs.take(15))
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: context.folioSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: context.folioBorder),
              ),
              child: ListTile(
                dense: true,
                title: Text(
                  tx.merchant,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${cardMap[tx.cardId]?.bankName ?? 'Card'} \u2022\u2022 ${cardMap[tx.cardId]?.last4 ?? '----'} \u00B7 ${tx.category} \u00B7 ${tx.source.toUpperCase()}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${tx.isCredit ? '+' : ''}${CurrencyFormatter.formatInr(tx.amount)}',
                      style: TextStyle(
                        color: tx.isCredit
                            ? FolioColors.emerald
                            : context.folioTextPrimary,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Delete entry',
                      icon: const Icon(Icons.close_rounded, size: 16),
                      onPressed: () => onDeleteTx(tx.id),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _UnbilledCardTile extends StatelessWidget {
  const _UnbilledCardTile({
    required this.card,
    required this.unbilled,
    required this.onLogSpend,
    required this.onTap,
  });

  final CreditCardEntry card;
  final double unbilled;
  final VoidCallback onLogSpend;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cycle = BillingCycleUtils.compute(
      statementDay: card.statementDay,
      dueDay: card.dueDay,
    );
    final billedRemaining = card.isPaidThisCycle
        ? 0.0
        : (card.totalDue - card.paidAmount).clamp(0.0, double.infinity);
    final hasLiveLimit = card.availableLimit != null && card.creditLimit > 0;
    final blocked = hasLiveLimit
        ? (card.creditLimit - card.availableLimit!).clamp(0.0, card.creditLimit)
        : (billedRemaining + unbilled);
    final util = card.creditLimit > 0
        ? (blocked / card.creditLimit).clamp(0.0, 1.0)
        : 0.0;
    final utilColor = util > 0.7
        ? FolioColors.crimson
        : (util >= 0.3 ? FolioColors.amber : FolioColors.emerald);

    return Material(
      color: context.folioSurface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: context.folioBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${card.bankName} ${card.cardName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '\u2022\u2022 ${card.last4} \u00B7 Next bill in ${cycle.daysUntilNextStatement}d',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonalIcon(
                    onPressed: onLogSpend,
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('Log Spend'),
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _TinyMetricCol(
                      label: 'BILLED DUE',
                      value: CurrencyFormatter.formatCompact(billedRemaining),
                    ),
                  ),
                  Expanded(
                    child: _TinyMetricCol(
                      label: 'UNBILLED',
                      value: CurrencyFormatter.formatCompact(unbilled),
                    ),
                  ),
                  Expanded(
                    child: _TinyMetricCol(
                      label: 'BLOCKED',
                      value: CurrencyFormatter.formatCompact(blocked),
                      color: utilColor,
                    ),
                  ),
                ],
              ),
              if (card.creditLimit > 0) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: util,
                    minHeight: 6,
                    backgroundColor: context.folioElevated,
                    valueColor: AlwaysStoppedAnimation<Color>(utilColor),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hasLiveLimit
                      ? 'Available ${CurrencyFormatter.formatInr(card.availableLimit!)} of ${CurrencyFormatter.formatCompact(card.creditLimit)} (${(util * 100).round()}%)'
                      : '${(util * 100).round()}% of ${CurrencyFormatter.formatCompact(card.creditLimit)} limit',
                  style: TextStyle(
                    color: context.folioTextMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TinyMetricCol extends StatelessWidget {
  const _TinyMetricCol({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: context.folioTextMuted,
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color ?? context.folioTextPrimary,
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _SmsUpdatesBanner extends StatelessWidget {
  const _SmsUpdatesBanner({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: context.folioAccent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: context.folioAccent.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.sms_outlined,
                size: 17,
                color: context.folioAccent,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  '$count New SMS Update${count == 1 ? '' : 's'} Found \u2014 Tap to review',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.folioAccent,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: context.folioAccent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroSummaryCard extends StatelessWidget {
  const _HeroSummaryCard({
    required this.summary,
    required this.onTapCashFlow,
  });

  final CashFlowSummary summary;
  final VoidCallback onTapCashFlow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.folioSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.folioBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'TOTAL REMAINING DUE',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        letterSpacing: 1.2,
                      ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Cards + EMIs',
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  color: context.folioTextMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          OdometerAmount(
            amount: summary.totalRemainingDue,
            style: Theme.of(context).textTheme.displaySmall ??
                const TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),

          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: summary.paidProgress),
            duration: FolioMotion.durationOf(context, FolioMotion.weighted),
            curve: FolioMotion.curveOf(context, FolioMotion.easeOut),
            builder: (context, value, _) => ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 6,
                backgroundColor: context.folioElevated,
                valueColor: AlwaysStoppedAnimation<Color>(
                  summary.totalRemainingDue <= 0
                      ? FolioColors.emerald
                      : context.folioAccent,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  '${CurrencyFormatter.formatInr(summary.totalMonthlyPaid)} paid',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: FolioColors.emerald,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'of ${CurrencyFormatter.formatInr(summary.totalMonthlyDue)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: context.folioTextSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          CashFlowPill(summary: summary, onTap: onTapCashFlow),
        ],
      ),
    );
  }
}



class _EmptyCardsState extends StatelessWidget {
  const _EmptyCardsState({
    required this.onAdd,
    required this.onLoadSample,
  });

  final VoidCallback onAdd;
  final VoidCallback onLoadSample;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: context.folioSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.folioBorder),
      ),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: context.folioElevated,
              shape: BoxShape.circle,
              border: Border.all(color: context.folioBorder),
            ),
            child: Icon(
              Icons.credit_card_rounded,
              size: 28,
              color: context.folioAccent,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Your private wallet is empty',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Add unlimited cards using only their last 4 digits \u2014 stored offline in an AES-256 encrypted vault.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add First Card'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onLoadSample,
              icon: const Icon(Icons.auto_awesome_rounded, size: 18),
              label: const Text('Load Sample Data'),
            ),
          ),
        ],
      ),
    );
  }
}
