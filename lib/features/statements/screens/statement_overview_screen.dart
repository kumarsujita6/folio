import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/due_date_utils.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers/folio_providers.dart';
import '../parser/statement_models.dart';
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
    final txsAsync = ref.watch(statementTransactionsProvider(widget.statementId));

    if (statement == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Statement')),
        body: const Center(child: Text('Statement not found')),
      );
    }

    final monthLabel =
        StatementTextUtils.monthNameFromBillingMonth(statement.billingMonth);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          card != null
              ? '$monthLabel \u00B7 ${card.bankName}'
              : '$monthLabel Statement',
        ),
        actions: [
          IconButton(
            tooltip: 'Delete Statement',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete Statement?'),
                  content: Text(
                    'Remove the $monthLabel statement and its parsed transactions from your vault?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: FolioColors.crimson,
                      ),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (ok == true && context.mounted) {
                await ref
                    .read(folioRepositoryProvider)
                    .deleteStatement(statement.id);
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: txsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (allTxs) {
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
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                letterSpacing: 1.2,
                              ),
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
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            letterSpacing: 1.2,
                          ),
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
                          fraction:
                              totalDebit > 0 ? entry.value / totalDebit : 0.0,
                          selected: _selectedCategory == entry.key,
                          color: _categoryColor(entry.key),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _filter = _LedgerFilter.all;
                              _selectedCategory =
                                  _selectedCategory == entry.key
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
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      letterSpacing: 1.2,
                    ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search merchant, category, or alert\u2026',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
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
                      selected: _filter == _LedgerFilter.all &&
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
      StatementCategories.shopping => const Color(0xFF7C8CF8),
      StatementCategories.travelFuel => const Color(0xFF38BDF8),
      StatementCategories.billsUtilities => const Color(0xFF2DD4BF),
      StatementCategories.insurance => const Color(0xFF60A5FA),
      StatementCategories.subscriptions => const Color(0xFFC084FC),
      StatementCategories.health => const Color(0xFF4ADE80),
      StatementCategories.paymentsCredits => FolioColors.emerald,
      StatementCategories.transfers => const Color(0xFF94A3B8),
      StatementCategories.feesInterest => FolioColors.crimson,
      _ => FolioColors.champagneGold,
    };
  }

  IconData _categoryIcon(String category) {
    return switch (category) {
      StatementCategories.foodDining => Icons.restaurant_rounded,
      StatementCategories.shopping => Icons.shopping_bag_outlined,
      StatementCategories.travelFuel => Icons.flight_takeoff_rounded,
      StatementCategories.billsUtilities => Icons.bolt_rounded,
      StatementCategories.insurance => Icons.shield_outlined,
      StatementCategories.subscriptions => Icons.autorenew_rounded,
      StatementCategories.health => Icons.favorite_border_rounded,
      StatementCategories.paymentsCredits => Icons.check_circle_outline_rounded,
      StatementCategories.transfers => Icons.swap_horiz_rounded,
      StatementCategories.feesInterest => Icons.warning_amber_rounded,
      _ => Icons.receipt_outlined,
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
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: context.folioTextPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.folioElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.folioBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: context.folioTextMuted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? context.folioTextPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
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
    final color = isSevere ? FolioColors.crimson : FolioColors.amber;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.11),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isSevere
                      ? Icons.report_problem_rounded
                      : Icons.warning_amber_rounded,
                  color: color,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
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
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Tap to filter ${flaggedTxs.length} flagged item${flaggedTxs.length == 1 ? '' : 's'} below',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: color),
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
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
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
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    category,
                    style: TextStyle(
                      color: context.folioTextPrimary,
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${CurrencyFormatter.formatInr(amount)} \u00B7 ${(fraction * 100).round()}%',
                  style: TextStyle(
                    color: context.folioTextSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: fraction.clamp(0.02, 1.0),
                minHeight: selected ? 7 : 5,
                backgroundColor: context.folioElevated,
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withValues(alpha: 0.16)
              : context.folioSurface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? activeColor : context.folioBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? activeColor : context.folioTextSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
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
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: context.folioSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: tx.isFlaggedFee
              ? FolioColors.amber.withValues(alpha: 0.45)
              : context.folioBorder,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: categoryColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(categoryIcon, size: 18, color: categoryColor),
              ),
              const SizedBox(width: 12),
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
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${DueDateUtils.formatShort(tx.txDate)} \u00B7 ${tx.category}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (StatementTextUtils.isEmiInstallmentMerchant(tx.merchant)) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: context.folioElevated,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: context.folioBorder),
                        ),
                        child: Text(
                          'EMI Installment',
                          style: TextStyle(
                            color: context.folioTextSecondary,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                    if (tx.isFlaggedFee && tx.flagReason.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: FolioColors.amber.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          tx.flagReason,
                          style: const TextStyle(
                            color: FolioColors.amber,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${tx.isCredit ? '+' : ''}${CurrencyFormatter.formatInr(tx.amount)}',
                style: TextStyle(
                  color: tx.isCredit
                      ? FolioColors.emerald
                      : (tx.isFlaggedFee
                          ? FolioColors.amber
                          : context.folioTextPrimary),
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
