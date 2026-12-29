import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/ui/folio_toast.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/folio_providers.dart';
import '../../../data/repositories/folio_repository.dart';
import '../parser/statement_models.dart';
import '../../../core/utils/money.dart';
import '../parser/statement_text_utils.dart';

enum _LedgerFilter { all, alerts, credits }

/// Smart Statement Overview screen displaying Hero Metrics, Fee & Alert card,
/// interactive Category Breakdown bars, and searchable/filterable ledger with
/// tap-to-override manual category assignment.
class StatementOverviewScreen extends ConsumerStatefulWidget {
  const StatementOverviewScreen({
    super.key,
    required this.statementId,
    required this.cardId,
  });

  final int statementId;
  final int cardId;

  @override
  ConsumerState<StatementOverviewScreen> createState() =>
      _StatementOverviewScreenState();
}

class _StatementOverviewScreenState
    extends ConsumerState<StatementOverviewScreen> {
  final _searchCtrl = TextEditingController();
  _LedgerFilter _filter = _LedgerFilter.all;
  String? _selectedCategory;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cards = ref.watch(creditCardsProvider).value ?? const [];
    final card = cards.cast<CreditCardEntry?>().firstWhere(
      (c) => c?.id == widget.cardId,
      orElse: () => null,
    );
    final statements =
        ref.watch(cardStatementsProvider(widget.cardId)).value ?? const [];
    final statement = statements.cast<StatementEntry?>().firstWhere(
      (s) => s?.id == widget.statementId,
      orElse: () => null,
    );
    final txsAsync = ref.watch(
      statementTransactionsProvider(widget.statementId),
    );

    if (statement == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Statement')),
        body: const Center(child: Text('Statement not found')),
      );
    }

    final monthLabel = StatementTextUtils.monthNameFromBillingMonth(
      statement.billingMonth,
    );
    final shortMonth = StatementTextUtils.shortMonthNameFromBillingMonth(
      statement.billingMonth,
    );
    final yearLabel = statement.billingMonth.split('-').first;
    final headerTitle = card != null
        ? '$shortMonth $yearLabel \u00B7 ${card.bankName} \u2022\u2022 ${card.last4}'
        : '$shortMonth $yearLabel Statement';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          headerTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ).tabular,
        ),
        actions: [
          IconButton(
            tooltip: 'Delete Statement',
            icon: const Icon(LucideIcons.trash2, size: 19),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete Statement?'),
                  content: Text(
                    'Remove the $monthLabel $yearLabel statement and its parsed transactions from your vault?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: FolioColors.roseLight,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (ok == true && context.mounted) {
                final reminders = ref
                    .read(appSettingsProvider)
                    .remindersEnabled;
                final result = await ref
                    .read(folioRepositoryProvider)
                    .deleteStatement(statement.id, remindersEnabled: reminders);
                if (context.mounted) {
                  switch (result.outcome) {
                    case DeleteStatementOutcome.activeResetToSchedule:
                      FolioToast.info(
                        context,
                        'Statement deleted \u2014 update current due if needed',
                      );
                    case DeleteStatementOutcome.activeRestoredFromPrevious:
                      final prevMonth = result.restoredBillingMonth != null
                          ? StatementTextUtils.shortMonthNameFromBillingMonth(
                              result.restoredBillingMonth!,
                            )
                          : 'previous statement';
                      FolioToast.info(
                        context,
                        'Statement deleted \u2014 restored due from $prevMonth',
                      );
                    case DeleteStatementOutcome.archivedDeleted:
                      FolioToast.info(context, 'Statement deleted.');
                  }
                  Navigator.pop(context);
                }
              }
            },
          ),
        ],
      ),
      body: txsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (allTxs) {
          var spend = 0, emi = 0, fees = 0, credits = 0;
          for (final t in allTxs) {
            final n = Money.paise(t.amount);
            if (t.isCredit) {
              credits += n;
            } else if (StatementTextUtils.matchFeeReason(t.merchant) != null) {
              fees += n;
            } else if (StatementTextUtils.isEmiInstallmentMerchant(
              t.merchant,
            )) {
              emi += n;
            } else {
              spend += n;
            }
          }
          final opening = Money.paise(statement.previousDues ?? 0);
          final net = Money.paise(statement.totalDue);
          final gap = net - opening - spend - emi - fees + credits;
          final flaggedTxs = allTxs.where((t) => t.isFlaggedFee).toList();
          final categoryTotals = _computeCategoryTotals(allTxs);
          final totalDebit = categoryTotals.values.fold<double>(
            0,
            (sum, v) => sum + v,
          );

          final query = _searchCtrl.text.trim().toLowerCase();
          final visibleTxs = allTxs.where((tx) {
            if (_selectedCategory != null && tx.category != _selectedCategory) {
              return false;
            }
            if (_filter == _LedgerFilter.alerts && !tx.isFlaggedFee) {
              return false;
            }
            if (_filter == _LedgerFilter.credits && !tx.isCredit) {
              return false;
            }
            if (query.isNotEmpty &&
                !tx.merchant.toLowerCase().contains(query) &&
                !tx.category.toLowerCase().contains(query) &&
                !tx.flagReason.toLowerCase().contains(query)) {
              return false;
            }
            return true;
          }).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
            physics: const BouncingScrollPhysics(),
            children: [
              // Hero metrics card
              Container(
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
                          '${monthLabel.toUpperCase()} ${statement.billingMonth.split('-').first}',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(letterSpacing: 1.2),
                        ),
                        const Spacer(),
                        Text(
                          'Due ${DueDateUtils.formatShort(statement.dueDate)}',
                          style: TextStyle(
                            color: context.folioTextSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      CurrencyFormatter.formatInr(statement.totalDue),
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Net payable \u00B7 Min due ${CurrencyFormatter.formatInr(statement.minDue)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _HeroStatBox(
                            label: 'TOTAL SPEND',
                            value: CurrencyFormatter.formatInr(
                              statement.totalSpend,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _HeroStatBox(
                            label: 'CREDITS',
                            value: CurrencyFormatter.formatInr(
                              statement.totalCredits,
                            ),
                            valueColor: FolioColors.emerald,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'How this bill adds up',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final row in {
                if (statement.previousDues != null) 'Opening balance': opening,
                'New spends': spend,
                'EMIs': emi,
                'Fees & GST': fees,
                'Credits': -credits,
                if (gap != 0) 'Unexplained balance': gap,
                'Net payable': net,
              }.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(child: Text(row.key)),
                      Text(
                        '\u20B9${Money.edit(row.value / 100)}',
                        style: Theme.of(context).textTheme.bodyMedium!.tabular,
                      ),
                    ],
                  ),
                ),
              if (gap != 0)
                const Text(
                  'Check the statement for carry-forward balances or rows the parser missed.',
                ),
              // Extended summary fields (schema v4)
              if (statement.previousDues != null ||
                  statement.paymentsCredits != null ||
                  statement.purchasesDebit != null ||
                  statement.availableCreditLimit != null ||
                  statement.rewardPoints != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.folioSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: context.folioBorder),
                  ),
                  child: Wrap(
                    spacing: 18,
                    runSpacing: 10,
                    children: [
                      if (statement.billingPeriodStart != null &&
                          statement.billingPeriodEnd != null)
                        _ExtendedStatItem(
                          label: 'BILLING PERIOD',
                          value:
                              '${DueDateUtils.formatShort(statement.billingPeriodStart!)} \u2013 ${DueDateUtils.formatShort(statement.billingPeriodEnd!)}',
                        ),
                      if (statement.previousDues != null)
                        _ExtendedStatItem(
                          label: 'PREVIOUS DUES',
                          value: CurrencyFormatter.formatInr(
                            statement.previousDues!,
                          ),
                        ),
                      if (statement.paymentsCredits != null)
                        _ExtendedStatItem(
                          label: 'PAYMENTS / CREDITS',
                          value: CurrencyFormatter.formatInr(
                            statement.paymentsCredits!,
                          ),
                        ),
                      if (statement.purchasesDebit != null)
                        _ExtendedStatItem(
                          label: 'PURCHASES / DEBIT',
                          value: CurrencyFormatter.formatInr(
                            statement.purchasesDebit!,
                          ),
                        ),
                      if (statement.financeCharges != null)
                        _ExtendedStatItem(
                          label: 'FINANCE CHARGES',
                          value: CurrencyFormatter.formatInr(
                            statement.financeCharges!,
                          ),
                        ),
                      if (statement.availableCreditLimit != null)
                        _ExtendedStatItem(
                          label: 'AVL CREDIT LIMIT',
                          value: CurrencyFormatter.formatInr(
                            statement.availableCreditLimit!,
                          ),
                        ),
                      if (statement.availableCashLimit != null)
                        _ExtendedStatItem(
                          label: 'AVL CASH LIMIT',
                          value: CurrencyFormatter.formatInr(
                            statement.availableCashLimit!,
                          ),
                        ),
                      if (statement.rewardPoints != null)
                        _ExtendedStatItem(
                          label: 'REWARD POINTS',
                          value: '${statement.rewardPoints}',
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),

              // Prominent amber/red Fee & Alert Card
              if (flaggedTxs.isNotEmpty) ...[
                _FeeAlertBanner(
                  flaggedTxs: flaggedTxs,
                  totalFees: statement.totalFees,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _selectedCategory = null;
                      _filter = _filter == _LedgerFilter.alerts
                          ? _LedgerFilter.all
                          : _LedgerFilter.alerts;
                    });
                  },
                ),
                const SizedBox(height: 18),
              ],

              // Category breakdown
              if (categoryTotals.isNotEmpty) ...[
                Row(
                  children: [
                    Text(
                      'SPEND BY CATEGORY',
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(letterSpacing: 1.2),
                    ),
                    const Spacer(),
                    if (_selectedCategory != null)
                      TextButton(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedCategory = null);
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Clear filter'),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.folioSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: context.folioBorder),
                  ),
                  child: Column(
                    children: [
                      for (final entry in categoryTotals.entries)
                        _CategoryBarRow(
                          category: entry.key,
                          amount: entry.value,
                          fraction: totalDebit > 0
                              ? entry.value / totalDebit
                              : 0.0,
                          selected: _selectedCategory == entry.key,
                          color: _categoryColor(entry.key),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _filter = _LedgerFilter.all;
                              _selectedCategory = _selectedCategory == entry.key
                                  ? null
                                  : entry.key;
                            });
                          },
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Ledger Header + Search + Filters
              Text(
                'TRANSACTIONS (${visibleTxs.length})',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(letterSpacing: 1.2),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search merchant, category, or alert\u2026',
                  prefixIcon: const Icon(LucideIcons.search, size: 18),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(LucideIcons.x, size: 17),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() {});
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChipPill(
                      label: 'All',
                      selected:
                          _filter == _LedgerFilter.all &&
                          _selectedCategory == null,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _filter = _LedgerFilter.all;
                          _selectedCategory = null;
                        });
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChipPill(
                      label: 'Fees & Alerts (${flaggedTxs.length})',
                      selected: _filter == _LedgerFilter.alerts,
                      accentColor: FolioColors.amber,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _selectedCategory = null;
                          _filter = _LedgerFilter.alerts;
                        });
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChipPill(
                      label: 'Credits',
                      selected: _filter == _LedgerFilter.credits,
                      accentColor: FolioColors.emerald,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _selectedCategory = null;
                          _filter = _LedgerFilter.credits;
                        });
                      },
                    ),
                    if (_selectedCategory != null) ...[
                      const SizedBox(width: 8),
                      _FilterChipPill(
                        label: _selectedCategory!,
                        selected: true,
                        accentColor: _categoryColor(_selectedCategory!),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedCategory = null);
                        },
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),

              if (visibleTxs.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: context.folioSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: context.folioBorder),
                  ),
                  child: Text(
                    'No matching transactions.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              else
                for (final tx in visibleTxs)
                  _TransactionRow(
                    tx: tx,
                    categoryColor: _categoryColor(tx.category),
                    categoryIcon: _categoryIcon(tx.category),
                    onTap: () => _pickCategory(context, tx),
                  ),
            ],
          );
        },
      ),
    );
  }

  Map<String, double> _computeCategoryTotals(
    List<StatementTransactionEntry> txs,
  ) {
    final map = <String, double>{};
    for (final tx in txs) {
      if (tx.isCredit) continue;
      map[tx.category] = (map[tx.category] ?? 0) + tx.amount;
    }
    final sorted = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return {for (final e in sorted) e.key: e.value};
  }

  Future<void> _pickCategory(
    BuildContext context,
    StatementTransactionEntry tx,
  ) async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recategorize Transaction',
                      style: Theme.of(ctx).textTheme.titleMedium,
                    ),
                    Text(
                      tx.merchant,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final cat in StatementCategories.all)
                    ActionChip(
                      avatar: Icon(
                        _categoryIcon(cat),
                        size: 16,
                        color: _categoryColor(cat),
                      ),
                      label: Text(cat),
                      backgroundColor: cat == tx.category
                          ? _categoryColor(cat).withValues(alpha: 0.2)
                          : null,
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        Navigator.pop(ctx, cat);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (chosen != null && chosen != tx.category) {
      await ref
          .read(folioRepositoryProvider)
          .updateTransactionCategory(tx.id, chosen);
    }
  }

  Color _categoryColor(String category) {
    return switch (category) {
      StatementCategories.foodDining => const Color(0xFFFF8A5B),
      StatementCategories.shopping => const Color(0xFF38BDF8),
      StatementCategories.travelFuel => const Color(0xFF60A5FA),
      StatementCategories.billsUtilities => const Color(0xFF2DD4BF),
      StatementCategories.insurance => const Color(0xFF94A3B8),
      StatementCategories.subscriptions => const Color(0xFFFB7185),
      StatementCategories.health => const Color(0xFF4ADE80),
      StatementCategories.paymentsCredits => FolioColors.emerald,
      StatementCategories.transfers => const Color(0xFF94A3B8),
      StatementCategories.feesInterest => FolioColors.crimson,
      _ => FolioColors.champagneGold,
    };
  }

  IconData _categoryIcon(String category) {
    return switch (category) {
      StatementCategories.foodDining => LucideIcons.utensilsCrossed,
      StatementCategories.shopping => LucideIcons.shoppingBag,
      StatementCategories.travelFuel => LucideIcons.planeTakeoff,
      StatementCategories.billsUtilities => LucideIcons.zap,
      StatementCategories.insurance => LucideIcons.shield,
      StatementCategories.subscriptions => LucideIcons.refreshCw,
      StatementCategories.health => LucideIcons.heartPulse,
      StatementCategories.paymentsCredits => LucideIcons.circleCheck,
      StatementCategories.transfers => LucideIcons.arrowLeftRight,
      StatementCategories.feesInterest => LucideIcons.triangleAlert,
      _ => LucideIcons.receipt,
    };
  }
}

class _ExtendedStatItem extends StatelessWidget {
  const _ExtendedStatItem({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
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
          style: TextStyle(
            color: context.folioTextPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ).tabular,
        ),
      ],
    );
  }
}

class _HeroStatBox extends StatelessWidget {
  const _HeroStatBox({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(FolioSpacing.sm),
      decoration: BoxDecoration(
        color: context.folioSurface2,
        borderRadius: BorderRadius.circular(FolioRadius.sm),
        border: Border.all(
          color: context.folioBorder,
          width: FolioBorders.hairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: context.folioTextMuted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: FolioTypography.trackingPx(
                10,
                FolioTypography.microLabelTrackingEm,
              ),
            ),
          ),
          const SizedBox(height: FolioSpacing.xxs),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? context.folioTextPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ).tabular,
          ),
        ],
      ),
    );
  }
}

class _FeeAlertBanner extends StatelessWidget {
  const _FeeAlertBanner({
    required this.flaggedTxs,
    required this.totalFees,
    required this.onTap,
  });

  final List<StatementTransactionEntry> flaggedTxs;
  final double totalFees;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isSevere = totalFees > 0;
    final color = isSevere ? context.folioError : context.folioWarning;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(FolioRadius.lg),
        child: Container(
          padding: const EdgeInsets.all(FolioSpacing.md),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.11),
            borderRadius: BorderRadius.circular(FolioRadius.lg),
            border: Border.all(
              color: color.withValues(alpha: 0.35),
              width: FolioBorders.hairline,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(FolioRadius.sm),
                ),
                child: Icon(
                  isSevere
                      ? LucideIcons.circleAlert
                      : LucideIcons.triangleAlert,
                  color: color,
                  size: 19,
                ),
              ),
              const SizedBox(width: FolioSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isSevere
                          ? '${CurrencyFormatter.formatInr(totalFees)} in fees & charges'
                          : '${flaggedTxs.length} spending alert${flaggedTxs.length == 1 ? '' : 's'} flagged',
                      style: TextStyle(
                        color: color,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ).tabular,
                    ),
                    Text(
                      'Tap to filter ${flaggedTxs.length} flagged item${flaggedTxs.length == 1 ? '' : 's'} below',
                      style: Theme.of(context).textTheme.bodySmall?.tabular,
                    ),
                  ],
                ),
              ),
              Icon(LucideIcons.chevronRight, size: 18, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryBarRow extends StatelessWidget {
  const _CategoryBarRow({
    required this.category,
    required this.amount,
    required this.fraction,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String category;
  final double amount;
  final double fraction;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(FolioRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: FolioSpacing.xs,
          horizontal: FolioSpacing.xxs,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: FolioSpacing.xs),
                Expanded(
                  child: Text(
                    category,
                    style: TextStyle(
                      color: context.folioTextPrimary,
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${CurrencyFormatter.formatInr(amount)} \u00B7 ${(fraction * 100).round()}%',
                  style: TextStyle(
                    color: context.folioTextSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ).tabular,
                ),
              ],
            ),
            const SizedBox(height: FolioSpacing.xs),
            ClipRRect(
              borderRadius: BorderRadius.circular(FolioRadius.pill),
              child: LinearProgressIndicator(
                value: fraction.clamp(0.02, 1.0),
                minHeight: selected ? 6 : 4,
                backgroundColor: context.folioSurface2,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.accentColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final activeColor = accentColor ?? context.folioAccent;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: FolioSpacing.sm,
          vertical: FolioSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withValues(alpha: 0.16)
              : context.folioSurface1,
          borderRadius: BorderRadius.circular(FolioRadius.pill),
          border: Border.all(
            color: selected ? activeColor : context.folioBorder,
            width: FolioBorders.hairline,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? activeColor : context.folioTextSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ).tabular,
        ),
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({
    required this.tx,
    required this.categoryColor,
    required this.categoryIcon,
    required this.onTap,
  });

  final StatementTransactionEntry tx;
  final Color categoryColor;
  final IconData categoryIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: FolioSpacing.xs),
      decoration: BoxDecoration(
        color: context.folioSurface1,
        borderRadius: BorderRadius.circular(FolioRadius.md),
        border: Border.all(
          color: tx.isFlaggedFee
              ? context.folioWarning.withValues(alpha: 0.45)
              : context.folioBorder,
          width: FolioBorders.hairline,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(FolioRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(FolioSpacing.sm),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: categoryColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(FolioRadius.sm),
                ),
                child: Icon(categoryIcon, size: 18, color: categoryColor),
              ),
              const SizedBox(width: FolioSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tx.merchant,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.folioTextPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${DueDateUtils.formatShort(tx.txDate)} \u00B7 ${tx.category}',
                      style: Theme.of(context).textTheme.bodySmall?.tabular,
                    ),
                    if (StatementTextUtils.isEmiInstallmentMerchant(
                      tx.merchant,
                    )) ...[
                      const SizedBox(height: FolioSpacing.xxs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: FolioSpacing.xs,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: context.folioSurface2,
                          borderRadius: BorderRadius.circular(FolioRadius.xs),
                          border: Border.all(
                            color: context.folioBorder,
                            width: FolioBorders.hairline,
                          ),
                        ),
                        child: Text(
                          'EMI Installment',
                          style: TextStyle(
                            color: context.folioTextSecondary,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    if (tx.isFlaggedFee && tx.flagReason.isNotEmpty) ...[
                      const SizedBox(height: FolioSpacing.xxs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: FolioSpacing.xs,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: context.folioWarning.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(FolioRadius.xs),
                        ),
                        child: Text(
                          tx.flagReason,
                          style: TextStyle(
                            color: context.folioWarning,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: FolioSpacing.sm),
              Text(
                '${tx.isCredit ? '+' : ''}${CurrencyFormatter.formatInr(tx.amount)}',
                style: TextStyle(
                  color: tx.isCredit
                      ? context.folioSuccess
                      : (tx.isFlaggedFee
                            ? context.folioWarning
                            : context.folioTextPrimary),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ).tabular,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
