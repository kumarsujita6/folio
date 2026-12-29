import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/ui/folio_ambient_backdrop.dart';
import '../../../core/ui/folio_floating_dock.dart';
import '../../../core/ui/folio_glass.dart';
import '../../../core/utils/cash_flow_utils.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/folio_providers.dart';
import '../../sms/parser/sms_models.dart';
import '../../sms/widgets/sms_review_sheet.dart';
import '../../statements/screens/statement_overview_screen.dart';
import '../../statements/statement_import_coordinator.dart';
import '../domain/billing_cycle_utils.dart';
import '../skins/card_skin.dart';
import '../wallet_deck/folio_wallet_deck.dart';
import '../wallet_deck/wallet_cascade_overlay.dart';
import '../wallet_deck/wallet_deck_controller.dart';
import '../widgets/card_form_sheet.dart';
import '../widgets/cash_flow_pill.dart';
import '../widgets/log_spend_sheet.dart';
import '../widgets/odometer_amount.dart';
import '../widgets/upi_pay_sheet.dart';
import 'card_detail_screen.dart';

/// Flagship Home / Cards command center featuring an ambient card-synced glow,
/// frameless editorial balance header, bubbly spring segmented pill, hero
/// wallet deck with swipe + pull-down cascade, and unified action module —
/// fitting effortlessly above the fold without a bulky footer thumbnail dock.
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
            style: FilledButton.styleFrom(
              backgroundColor: FolioColors.emeraldLight,
              foregroundColor: Colors.white,
            ),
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
    final byId = {for(final c in ref.watch(creditCardsProvider).value ?? <CreditCardEntry>[]) c.id:c};
    final unbilledTxs = (ref.watch(unbilledTransactionsProvider).value ?? const [])
        .where((t) => byId.containsKey(t.cardId) && BillingCycleUtils.isUnbilledSpendDate(byId[t.cardId]!,t.txDate)).toList();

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

        final ambientAccent = activeCard != null
            ? CardSkins.byId(activeCard.skinId).accentColor
            : (context.isDark
                ? FolioColors.champagneGold
                : const Color(0xFF64748B));

        final heroScale = 1.0 - (_headerCollapse * 0.035);
        final heroOpacity = (1.0 - (_headerCollapse * 0.25)).clamp(0.75, 1.0);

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
                // Subtle card-synced atmospheric radial glow behind header & hero
                Positioned.fill(
                  child: FolioAmbientBackdrop(
                    accentColor: ambientAccent,
                    height: 460,
                  ),
                ),

                SafeArea(
                  bottom: false,
                  child: ListView(
                    controller: _scrollCtrl,
                    padding: EdgeInsets.fromLTRB(
                      FolioSpacing.lg,
                      FolioSpacing.xs + 2,
                      FolioSpacing.lg,
                      FolioFloatingDock.scrollBottomPadding(context),
                    ),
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
                            // Minimal Top Bar with frosted circular glass icons
                            Row(
                              children: [
                                Text(
                                  'Folio',
                                  style: TextStyle(
                                    color: context.folioTextPrimary,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.7,
                                  ),
                                ),
                                const Spacer(),
                                FolioGlassIconButton(
                                  icon: LucideIcons.fileUp,
                                  tooltip: 'Import Statement PDF',
                                  onPressed: () {
                                    StatementImportCoordinator.pickAndImport(
                                      context,
                                      ref,
                                    );
                                  },
                                ),
                                const SizedBox(width: FolioSpacing.xs),
                                FolioGlassIconButton(
                                  icon: LucideIcons.plus,
                                  iconSize: 19,
                                  tooltip: 'Add Credit Card',
                                  onPressed: () {
                                    CardFormSheet.show(context);
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: FolioSpacing.sm),

                            // Compact inline SMS alert pill (only when updates exist)
                            if (pendingSms.updates.isNotEmpty) ...[
                              _SmsUpdatesPill(
                                updates: pendingSms.updates,
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  SmsReviewSheet.show(
                                    context,
                                    updates: pendingSms.updates,
                                  );
                                },
                              ),
                              const SizedBox(height: FolioSpacing.sm),
                            ],
                          ],
                        ),
                      ),

                      if (filter == CardsFilterMode.unbilledSpends) ...[
                        _CascadeChromeFade(
                          controller: _deckCtrl,
                          child: _EditorialUnbilledHeader(
                            totalUnbilled: totalUnbilled,
                            itemCount: unbilledTxs.length,
                          ),
                        ),
                        const SizedBox(height: FolioSpacing.sm + 2),
                        _CascadeChromeFade(
                          controller: _deckCtrl,
                          child: _LiquidSegmentedSwitcher(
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
                        ),
                        const SizedBox(height: FolioSpacing.md),
                        _UnbilledCycleSection(
                          cards: allCards,
                          unbilledTxs: unbilledTxs,
                          unbilledByCard: unbilledByCard,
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
                          onOpenCard: (card) => _openDetail(context, card),
                        ),
                      ] else ...[
                        // Frameless editorial balance header directly on canvas
                        _CascadeChromeFade(
                          controller: _deckCtrl,
                          child: Opacity(
                            opacity: heroOpacity,
                            child: Transform.scale(
                              scale: heroScale,
                              alignment: Alignment.topCenter,
                              child: FolioStaggerEntrance(
                                index: 0,
                                child: _EditorialBalanceHeader(
                                  summary: summary,
                                  accentColor: summary.totalRemainingDue <= 0
                                      ? context.folioSuccess
                                      : context.folioChampagne,
                                  onTapCashFlow: () {
                                    HapticFeedback.lightImpact();
                                    ref
                                        .read(selectedTabProvider.notifier)
                                        .setTab(2);
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: FolioSpacing.sm + 2),

                        // Compact 38dp liquid sliding segmented pill
                        _CascadeChromeFade(
                          controller: _deckCtrl,
                          child: _LiquidSegmentedSwitcher(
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
                        ),
                        const SizedBox(height: FolioSpacing.sm + 2),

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
                                margin: const EdgeInsets.only(
                                  bottom: FolioSpacing.sm,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: FolioSpacing.md,
                                  vertical: FolioSpacing.xs + 2,
                                ),
                                decoration: BoxDecoration(
                                  color: context.folioSuccess
                                      .withValues(alpha: 0.12),
                                  borderRadius:
                                      BorderRadius.circular(FolioRadius.pill),
                                  border: Border.all(
                                    color: context.folioSuccess
                                        .withValues(alpha: 0.28),
                                    width: FolioBorders.hairline,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      LucideIcons.badgeCheck,
                                      size: 16,
                                      color: context.folioSuccess,
                                    ),
                                    const SizedBox(width: FolioSpacing.xs),
                                    Expanded(
                                      child: Text(
                                        'All card bills paid this cycle \u2014 showing all cards.',
                                        style: TextStyle(
                                          color: context.folioSuccess,
                                          fontSize: 12,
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
                              latestStatement: latestStatements[activeCard.id],
                              unbilledTotal:
                                  (unbilledByCard[activeCard.id] ?? 0.0)
                                      .clamp(0.0, double.infinity),
                              scrollController: _scrollCtrl,
                              onOpenCascade: () {
                                _deckCtrl.openExpandedStack(
                                  disableAnimations:
                                      MediaQuery.disableAnimationsOf(context),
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
                                      markPaid: !activeCard.isPaidThisCycle,
                                      remindersEnabled: remindersEnabled,
                                    );
                              },
                              onLogSpend: () {
                                LogSpendSheet.show(context, card: activeCard);
                              },
                              onOpenUnbilled: () {
                                HapticFeedback.selectionClick();
                                ref
                                    .read(cardsFilterProvider.notifier)
                                    .setMode(CardsFilterMode.unbilledSpends);
                              },
                              onOpenStatement:
                                  latestStatements[activeCard.id] == null
                                      ? null
                                      : () {
                                          HapticFeedback.selectionClick();
                                          final stmt =
                                              latestStatements[activeCard.id]!;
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

class _EditorialBalanceHeader extends StatelessWidget {
  const _EditorialBalanceHeader({
    required this.summary,
    required this.accentColor,
    required this.onTapCashFlow,
  });

  final CashFlowSummary summary;
  final Color accentColor;
  final VoidCallback onTapCashFlow;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final trackColor = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.black.withValues(alpha: 0.08);

    return Column(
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
                      fontSize: 10.5,
                      color: context.folioTextMuted,
                    ),
              ),
            ),
            const SizedBox(width: FolioSpacing.xs),
            CashFlowPill(
              summary: summary,
              compact: true,
              onTap: onTapCashFlow,
            ),
          ],
        ),
        const SizedBox(height: 4),
        OdometerAmount(
          amount: summary.totalRemainingDue,
          style: TextStyle(
            fontFamily: FolioTypography.fontFamily,
            color: context.folioTextPrimary,
            fontSize: 38,
            fontWeight: FontWeight.w700,
            letterSpacing: -1.4,
            height: 1.06,
          ),
        ),
        const SizedBox(height: 8),
        // Ultra-thin 4dp glowing progress hairline
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: summary.paidProgress.clamp(0.0, 1.0)),
          duration: FolioMotion.durationOf(context, FolioMotion.weighted),
          curve: FolioMotion.curveOf(context, FolioMotion.easeOut),
          builder: (context, value, _) {
            return SizedBox(
              height: 4,
              width: double.infinity,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: trackColor,
                        borderRadius: BorderRadius.circular(FolioRadius.pill),
                      ),
                    ),
                  ),
                  if (value > 0)
                    FractionallySizedBox(
                      widthFactor: value,
                      heightFactor: 1.0,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: accentColor,
                          borderRadius:
                              BorderRadius.circular(FolioRadius.pill),
                          boxShadow: isDark
                              ? [
                                  BoxShadow(
                                    color: accentColor.withValues(alpha: 0.45),
                                    blurRadius: 8,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 6),
        Text(
          '${CurrencyFormatter.formatInr(summary.totalMonthlyPaid)} paid of ${CurrencyFormatter.formatInr(summary.totalMonthlyDue)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: context.folioTextSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ).tabular,
        ),
      ],
    );
  }
}

class _EditorialUnbilledHeader extends StatelessWidget {
  const _EditorialUnbilledHeader({
    required this.totalUnbilled,
    required this.itemCount,
  });

  final double totalUnbilled;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Column(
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
                      fontSize: 10.5,
                      color: context.folioTextMuted,
                    ),
              ),
            ),
            Text(
              '$itemCount item${itemCount == 1 ? '' : 's'}',
              style: TextStyle(
                color: context.folioTextSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ).tabular,
            ),
          ],
        ),
        const SizedBox(height: 4),
        OdometerAmount(
          amount: totalUnbilled,
          style: TextStyle(
            fontFamily: FolioTypography.fontFamily,
            color: context.folioTextPrimary,
            fontSize: 38,
            fontWeight: FontWeight.w700,
            letterSpacing: -1.4,
            height: 1.06,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Since each card\u2019s last statement \u00B7 auto-merges on PDF import',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: context.folioTextSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _LiquidSegmentedSwitcher extends StatefulWidget {
  const _LiquidSegmentedSwitcher({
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
  State<_LiquidSegmentedSwitcher> createState() =>
      _LiquidSegmentedSwitcherState();
}

class _LiquidSegmentedSwitcherState extends State<_LiquidSegmentedSwitcher>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slideCtrl;

  static int _indexOf(CardsFilterMode m) => switch (m) {
        CardsFilterMode.totalDue => 0,
        CardsFilterMode.unbilledSpends => 1,
        CardsFilterMode.allAccounts => 2,
      };

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController.unbounded(
      vsync: this,
      value: _indexOf(widget.filter).toDouble(),
    );
  }

  @override
  void didUpdateWidget(covariant _LiquidSegmentedSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filter != widget.filter) {
      final target = _indexOf(widget.filter).toDouble();
      if (MediaQuery.disableAnimationsOf(context)) {
        _slideCtrl.value = target;
      } else {
        _slideCtrl.animateWith(
          SpringSimulation(
            FolioMotion.bubbleSpring,
            _slideCtrl.value,
            target,
            0.0,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final trackFill = isDark
        ? FolioSurfaces.darkSurface1
        : FolioSurfaces.lightSurface2;
    final thumbFill = isDark
        ? FolioSurfaces.darkSurface3
        : FolioSurfaces.lightSurface1;

    return Container(
      height: 38,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: trackFill,
        borderRadius: BorderRadius.circular(FolioRadius.pill),
        border: Border.all(
          color: context.folioBorder,
          width: FolioBorders.hairline,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segW = constraints.maxWidth / 3;
          return Stack(
            children: [
              AnimatedBuilder(
                animation: _slideCtrl,
                builder: (context, _) {
                  final pos = _slideCtrl.value.clamp(-0.08, 2.08);
                  return Positioned(
                    left: pos * segW,
                    top: 0,
                    width: segW,
                    height: constraints.maxHeight,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: thumbFill,
                        borderRadius: BorderRadius.circular(FolioRadius.pill),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : Colors.black.withValues(alpha: 0.05),
                          width: 0.75,
                        ),
                        boxShadow: isDark
                            ? null
                            : const [
                                BoxShadow(
                                  color: Color(0x0D000000),
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                      ),
                    ),
                  );
                },
              ),
              Row(
                children: [
                  _SegmentTabButton(
                    label: widget.unpaidCount > 0
                        ? 'Due (${widget.unpaidCount})'
                        : 'Due',
                    selected: widget.filter == CardsFilterMode.totalDue,
                    onTap: () => widget.onChanged(CardsFilterMode.totalDue),
                  ),
                  _SegmentTabButton(
                    label: widget.unbilledCount > 0
                        ? 'Unbilled (${widget.unbilledCount})'
                        : 'Unbilled',
                    selected: widget.filter == CardsFilterMode.unbilledSpends,
                    onTap: () =>
                        widget.onChanged(CardsFilterMode.unbilledSpends),
                  ),
                  _SegmentTabButton(
                    label: 'All',
                    selected: widget.filter == CardsFilterMode.allAccounts,
                    onTap: () => widget.onChanged(CardsFilterMode.allAccounts),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SegmentTabButton extends StatelessWidget {
  const _SegmentTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  color: selected
                      ? context.folioTextPrimary
                      : context.folioTextMuted,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ).tabular,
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

class _SmsUpdatesPill extends StatelessWidget {
  const _SmsUpdatesPill({required this.updates, required this.onTap});

  final List<SmsParsedUpdate> updates;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final amber = context.folioWarning;
    final count = updates.length;
    final paymentCount = updates
        .where((u) => u.type == SmsUpdateType.paymentConfirmation)
        .length;
    final onlyPayments = paymentCount > 0 && paymentCount == count;
    final message = onlyPayments
        ? '$count card payment${count == 1 ? '' : 's'} detected \u00B7 Review'
        : (paymentCount > 0
            ? '$count update${count == 1 ? '' : 's'} ($paymentCount payment) \u00B7 Review'
            : '$count new bank update${count == 1 ? '' : 's'} \u00B7 Review');
    return FolioGlassPill(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: FolioSpacing.md),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: amber,
              boxShadow: [
                BoxShadow(
                  color: amber.withValues(alpha: 0.65),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: context.folioTextPrimary,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ).tabular,
            ),
          ),
          const SizedBox(width: 2),
          Icon(
            LucideIcons.chevronRight,
            size: 14,
            color: context.folioTextSecondary,
          ),
        ],
      ),
    );
  }
}

class _UnbilledCycleSection extends StatelessWidget {
  const _UnbilledCycleSection({
    required this.cards,
    required this.unbilledTxs,
    required this.unbilledByCard,
    required this.onLogSpend,
    required this.onDeleteTx,
    required this.onOpenCard,
  });

  final List<CreditCardEntry> cards;
  final List<CardTransactionEntry> unbilledTxs;
  final Map<int, double> unbilledByCard;
  final ValueChanged<CreditCardEntry> onLogSpend;
  final ValueChanged<int> onDeleteTx;
  final ValueChanged<CreditCardEntry> onOpenCard;

  @override
  Widget build(BuildContext context) {
    final cardMap = {for (final c in cards) c.id: c};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (cards.isEmpty)
          Container(
            padding: const EdgeInsets.all(FolioSpacing.lg),
            decoration: BoxDecoration(
              color: context.folioSurface1,
              borderRadius: BorderRadius.circular(FolioRadius.card),
              border: Border.all(
                color: context.folioBorder,
                width: FolioBorders.hairline,
              ),
              boxShadow: context.folioCardShadow,
            ),
            child: const Text('Add a credit card to track live unbilled usage.'),
          )
        else
          for (final card in cards) ...[
            _UnbilledCardTile(
              card: card,
              unbilled:
                  (unbilledByCard[card.id] ?? 0.0).clamp(0.0, double.infinity),
              onLogSpend: () => onLogSpend(card),
              onTap: () => onOpenCard(card),
            ),
            const SizedBox(height: FolioSpacing.sm),
          ],
        if (unbilledTxs.isNotEmpty) ...[
          const SizedBox(height: FolioSpacing.xs),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: FolioSpacing.xs),
            child: Text(
              'RECENT UNBILLED LEDGER',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: context.folioTextMuted,
                  ),
            ),
          ),
          for (final tx in unbilledTxs.take(15))
            Container(
              margin: const EdgeInsets.only(bottom: FolioSpacing.xs),
              decoration: BoxDecoration(
                color: context.folioSurface1,
                borderRadius: BorderRadius.circular(FolioRadius.tile),
                border: Border.all(
                  color: context.folioBorder,
                  width: FolioBorders.hairline,
                ),
                boxShadow: context.folioCardShadow,
              ),
              child: ListTile(
                dense: true,
                title: Text(
                  tx.merchant,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.folioTextPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  '${cardMap[tx.cardId]?.bankName ?? 'Card'} \u2022\u2022 ${cardMap[tx.cardId]?.last4 ?? '----'} \u00B7 ${tx.category} \u00B7 ${tx.source.toUpperCase()}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.tabular,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${tx.isCredit ? '+' : ''}${CurrencyFormatter.formatInr(tx.amount)}',
                      style: TextStyle(
                        color: tx.isCredit
                            ? context.folioSuccess
                            : context.folioTextPrimary,
                        fontWeight: FontWeight.w700,
                      ).tabular,
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Delete entry',
                      icon: const Icon(LucideIcons.x, size: 15),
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
    final isDark = context.isDark;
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
        ? context.folioError
        : (util >= 0.3 ? context.folioWarning : context.folioSuccess);

    return FolioBubbleTap(
      child: Material(
        color: context.folioSurface1,
        borderRadius: BorderRadius.circular(FolioRadius.card),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(FolioRadius.card),
          child: Container(
            padding: const EdgeInsets.all(FolioSpacing.md),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(FolioRadius.card),
              border: Border.all(
                color: context.folioBorder,
                width: FolioBorders.hairline,
              ),
              boxShadow: context.folioCardShadow,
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
                            style: TextStyle(
                              color: context.folioTextPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            '\u2022\u2022 ${card.last4} \u00B7 Next bill in ${cycle.daysUntilNextStatement}d',
                            style:
                                Theme.of(context).textTheme.bodySmall?.tabular,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: FolioSpacing.xs),
                    FolioGlassPill(
                      blur: false,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      onTap: onLogSpend,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.plus,
                            size: 13,
                            color: context.folioTextPrimary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Log',
                            style: TextStyle(
                              color: context.folioTextPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: FolioSpacing.sm + 2),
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
                  const SizedBox(height: FolioSpacing.sm),
                  SizedBox(
                    height: 4,
                    width: double.infinity,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : Colors.black.withValues(alpha: 0.07),
                              borderRadius:
                                  BorderRadius.circular(FolioRadius.pill),
                            ),
                          ),
                        ),
                        if (util > 0)
                          FractionallySizedBox(
                            widthFactor: util,
                            heightFactor: 1.0,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: utilColor,
                                borderRadius:
                                    BorderRadius.circular(FolioRadius.pill),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    hasLiveLimit
                        ? 'Available ${CurrencyFormatter.formatInr(card.availableLimit!)} of ${CurrencyFormatter.formatCompact(card.creditLimit)} (${(util * 100).round()}%)'
                        : '${(util * 100).round()}% of ${CurrencyFormatter.formatCompact(card.creditLimit)} limit',
                    style: TextStyle(
                      color: context.folioTextMuted,
                      fontSize: 11,
                    ).tabular,
                  ),
                ],
              ],
            ),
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
            fontWeight: FontWeight.w600,
            letterSpacing: FolioTypography.trackingPx(
              9.5,
              FolioTypography.microLabelTrackingEm,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color ?? context.folioTextPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ).tabular,
        ),
      ],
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
      padding: const EdgeInsets.all(FolioSpacing.xl),
      decoration: BoxDecoration(
        color: context.folioSurface1,
        borderRadius: BorderRadius.circular(FolioRadius.card),
        border: Border.all(
          color: context.folioBorder,
          width: FolioBorders.hairline,
        ),
        boxShadow: context.folioCardShadow,
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: context.folioSurface2,
              shape: BoxShape.circle,
              border: Border.all(
                color: context.folioBorder,
                width: FolioBorders.hairline,
              ),
            ),
            child: Icon(
              LucideIcons.creditCard,
              size: 24,
              color: context.folioChampagne,
            ),
          ),
          const SizedBox(height: FolioSpacing.md),
          Text(
            'Your wallet is empty',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: FolioSpacing.xs),
          Text(
            'Add cards using only their last 4 digits \u2014 stored offline on this device.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: FolioSpacing.lg),
          FolioBubbleTap(
            child: SizedBox(
              width: double.infinity,
              height: 46,
              child: FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(LucideIcons.plus, size: 17),
                label: const Text('Add First Card'),
              ),
            ),
          ),
          const SizedBox(height: FolioSpacing.xs),
          FolioBubbleTap(
            child: SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton.icon(
                onPressed: onLoadSample,
                icon: const Icon(LucideIcons.sparkles, size: 16),
                label: const Text('Load Demo Data'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
