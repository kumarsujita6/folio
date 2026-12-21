import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/cash_flow_utils.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/folio_providers.dart';
import '../../statements/parser/statement_text_utils.dart';
import '../../statements/screens/statement_overview_screen.dart';
import '../../statements/statement_import_coordinator.dart';
import '../widgets/card_action_bar.dart';
import '../widgets/card_dock.dart';
import '../widgets/card_form_sheet.dart';
import '../widgets/cash_flow_pill.dart';
import '../widgets/odometer_amount.dart';
import '../widgets/stacked_card_deck.dart';
import 'card_detail_screen.dart';

/// Month-End Command Center (Home / Cards tab).
class CardsHomeScreen extends ConsumerWidget {
  const CardsHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cardsAsync = ref.watch(creditCardsProvider);
    final filter = ref.watch(cardsFilterProvider);
    final selectedId = ref.watch(selectedCardIdProvider);
    final summary = ref.watch(cashFlowSummaryProvider);
    final remindersEnabled = ref.watch(appSettingsProvider).remindersEnabled;
    final latestStatements =
        ref.watch(latestStatementsByCardProvider).value ?? const {};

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

            return Column(
              children: [
                // Scrollable command center body
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      // Header + Add button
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
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: FolioColors.emerald.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.lock_rounded,
                                  size: 10,
                                  color: FolioColors.emerald,
                                ),
                                SizedBox(width: 3),
                                Text(
                                  'OFFLINE',
                                  style: TextStyle(
                                    color: FolioColors.emerald,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          IconButton.filledTonal(
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              StatementImportCoordinator.pickAndImport(
                                context,
                                ref,
                              );
                            },
                            icon: const Icon(Icons.picture_as_pdf_outlined),
                            tooltip: 'Import Statement PDF',
                          ),
                          const SizedBox(width: 8),
                          IconButton.filledTonal(
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              CardFormSheet.show(context);
                            },
                            icon: const Icon(Icons.add_rounded),
                            tooltip: 'Add Credit Card',
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Top segmented pill switcher: TOTAL DUE (badge) / ALL ACCOUNTS
                      _SegmentedPillSwitcher(
                        filter: filter,
                        unpaidCount: summary.unpaidCardCount,
                        onChanged: (next) {
                          HapticFeedback.lightImpact();
                          ref.read(cardsFilterProvider.notifier).setMode(next);
                        },
                      ),
                      const SizedBox(height: 20),

                      // Hero Summary: Odometer, Paid Progress Bar, Cash-Flow Check
                      _HeroSummaryCard(
                        summary: summary,
                        onTapCashFlow: () {
                          HapticFeedback.lightImpact();
                          ref.read(selectedTabProvider.notifier).setTab(2);
                        },
                      ),
                      const SizedBox(height: 22),

                      if (allCards.isEmpty)
                        _EmptyCardsState(
                          onAdd: () => CardFormSheet.show(context),
                          onLoadSample: () async {
                            HapticFeedback.mediumImpact();
                            await ref
                                .read(folioRepositoryProvider)
                                .loadSampleData(
                                  remindersEnabled: remindersEnabled,
                                );
                          },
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
                          StackedCardDeck(
                            cards: effectiveCards,
                            activeCardId: activeCard.id,
                            onSelectCard: (id) {
                              ref
                                  .read(selectedCardIdProvider.notifier)
                                  .select(id);
                            },
                            onOpenDetail: (card) => _openDetail(context, card),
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
                          CardActionBar(
                            card: activeCard,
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
                        ],
                      ],
                    ],
                  ),
                ),

                // Sticky bottom ALL (N) thumbnail dock + Add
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

class _SegmentedPillSwitcher extends StatelessWidget {
  const _SegmentedPillSwitcher({
    required this.filter,
    required this.unpaidCount,
    required this.onChanged,
  });

  final CardsFilterMode filter;
  final int unpaidCount;
  final ValueChanged<CardsFilterMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.folioSurface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: context.folioBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentButton(
              label: 'TOTAL DUE',
              badgeCount: unpaidCount,
              selected: filter == CardsFilterMode.totalDue,
              onTap: () => onChanged(CardsFilterMode.totalDue),
            ),
          ),
          Expanded(
            child: _SegmentButton(
              label: 'ALL ACCOUNTS',
              selected: filter == CardsFilterMode.allAccounts,
              onTap: () => onChanged(CardsFilterMode.allAccounts),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? context.folioElevated : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: selected ? Border.all(color: context.folioBorder) : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? context.folioTextPrimary
                    : context.folioTextMuted,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
              ),
            ),
            if (badgeCount > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                decoration: BoxDecoration(
                  color: FolioColors.crimson,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ],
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
              Text(
                'TOTAL REMAINING DUE',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      letterSpacing: 1.2,
                    ),
              ),
              const Spacer(),
              Text(
                'Cards + EMIs',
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

          // Paid vs Total Due sleek progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: summary.paidProgress,
              minHeight: 6,
              backgroundColor: context.folioElevated,
              valueColor: AlwaysStoppedAnimation<Color>(
                summary.totalRemainingDue <= 0
                    ? FolioColors.emerald
                    : context.folioAccent,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '${CurrencyFormatter.formatInr(summary.totalMonthlyPaid)} paid',
                style: TextStyle(
                  color: FolioColors.emerald,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const Spacer(),
              Text(
                'of ${CurrencyFormatter.formatInr(summary.totalMonthlyDue)}',
                style: TextStyle(
                  color: context.folioTextSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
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
            'Add unlimited cards using only their last 4 digits \u2014 stored 100% offline in an AES-256 encrypted vault.',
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
