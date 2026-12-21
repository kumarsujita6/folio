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
import '../../statements/parser/statement_text_utils.dart';
import '../../statements/screens/statement_overview_screen.dart';
import '../../statements/statement_import_coordinator.dart';
import '../widgets/card_action_bar.dart';
import '../widgets/card_dock.dart';
import '../widgets/card_form_sheet.dart';
import '../widgets/cash_flow_pill.dart';
import '../widgets/odometer_amount.dart';
import '../widgets/stacked_card_deck.dart';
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
    with WidgetsBindingObserver {
  final ScrollController _scrollCtrl = ScrollController();
  double _headerCollapse = 0.0;

  // Advisory UPI return confirmation (never blindly auto-marking Paid)
  CreditCardEntry? _pendingUpiCard;
  double _pendingUpiAmount = 0.0;
  bool _awaitingUpiResume = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollCtrl.addListener(_onScroll);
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
    super.dispose();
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

    return Scaffold(
      body: SafeArea(
        child: cardsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Unable to unlock vault: $err'),
            ),
          ),
          data: (allCards) {
            final visibleCards = filter == CardsFilterMode.totalDue
                ? allCards.where((c) {
                    final rem = c.isPaidThisCycle
                        ? 0.0
                        : (c.totalDue - c.paidAmount)
                            .clamp(0.0, double.infinity);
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

            return Column(
              children: [
                Expanded(
                  child: ListView(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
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
                                  builder: (_) => const AiBrainstormScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.auto_awesome_outlined, size: 20),
                            tooltip: 'AI Insights',
                          ),
                          const SizedBox(width: 6),
                          IconButton.filledTonal(
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              StatementImportCoordinator.pickAndImport(
                                context,
                                ref,
                              );
                            },
                            icon: const Icon(Icons.picture_as_pdf_outlined, size: 20),
                            tooltip: 'Import Statement PDF',
                          ),
                          const SizedBox(width: 6),
                          IconButton.filledTonal(
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              CardFormSheet.show(context);
                            },
                            icon: const Icon(Icons.add_rounded, size: 22),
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

                      // Spring-sliding segmented pill switcher
                      _SlidingSegmentedSwitcher(
                        filter: filter,
                        unpaidCount: summary.unpaidCardCount,
                        onChanged: (next) {
                          HapticFeedback.selectionClick();
                          ref.read(cardsFilterProvider.notifier).setMode(next);
                        },
                      ),
                      const SizedBox(height: 18),

                      // Scroll-linked Hero Summary
                      Opacity(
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
                                ref.read(selectedTabProvider.notifier).setTab(2);
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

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
                          Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  FolioColors.emerald.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color:
                                    FolioColors.emerald.withValues(alpha: 0.3),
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
                        if (activeCard != null) ...[
                          FolioStaggerEntrance(
                            index: 1,
                            child: StackedCardDeck(
                              cards: effectiveCards,
                              activeCardId: activeCard.id,
                              onSelectCard: (id) {
                                ref
                                    .read(selectedCardIdProvider.notifier)
                                    .select(id);
                              },
                              onOpenDetail: (card) => _openDetail(context, card),
                            ),
                          ),
                          if (latestStatements[activeCard.id] != null) ...[
                            const SizedBox(height: 12),
                            _StatementReadyPill(
                              statement: latestStatements[activeCard.id]!,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                final stmt = latestStatements[activeCard.id]!;
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => StatementOverviewScreen(
                                      statementId: stmt.id,
                                      cardId: activeCard.id,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                          const SizedBox(height: 14),
                          FolioStaggerEntrance(
                            index: 2,
                            child: CardActionBar(
                              card: activeCard,
                              onPayTap: () => _openUpiPay(activeCard),
                              onTogglePaid: () {
                                ref.read(folioRepositoryProvider).toggleCardPaid(
                                      activeCard,
                                      markPaid: !activeCard.isPaidThisCycle,
                                      remindersEnabled: remindersEnabled,
                                    );
                              },
                              onOpenDetail: () =>
                                  _openDetail(context, activeCard),
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),

                if (allCards.isNotEmpty)
                  CardDock(
                    cards: allCards,
                    activeCardId: activeCard?.id,
                    onSelectCard: (id) {
                      ref.read(selectedCardIdProvider.notifier).select(id);
                    },
                    onAddCard: () => CardFormSheet.show(context),
                  ),
              ],
            );
          },
        ),
      ),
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
    required this.onChanged,
  });

  final CardsFilterMode filter;
  final int unpaidCount;
  final ValueChanged<CardsFilterMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDue = filter == CardsFilterMode.totalDue;
    final dur = FolioMotion.durationOf(context, FolioMotion.standard);
    final curve = FolioMotion.curveOf(context, Curves.easeOutBack);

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
          // Spring-sliding pill thumb
          AnimatedAlign(
            duration: dur,
            curve: curve,
            alignment: isDue ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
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
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(CardsFilterMode.totalDue),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'TOTAL DUE',
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                color: isDue
                                    ? context.folioTextPrimary
                                    : context.folioTextMuted,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.9,
                              ),
                            ),
                            if (unpaidCount > 0) ...[
                              const SizedBox(width: 6),
                              AnimatedScale(
                                duration: dur,
                                scale: isDue ? 1.05 : 0.95,
                                curve: curve,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: FolioColors.crimson,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '$unpaidCount',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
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
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(CardsFilterMode.allAccounts),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'ALL ACCOUNTS',
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            color: !isDue
                                ? context.folioTextPrimary
                                : context.folioTextMuted,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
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

class _StatementReadyPill extends StatelessWidget {
  const _StatementReadyPill({
    required this.statement,
    required this.onTap,
  });

  final StatementEntry statement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final month =
        StatementTextUtils.monthNameFromBillingMonth(statement.billingMonth);
    final hasFees = statement.totalFees > 0;
    final accent = hasFees ? FolioColors.amber : FolioColors.emerald;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: accent.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Icon(
                hasFees
                    ? Icons.warning_amber_rounded
                    : Icons.auto_awesome_rounded,
                size: 16,
                color: accent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  hasFees
                      ? '$month statement ready \u00B7 fees detected'
                      : '$month statement ready',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: accent,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 18, color: accent),
            ],
          ),
        ),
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
