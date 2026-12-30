import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion/folio_transitions.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/theme/folio_tokens.dart';
import '../../core/ui/folio_toast.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/db/app_database.dart';
import '../../data/providers/folio_providers.dart';
import '../cards/screens/card_detail_screen.dart';
import '../insights/portfolio.dart';
import '../loans/screens/loan_detail_screen.dart';
import '../standard/planning.dart';

/// Unified Bill Calendar combining credit cards, loans/EMIs, and planned
/// obligations with agenda (Overdue / Today / Next 7 days / Later) and month
/// views, bank/type/status filters, missing-bill watch, and external-paid undo.
class BillCalendarScreen extends ConsumerStatefulWidget {
  const BillCalendarScreen({super.key});

  @override
  ConsumerState<BillCalendarScreen> createState() => _BillCalendarScreenState();
}

class _BillCalendarScreenState extends ConsumerState<BillCalendarScreen> {
  bool _monthView = false;
  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? _selectedDay;
  String _typeFilter = 'all'; // 'all' | 'card' | 'loan' | 'plan'
  int? _bankFilter;

  String _money(int paise) => CurrencyFormatter.formatInr(paise / 100);

  String _typeOf(Obligation e) => e.card != null
      ? 'card'
      : e.loan != null
      ? 'loan'
      : 'plan';

  String _statusOf(Obligation e, DateTime today) {
    if (e.date.isBefore(today)) return 'Overdue';
    if (e.card != null && e.card!.paidAmount > 0 && !e.card!.isPaidThisCycle) {
      return 'Partial';
    }
    if (e.card != null) return 'Confirmed';
    if (e.loan != null) return 'Scheduled EMI';
    return 'Expected';
  }

  List<Obligation> _filtered(Portfolio p) {
    return p.events.where((e) {
      if (_typeFilter != 'all' && _typeOf(e) != _typeFilter) return false;
      if (_bankFilter != null && p.funding(e) != _bankFilter) return false;
      return true;
    }).toList();
  }

  Future<void> _dismissMissing(MissingBill item) async {
    final db = ref.read(appDatabaseProvider);
    await db
        .into(db.standardRecords)
        .insertOnConflictUpdate(
          StandardRecordsCompanion.insert(
            kind: 'dismissedMissing4',
            token: item.key,
            at: item.expectedDate,
            payload: Value(item.label),
          ),
        );
    if (mounted) {
      FolioToast.info(context, 'Dismissed this occurrence.');
    }
  }

  Future<void> _markPlanPaid(Obligation e) async {
    final plan = e.plan!;
    final db = ref.read(appDatabaseProvider);
    final key = const {'monthly4', 'quarterly4', 'annual4'}.contains(plan.kind)
        ? '${plan.token}/${e.date.year}/${e.date.month}'
        : 'single/${plan.token}';
    await db
        .into(db.standardRecords)
        .insertOnConflictUpdate(
          StandardRecordsCompanion.insert(
            kind: 'cleared4',
            token: key,
            at: e.date,
            owner: Value(plan.token),
          ),
        );
    if (!mounted) return;
    FolioToast.info(context, 'Marked ${plan.payload} paid externally.');
  }

  @override
  Widget build(BuildContext context) {
    final portfolioAsync = ref.watch(portfolioProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bill Calendar'),
        actions: [
          IconButton(
            tooltip: _monthView ? 'Agenda view' : 'Month view',
            icon: Icon(
              _monthView ? LucideIcons.list : LucideIcons.calendarDays,
            ),
            onPressed: () => setState(() => _monthView = !_monthView),
          ),
          IconButton(
            tooltip: 'Manage plans',
            icon: const Icon(LucideIcons.slidersHorizontal),
            onPressed: () => Navigator.push(
              context,
              FolioSmoothRoute<void>(builder: (_) => const Planning()),
            ),
          ),
        ],
      ),
      body: portfolioAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('Unable to load bills.')),
        data: (p) {
          final items = _filtered(p);
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              FolioSpacing.lg,
              FolioSpacing.sm,
              FolioSpacing.lg,
              FolioSpacing.xxl,
            ),
            children: [
              // Filter bar
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final entry in const [
                      ('all', 'All'),
                      ('card', 'Cards'),
                      ('loan', 'EMIs'),
                      ('plan', 'Plans'),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: FolioSpacing.xs),
                        child: ChoiceChip(
                          label: Text(entry.$2),
                          selected: _typeFilter == entry.$1,
                          onSelected: (_) =>
                              setState(() => _typeFilter = entry.$1),
                        ),
                      ),
                    if (p.banks.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(left: FolioSpacing.xs),
                        child: DropdownButton<int?>(
                          value: _bankFilter,
                          hint: const Text('All banks'),
                          underline: const SizedBox.shrink(),
                          items: [
                            const DropdownMenuItem<int?>(
                              value: null,
                              child: Text('All banks'),
                            ),
                            for (final b in p.banks)
                              DropdownMenuItem<int?>(
                                value: b.id,
                                child: Text(
                                  '${b.accountNickname} \u2022\u2022 ${b.last4}',
                                ),
                              ),
                          ],
                          onChanged: (v) => setState(() => _bankFilter = v),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: FolioSpacing.md),

              if (p.missingBills.isNotEmpty) ...[
                Text(
                  'MISSING BILL WATCH',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(height: FolioSpacing.xs),
                for (final mb in p.missingBills)
                  Container(
                    margin: const EdgeInsets.only(bottom: FolioSpacing.xs),
                    padding: const EdgeInsets.all(FolioSpacing.sm),
                    decoration: BoxDecoration(
                      color: context.folioSurface1,
                      borderRadius: BorderRadius.circular(FolioRadius.md),
                      border: Border.all(
                        color: context.folioWarning.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${mb.label} \u00B7 expected ${DateFormat('d MMM').format(mb.expectedDate)}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${mb.category} \u00B7 ${mb.source}'
                          '${mb.estimatedPaise != null ? ' \u00B7 Estimate ${_money(mb.estimatedPaise!)} (not in confirmed total)' : ' \u00B7 Amount unknown'}',
                          style: Theme.of(context).textTheme.bodySmall?.tabular,
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Wrap(
                            spacing: FolioSpacing.xs,
                            children: [
                              if (mb.cardId != null)
                                TextButton(
                                  onPressed: () => Navigator.push(
                                    context,
                                    FolioSmoothRoute<void>(
                                      builder: (_) =>
                                          CardDetailScreen(cardId: mb.cardId!),
                                    ),
                                  ),
                                  child: const Text('Open card'),
                                ),
                              TextButton(
                                onPressed: () => _dismissMissing(mb),
                                child: const Text('Dismiss'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: FolioSpacing.md),
              ],

              if (_monthView) ...[
                _MonthGrid(
                  month: _focusedMonth,
                  selectedDay: _selectedDay,
                  events: items,
                  onPrev: () => setState(() {
                    _focusedMonth = DateTime(
                      _focusedMonth.year,
                      _focusedMonth.month - 1,
                    );
                    _selectedDay = null;
                  }),
                  onNext: () => setState(() {
                    _focusedMonth = DateTime(
                      _focusedMonth.year,
                      _focusedMonth.month + 1,
                    );
                    _selectedDay = null;
                  }),
                  onSelectDay: (d) => setState(() => _selectedDay = d),
                ),
                const SizedBox(height: FolioSpacing.md),
                ..._renderGroup(
                  context,
                  _selectedDay == null
                      ? DateFormat('MMMM yyyy').format(_focusedMonth)
                      : DateFormat('d MMM yyyy').format(_selectedDay!),
                  items.where((e) {
                    if (_selectedDay != null) {
                      return e.date.year == _selectedDay!.year &&
                          e.date.month == _selectedDay!.month &&
                          e.date.day == _selectedDay!.day;
                    }
                    return e.date.year == _focusedMonth.year &&
                        e.date.month == _focusedMonth.month;
                  }).toList(),
                  p,
                ),
              ] else ...[
                ..._renderGroup(
                  context,
                  'Overdue',
                  items.where((e) => e.date.isBefore(p.today)).toList(),
                  p,
                ),
                ..._renderGroup(
                  context,
                  'Today',
                  items.where((e) => e.date == p.today).toList(),
                  p,
                ),
                ..._renderGroup(
                  context,
                  'Next 7 days',
                  items
                      .where(
                        (e) =>
                            e.date.isAfter(p.today) &&
                            !e.date.isAfter(
                              p.today.add(const Duration(days: 7)),
                            ),
                      )
                      .toList(),
                  p,
                ),
                ..._renderGroup(
                  context,
                  'Later',
                  items
                      .where(
                        (e) => e.date.isAfter(
                          p.today.add(const Duration(days: 7)),
                        ),
                      )
                      .toList(),
                  p,
                ),
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: FolioSpacing.xl,
                    ),
                    child: Text(
                      'No bills match this filter.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }

  List<Widget> _renderGroup(
    BuildContext context,
    String heading,
    List<Obligation> rows,
    Portfolio p,
  ) {
    if (rows.isEmpty) return const [];
    return [
      Padding(
        padding: const EdgeInsets.only(
          top: FolioSpacing.sm,
          bottom: FolioSpacing.xs,
        ),
        child: Text(
          heading.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ),
      for (final e in rows)
        Container(
          margin: const EdgeInsets.only(bottom: FolioSpacing.xs),
          decoration: BoxDecoration(
            color: context.folioSurface1,
            borderRadius: BorderRadius.circular(FolioRadius.md),
            border: Border.all(color: context.folioBorder),
          ),
          child: ListTile(
            leading: Container(
              width: 44,
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                color: context.folioSurface2,
                borderRadius: BorderRadius.circular(FolioRadius.xs),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    DateFormat('MMM').format(e.date).toUpperCase(),
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: context.folioTextMuted,
                    ),
                  ),
                  Text(
                    '${e.date.day}'.padLeft(2, '0'),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: context.folioTextPrimary,
                    ).tabular,
                  ),
                ],
              ),
            ),
            title: Text(
              p.label(e),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            subtitle: Text(
              '${_statusOf(e, p.today)} \u00B7 ${p.banks.where((b) => b.id == p.funding(e)).firstOrNull?.accountNickname ?? 'Unassigned'}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            trailing: Text(
              _money(e.amount),
              style: Theme.of(context).textTheme.titleSmall?.tabular,
            ),
            onTap: () {
              if (e.card != null) {
                Navigator.push(
                  context,
                  FolioSmoothRoute<void>(
                    builder: (_) => CardDetailScreen(cardId: e.card!.id),
                  ),
                );
              } else if (e.loan != null) {
                Navigator.push(
                  context,
                  FolioSmoothRoute<void>(
                    builder: (_) => LoanDetailScreen(loanId: e.loan!.id),
                  ),
                );
              } else if (e.plan != null) {
                _markPlanPaid(e);
              }
            },
          ),
        ),
    ];
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.selectedDay,
    required this.events,
    required this.onPrev,
    required this.onNext,
    required this.onSelectDay,
  });

  final DateTime month;
  final DateTime? selectedDay;
  final List<Obligation> events;
  final VoidCallback onPrev, onNext;
  final ValueChanged<DateTime> onSelectDay;

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leadingBlanks = first.weekday - 1;
    final eventDays = events
        .where((e) => e.date.year == month.year && e.date.month == month.month)
        .map((e) => e.date.day)
        .toSet();
    return Container(
      padding: const EdgeInsets.all(FolioSpacing.md),
      decoration: BoxDecoration(
        color: context.folioSurface1,
        borderRadius: BorderRadius.circular(FolioRadius.lg),
        border: Border.all(color: context.folioBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onPrev,
                tooltip: 'Previous month',
                icon: const Icon(LucideIcons.chevronLeft, size: 18),
              ),
              Expanded(
                child: Text(
                  DateFormat('MMMM yyyy').format(month),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                onPressed: onNext,
                tooltip: 'Next month',
                icon: const Icon(LucideIcons.chevronRight, size: 18),
              ),
            ],
          ),
          const SizedBox(height: FolioSpacing.xs),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.0,
            ),
            itemCount: leadingBlanks + daysInMonth,
            itemBuilder: (_, index) {
              if (index < leadingBlanks) return const SizedBox.shrink();
              final day = index - leadingBlanks + 1;
              final d = DateTime(month.year, month.month, day);
              final hasEvent = eventDays.contains(day);
              final selected =
                  selectedDay?.year == d.year &&
                  selectedDay?.month == d.month &&
                  selectedDay?.day == d.day;
              return InkWell(
                borderRadius: BorderRadius.circular(FolioRadius.pill),
                onTap: () => onSelectDay(d),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected
                        ? context.folioPrimaryCta
                        : Colors.transparent,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$day',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: hasEvent || selected
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: selected
                              ? Colors.white
                              : context.folioTextPrimary,
                        ).tabular,
                      ),
                      if (hasEvent)
                        Container(
                          width: 4,
                          height: 4,
                          margin: const EdgeInsets.only(top: 1),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selected ? Colors.white : context.folioAccent,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
