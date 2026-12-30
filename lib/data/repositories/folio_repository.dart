import 'dart:convert';

import 'package:cryptography/cryptography.dart' show Sha256;
import 'package:drift/drift.dart';

import '../../core/services/notification_service.dart';
import '../../core/utils/money.dart';
import '../../features/banks/domain/bank_balance_engine.dart';
import '../../features/cards/domain/billing_cycle_utils.dart';
import '../../features/cards/skins/card_network.dart';
import '../../features/statements/domain/statement_reconciler.dart';
import '../../features/statements/parser/statement_models.dart';
import '../../features/v4/obligations.dart';
import '../db/app_database.dart';
import 'snapshot_validation.dart';
import 'balance_projection.dart';

/// Outcome returned by [FolioRepository.deleteStatement].
enum DeleteStatementOutcome {
  archivedDeleted,
  activeRestoredFromPrevious,
  activeResetToSchedule,
}

/// Unified repository encapsulating all encrypted Drift operations,
/// payment-history logging, parsed statement storage, SMS sync checkpoints,
/// backup serialization, and reminder syncing.
class FolioRepository {
  FolioRepository({required this._db, required this._notifications});

  final AppDatabase _db;
  final NotificationService _notifications;

  /// Persist an immutable cycle identity and project its live ledger to
  /// the compatibility fields consumed by reminders and legacy screens.
  Future<void> _project(
    int id, {
    DateTime? previous,
    bool review = false,
  }) async {
    final card = (await getCardById(id))!;
    final date = BillingCycleUtils.dayOnly(
      card.activeStatementDate ??
          BillingCycleUtils.lastStatementDate(card.statementDay),
    );
    final due =
        card.activeDueDate ??
        BillingCycleUtils.dueDateForStatement(
          statementDate: date,
          statementDay: card.statementDay,
          dueDay: card.dueDay,
        );
    if (previous != null &&
        previous != date &&
        previous.difference(date).inDays.abs() <= 4) {
      await (_db.update(_db.paymentHistory)..where(
            (t) =>
                t.entityType.equals('card') &
                t.entityId.equals(id) &
                t.cycleAt.equals(previous),
          ))
          .write(PaymentHistoryCompanion(cycleAt: Value(date)));
      await (_db.delete(_db.cardBillingCycles)..where(
            (b) => b.cardId.equals(id) & b.statementDate.equals(previous),
          ))
          .go();
    }
    final billed = Money.paise(card.totalDue);
    final rows =
        await (_db.select(_db.paymentHistory)..where(
              (p) =>
                  p.entityId.equals(id) &
                  p.entityType.equals('card') &
                  p.isReverted.not(),
            ))
            .get();
    final paid = BillingCycleUtils.paymentsForCurrentCycle(
      card,
      rows,
    ).fold<int>(0, (v, p) => v + Money.paise(p.amount));
    final settled = billed > 0 && paid >= billed;
    if (card.billSource != 'none' || billed > 0) {
      await _db
          .into(_db.cardBillingCycles)
          .insertOnConflictUpdate(
            CardBillingCyclesCompanion.insert(
              cardId: id,
              statementDate: date,
              dueDate: due,
              billedPaise: billed,
              minimumPaise: Money.paise(card.minDue),
              source: card.billSource,
              needsReview: Value(review),
            ),
          );
    }
    await (_db.update(_db.creditCards)..where((c) => c.id.equals(id))).write(
      CreditCardsCompanion(
        activeStatementDate: Value(date),
        activeDueDate: Value(due),
        paidAmount: Value(paid / 100),
        isPaidThisCycle: Value(settled),
        lastPaidCycleDate: Value(settled ? date : null),
      ),
    );
  }

  // --- Reactive Streams ---

  Stream<List<CreditCardEntry>> watchCards() {
    return (_db.select(_db.creditCards)..orderBy([
          (t) => OrderingTerm(expression: t.sortOrder),
          (t) => OrderingTerm(expression: t.id),
        ]))
        .watch();
  }

  Stream<List<LoanEntry>> watchLoans() {
    return (_db.select(_db.loans)..orderBy([
          (t) => OrderingTerm(expression: t.emiDay),
          (t) => OrderingTerm(expression: t.id),
        ]))
        .watch()
        .map(
          (rows) => rows
              .map(
                (loan) =>
                    loan.isPaidThisMonth &&
                        loan.paidMonth != null &&
                        loan.paidMonth != Money.month(DateTime.now())
                    ? loan.copyWith(isPaidThisMonth: false)
                    : loan,
              )
              .toList(),
        );
  }

  Future<void> refreshLoanMonth(
    DateTime date, {
    required bool remindersEnabled,
  }) async {
    final month = Money.month(date);
    final rows =
        await (_db.select(_db.loans)..where(
              (l) => l.isPaidThisMonth & l.paidMonth.isSmallerThanValue(month),
            ))
            .get();
    for (final loan in rows) {
      await (_db.update(_db.loans)..where(
            (l) => l.id.equals(loan.id) & l.paidMonth.isSmallerThanValue(month),
          ))
          .write(const LoansCompanion(isPaidThisMonth: Value(false)));
      if (loan.paidEmis < loan.totalEmis) {
        await _notifications.scheduleLoan(
          loan.copyWith(isPaidThisMonth: false),
          enabled: remindersEnabled,
        );
      }
    }
  }

  Stream<List<BankAccountEntry>> watchBankAccounts() {
    return (_db.select(_db.bankAccounts)..orderBy([
          (t) => OrderingTerm(
            expression: t.currentBalance,
            mode: OrderingMode.desc,
          ),
          (t) => OrderingTerm(expression: t.id),
        ]))
        .watch();
  }

  Stream<List<PaymentHistoryEntry>> watchPaymentHistory({
    String? entityType,
    int? entityId,
  }) {
    final query = _db.select(_db.paymentHistory)
      ..where((t) => t.isReverted.not());
    if (entityType != null && entityId != null) {
      query.where(
        (t) => t.entityType.equals(entityType) & t.entityId.equals(entityId),
      );
    }
    query.orderBy([
      (t) => OrderingTerm(expression: t.paidAt, mode: OrderingMode.desc),
      (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
    ]);
    return query.watch();
  }

  // --- Statements (Schema v2) ---

  Stream<List<StatementEntry>> watchStatementsForCard(int cardId) {
    return (_db.select(_db.statements)
          ..where((t) => t.cardId.equals(cardId))
          ..orderBy([
            (t) => OrderingTerm(
              expression: t.statementDate,
              mode: OrderingMode.desc,
            ),
            (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  Stream<Map<int, StatementEntry>> watchLatestStatementsByCard() {
    return (_db.select(_db.statements)..orderBy([
          (t) => OrderingTerm(
            expression: t.statementDate,
            mode: OrderingMode.desc,
          ),
          (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
        ]))
        .watch()
        .map((rows) {
          final map = <int, StatementEntry>{};
          for (final row in rows) {
            map.putIfAbsent(row.cardId, () => row);
          }
          return map;
        });
  }

  Stream<List<StatementTransactionEntry>> watchTransactionsForStatement(
    int statementId,
  ) {
    return (_db.select(_db.statementTransactions)
          ..where((t) => t.statementId.equals(statementId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.txDate, mode: OrderingMode.desc),
            (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  // --- Unified Card Transactions (Schema v4: Unbilled + Billed) ---

  Stream<List<CardTransactionEntry>> watchUnbilledTransactions() {
    return (_db.select(_db.cardTransactions)
          ..where((t) => t.statementId.isNull())
          ..orderBy([
            (t) => OrderingTerm(expression: t.txDate, mode: OrderingMode.desc),
            (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  Stream<List<CardTransactionEntry>> watchCardTransactions(int cardId) {
    return (_db.select(_db.cardTransactions)
          ..where((t) => t.cardId.equals(cardId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.txDate, mode: OrderingMode.desc),
            (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  Future<List<CardTransactionEntry>> getUnbilledForCard(int cardId) {
    return (_db.select(
      _db.cardTransactions,
    )..where((t) => t.cardId.equals(cardId) & t.statementId.isNull())).get();
  }

  Future<CreditCardEntry?> getCardById(int cardId) {
    return (_db.select(
      _db.creditCards,
    )..where((t) => t.id.equals(cardId))).getSingleOrNull();
  }

  Stream<List<BankTransactionEntry>> watchBankTransactions(int accountId) {
    return (_db.select(_db.bankTransactions)
          ..where((t) => t.accountId.equals(accountId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.txDate, mode: OrderingMode.desc),
            (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  Future<List<({double amount, DateTime txDate})>>
  getCardPaymentEvents() async {
    final rows =
        await (_db.select(_db.paymentHistory)
              ..where((t) => t.entityType.equals('card') & t.isReverted.not())
              ..orderBy([
                (t) =>
                    OrderingTerm(expression: t.paidAt, mode: OrderingMode.desc),
              ])
              ..limit(50))
            .get();
    return rows.map((r) => (amount: r.amount, txDate: r.paidAt)).toList();
  }

  Future<bool> logCardTransactionFromSmsIfNew({
    required int cardId,
    required DateTime txDate,
    required String merchant,
    required double amount,
    required bool isCredit,
    required String category,
    required String source,
    String? eventKey,
    double? updatedAvailableLimit,
    DateTime? limitTimestamp,
  }) async {
    final dayStart = BillingCycleUtils.dayOnly(txDate);
    final dayEnd = dayStart.add(const Duration(days: 1));
    final normMerchant = merchant.trim().toLowerCase();

    final existing =
        await (_db.select(_db.cardTransactions)..where(
              (t) =>
                  t.cardId.equals(cardId) &
                  t.isCredit.equals(isCredit) &
                  t.txDate.isBiggerOrEqualValue(dayStart) &
                  t.txDate.isSmallerThanValue(dayEnd),
            ))
            .get();
    final isDup = existing.any(
      (r) => eventKey != null && r.eventKey != null
          ? r.eventKey == eventKey
          : (r.amount - amount).abs() < 0.01 &&
                r.merchant.trim().toLowerCase() == normMerchant,
    );
    if (isDup) {
      if (updatedAvailableLimit != null) {
        await updateCardAvailableLimit(
          cardId: cardId,
          availableLimit: updatedAvailableLimit,
          updatedAt: limitTimestamp,
        );
      }
      return false;
    }

    await logCardTransaction(
      cardId: cardId,
      eventKey: eventKey,
      txDate: dayStart,
      merchant: merchant,
      amount: amount,
      isCredit: isCredit,
      category: category,
      source: source,
      updatedAvailableLimit: updatedAvailableLimit,
      limitTimestamp: limitTimestamp,
    );
    return true;
  }

  Future<int> logCardTransaction({
    required int cardId,
    required DateTime txDate,
    required String merchant,
    required double amount,
    required bool isCredit,
    required String category,
    required String source,
    int? statementId,
    String? eventKey,
    bool isFlaggedFee = false,
    String flagReason = '',
    bool isEmiInstallment = false,
    double? updatedAvailableLimit,
    DateTime? limitTimestamp,
  }) async {
    return _db.transaction(() async {
      final id = await _db
          .into(_db.cardTransactions)
          .insert(
            CardTransactionsCompanion.insert(
              cardId: cardId,
              statementId: Value(statementId),
              eventKey: Value(eventKey),
              txDate: txDate,
              merchant: merchant.trim(),
              amount: amount,
              isCredit: Value(isCredit),
              category: Value(category),
              source: Value(source),
              isFlaggedFee: Value(isFlaggedFee),
              flagReason: Value(flagReason),
              isEmiInstallment: Value(isEmiInstallment),
              createdAt: Value(DateTime.now()),
            ),
          );
      if (updatedAvailableLimit != null && updatedAvailableLimit >= 0) {
        final ts = limitTimestamp ?? DateTime.now();
        final card = await (_db.select(
          _db.creditCards,
        )..where((t) => t.id.equals(cardId))).getSingleOrNull();
        if (card != null &&
            (card.limitUpdatedAt == null ||
                !ts.isBefore(card.limitUpdatedAt!))) {
          await (_db.update(
            _db.creditCards,
          )..where((t) => t.id.equals(cardId))).write(
            CreditCardsCompanion(
              availableLimit: Value(updatedAvailableLimit),
              limitUpdatedAt: Value(ts),
            ),
          );
        }
      }
      return id;
    });
  }

  Future<void> updateCardAvailableLimit({
    required int cardId,
    required double availableLimit,
    double? cashLimit,
    DateTime? updatedAt,
  }) async {
    final ts = updatedAt ?? DateTime.now();
    final card = await (_db.select(
      _db.creditCards,
    )..where((t) => t.id.equals(cardId))).getSingleOrNull();
    if (card == null) return;
    if (card.limitUpdatedAt != null && ts.isBefore(card.limitUpdatedAt!)) {
      return;
    }
    await (_db.update(
      _db.creditCards,
    )..where((t) => t.id.equals(cardId))).write(
      CreditCardsCompanion(
        availableLimit: Value(availableLimit),
        cashLimit: cashLimit != null ? Value(cashLimit) : const Value.absent(),
        limitUpdatedAt: Value(ts),
      ),
    );
  }

  Future<void> deleteCardTransaction(int id) {
    return (_db.delete(
      _db.cardTransactions,
    )..where((t) => t.id.equals(id))).go();
  }

  Future<void> updateUnifiedTransactionCategory(int id, String category) {
    return _db.transaction(() async {
      await (_db.update(_db.cardTransactions)..where((t) => t.id.equals(id)))
          .write(CardTransactionsCompanion(category: Value(category)));
      await (_db.update(_db.statementTransactions)
            ..where((t) => t.ledgerId.equals(id)))
          .write(StatementTransactionsCompanion(category: Value(category)));
    });
  }

  Future<List<StatementEntry>> getAllStatements() =>
      _db.select(_db.statements).get();

  Future<List<StatementTransactionEntry>> getAllStatementTransactions() =>
      _db.select(_db.statementTransactions).get();

  Future<List<CardTransactionEntry>> getAllCardTransactions() =>
      _db.select(_db.cardTransactions).get();

  Future<int> saveParsedStatementAndUpdateCard({
    required int cardId,
    required String billingMonth,
    required DateTime statementDate,
    required DateTime dueDate,
    DateTime? billingPeriodStart,
    DateTime? billingPeriodEnd,
    required double totalDue,
    required double minDue,
    required double totalSpend,
    required double totalCredits,
    required double totalFees,
    double? previousDues,
    double? paymentsCredits,
    double? purchasesDebit,
    double? financeCharges,
    double? availableCreditLimit,
    double? availableCashLimit,
    int? rewardPoints,
    double? creditLimitFromStatement,
    required List<ParsedTransaction> transactions,
    String? savePdfPassword,
    bool updateStatementDay = true,
    bool updateDueDay = true,
    bool archiveOnly = false,
    bool forceUpdateActiveCycle = false,
    required bool remindersEnabled,
  }) async {
    final digest = await Sha256().hash(
      utf8.encode(
        jsonEncode([
          BillingCycleUtils.dayOnly(statementDate).toIso8601String(),
          BillingCycleUtils.dayOnly(dueDate).toIso8601String(),
          Money.paise(totalDue),
          Money.paise(minDue),
          for (final t in transactions)
            [
              t.date.toIso8601String(),
              t.merchant,
              Money.paise(t.amount),
              t.isCredit,
            ],
        ]),
      ),
    );
    final fingerprint = base64Url.encode(digest.bytes);
    bool didUpdateCard = false;
    final statementId = await _db.transaction(() async {
      final existingCard = await (_db.select(
        _db.creditCards,
      )..where((t) => t.id.equals(cardId))).getSingle();

      final isHistorical = BillingCycleUtils.isHistoricalStatement(
        parsedStatementDate: statementDate,
        parsedDueDate: dueDate,
        card: existingCard,
      );
      final shouldArchiveOnly =
          archiveOnly || (isHistorical && !forceUpdateActiveCycle);

      final duplicate =
          await (_db.select(_db.statements)
                ..where(
                  (s) =>
                      s.cardId.equals(cardId) &
                      s.fingerprint.equals(fingerprint),
                )
                ..limit(1))
              .getSingleOrNull();
      if (duplicate != null && (!duplicate.archived || shouldArchiveOnly)) {
        return duplicate.id;
      }
      if (duplicate != null) {
        await (_db.update(_db.statements)
              ..where((s) => s.id.equals(duplicate.id)))
            .write(const StatementsCompanion(archived: Value(false)));
      }
      final newStmtId =
          duplicate?.id ??
          await _db
              .into(_db.statements)
              .insert(
                StatementsCompanion.insert(
                  fingerprint: Value(fingerprint),
                  archived: Value(shouldArchiveOnly),
                  cardId: cardId,
                  billingMonth: billingMonth,
                  statementDate: statementDate,
                  dueDate: dueDate,
                  billingPeriodStart: Value(billingPeriodStart),
                  billingPeriodEnd: Value(billingPeriodEnd),
                  totalDue: Value(totalDue),
                  minDue: Value(minDue),
                  totalSpend: Value(totalSpend),
                  totalCredits: Value(totalCredits),
                  totalFees: Value(totalFees),
                  previousDues: Value(previousDues),
                  paymentsCredits: Value(paymentsCredits),
                  purchasesDebit: Value(purchasesDebit),
                  financeCharges: Value(financeCharges),
                  availableCreditLimit: Value(availableCreditLimit),
                  availableCashLimit: Value(availableCashLimit),
                  rewardPoints: Value(rewardPoints),
                  parsedAt: Value(DateTime.now()),
                ),
              );

      // Keep statement_transactions populated for StatementOverviewScreen & backups.
      final stmtDay = BillingCycleUtils.dayOnly(statementDate);
      if (duplicate == null) {
        final evidence = Map<ParsedTransaction, int>.identity();
        for (final tx in transactions) {
          evidence[tx] = await _db
              .into(_db.statementTransactions)
              .insert(
                StatementTransactionsCompanion.insert(
                  statementId: newStmtId,
                  cardId: cardId,
                  txDate: tx.date,
                  merchant: tx.merchant,
                  amount: tx.amount,
                  isCredit: Value(tx.isCredit),
                  category: Value(tx.category),
                  isFlaggedFee: Value(tx.isFlaggedFee),
                  flagReason: Value(tx.flagReason),
                ),
              );
        }

        // Reconcile existing unbilled card_transactions against PDF rows so
        // matching SMS/IMAP/manual entries merge instead of duplicating.
        // For historical archive-only imports, never consume newer unbilled spends.
        final allUnbilled =
            await (_db.select(_db.cardTransactions)..where(
                  (t) => t.cardId.equals(cardId) & t.statementId.isNull(),
                ))
                .get();
        final existingUnbilled = shouldArchiveOnly
            ? allUnbilled
                  .where(
                    (u) =>
                        !BillingCycleUtils.dayOnly(u.txDate).isAfter(stmtDay),
                  )
                  .toList()
            : allUnbilled;

        final recon = StatementReconciler.reconcile(
          unbilledTransactions: existingUnbilled,
          parsedPdfTransactions: transactions,
        );

        for (final m in recon.matched) {
          await (_db.update(
            _db.statementTransactions,
          )..where((t) => t.id.equals(evidence[m.pdfTx]!))).write(
            StatementTransactionsCompanion(
              ledgerId: Value(m.unbilledTxId),
              category: Value(m.preservedCategory),
            ),
          );
          await (_db.update(
            _db.cardTransactions,
          )..where((t) => t.id.equals(m.unbilledTxId))).write(
            CardTransactionsCompanion(
              statementId: Value(newStmtId),
              category: Value(m.preservedCategory),
              isFlaggedFee: Value(m.pdfTx.isFlaggedFee),
              flagReason: Value(m.pdfTx.flagReason),
              isEmiInstallment: Value(m.pdfTx.isEmiInstallment),
            ),
          );
        }

        for (final tx in recon.unmatchedPdfTransactions) {
          final ledgerId = await _db
              .into(_db.cardTransactions)
              .insert(
                CardTransactionsCompanion.insert(
                  cardId: cardId,
                  statementId: Value(newStmtId),
                  txDate: tx.date,
                  merchant: tx.merchant,
                  amount: tx.amount,
                  isCredit: Value(tx.isCredit),
                  category: Value(tx.category),
                  source: const Value('pdf'),
                  isFlaggedFee: Value(tx.isFlaggedFee),
                  flagReason: Value(tx.flagReason),
                  isEmiInstallment: Value(tx.isEmiInstallment),
                  createdAt: Value(DateTime.now()),
                ),
              );
          await (_db.update(_db.statementTransactions)
                ..where((t) => t.id.equals(evidence[tx]!)))
              .write(StatementTransactionsCompanion(ledgerId: Value(ledgerId)));
        }
      }
      if (shouldArchiveOnly) {
        // Archive strictly for history; never mutate active bill, dates, paid
        // state, or trigger OVERDUE notifications.
        if (savePdfPassword != null && savePdfPassword.isNotEmpty) {
          await (_db.update(_db.creditCards)..where((t) => t.id.equals(cardId)))
              .write(CreditCardsCompanion(pdfPassword: Value(savePdfPassword)));
        }
        return newStmtId;
      }

      didUpdateCard = true;
      final dueDayDate = BillingCycleUtils.dayOnly(dueDate);
      final alreadyPaidSameCycle =
          existingCard.isPaidThisCycle &&
          existingCard.lastPaidCycleDate != null &&
          stmtDay
                  .difference(
                    BillingCycleUtils.dayOnly(existingCard.lastPaidCycleDate!),
                  )
                  .inDays
                  .abs() <=
              4;

      await (_db.update(
        _db.creditCards,
      )..where((t) => t.id.equals(cardId))).write(
        CreditCardsCompanion(
          totalDue: Value(totalDue),
          minDue: Value(minDue),
          dueDay: updateDueDay ? Value(dueDate.day) : const Value.absent(),
          statementDay: updateStatementDay
              ? Value(statementDate.day)
              : const Value.absent(),
          activeStatementDate: Value(stmtDay),
          activeDueDate: Value(dueDayDate),
          billSource: const Value('pdf'),
          creditLimit:
              creditLimitFromStatement != null &&
                  creditLimitFromStatement > 0 &&
                  existingCard.creditLimit <= 0
              ? Value(creditLimitFromStatement)
              : const Value.absent(),
          availableLimit: availableCreditLimit != null
              ? Value(availableCreditLimit)
              : const Value.absent(),
          cashLimit: availableCashLimit != null
              ? Value(availableCashLimit)
              : const Value.absent(),
          limitUpdatedAt: availableCreditLimit != null
              ? Value(DateTime.now())
              : const Value.absent(),
          paidAmount: alreadyPaidSameCycle
              ? const Value.absent()
              : Value(totalDue > 0 ? 0.0 : existingCard.paidAmount),
          isPaidThisCycle: alreadyPaidSameCycle
              ? const Value.absent()
              : Value(totalDue <= 0),
          lastPaidCycleDate: alreadyPaidSameCycle
              ? Value(stmtDay)
              : (totalDue <= 0 ? Value(stmtDay) : const Value(null)),
          pdfPassword: savePdfPassword != null && savePdfPassword.isNotEmpty
              ? Value(savePdfPassword)
              : const Value.absent(),
        ),
      );

      await _project(cardId, previous: existingCard.activeStatementDate);
      return newStmtId;
    });

    if (didUpdateCard) {
      final updated = await (_db.select(
        _db.creditCards,
      )..where((t) => t.id.equals(cardId))).getSingle();
      await _notifications.scheduleCard(updated, enabled: remindersEnabled);
    }
    return statementId;
  }

  Future<void> updateTransactionCategory(int transactionId, String category) {
    return _db.transaction(() async {
      final row = await (_db.select(
        _db.statementTransactions,
      )..where((t) => t.id.equals(transactionId))).getSingle();
      if (row.ledgerId != null) {
        await updateUnifiedTransactionCategory(row.ledgerId!, category);
      } else {
        await (_db.update(_db.statementTransactions)
              ..where((t) => t.id.equals(transactionId)))
            .write(StatementTransactionsCompanion(category: Value(category)));
      }
    });
  }

  Future<void> saveCardPdfPassword(int cardId, String? password) {
    return (_db.update(_db.creditCards)..where((t) => t.id.equals(cardId)))
        .write(CreditCardsCompanion(pdfPassword: Value(password)));
  }

  Future<void> updateCardPreferredUpiApp(int cardId, String? packageName) {
    return (_db.update(_db.creditCards)..where((t) => t.id.equals(cardId)))
        .write(CreditCardsCompanion(preferredUpiPackage: Value(packageName)));
  }

  /// Applies a verified bill SMS update (priority rank 2) subject to strict
  /// cycle-lock, manual edit anchor, and source-priority guards. Returns `true`
  /// when applied, or `false` if blocked.
  Future<bool> updateCardBillDueFromSms({
    required int cardId,
    required double totalDue,
    double? minDue,
    int? dueDay,
    DateTime? dueDate,
    DateTime? statementDate,
    DateTime? smsTimestamp,
    required bool remindersEnabled,
  }) async {
    final existing = await (_db.select(
      _db.creditCards,
    )..where((t) => t.id.equals(cardId))).getSingleOrNull();
    if (existing == null) return false;

    if (smsTimestamp != null &&
        existing.manualBillAnchorAt != null &&
        !smsTimestamp.isAfter(existing.manualBillAnchorAt!)) {
      return false;
    }

    final resolvedDueDate = dueDate != null
        ? BillingCycleUtils.dayOnly(dueDate)
        : (dueDay != null
              ? BillingCycleUtils.dayOnly(
                  BillingCycleUtils.compute(
                    statementDay: existing.statementDay,
                    dueDay: dueDay.clamp(1, 31),
                  ).activeCycleDueDate,
                )
              : null);

    final inferredStmtDate = statementDate != null
        ? BillingCycleUtils.dayOnly(statementDate)
        : (dueDate != null
              ? BillingCycleUtils.inferStatementDateFromDueDate(
                  dueDate: dueDate,
                  statementDay: existing.statementDay,
                  dueDay: dueDay ?? existing.dueDay,
                )
              : null);

    final decision = BillingCycleUtils.evaluateBillUpdate(
      currentActiveStatementDate: existing.activeStatementDate,
      currentBillSource: existing.billSource,
      currentIsPaid: existing.isPaidThisCycle,
      newStatementDate: inferredStmtDate,
      incomingSource: 'sms',
    );

    if (decision == BillUpdateDecision.blockedLowerPriority ||
        decision == BillUpdateDecision.blockedAlreadyPaid ||
        decision == BillUpdateDecision.blockedOlderCycle) {
      return false;
    }

    final isNewCycle = decision == BillUpdateDecision.openNewCycle;
    if (existing.manualBillAnchorAt != null && !isNewCycle) return false;
    if (isNewCycle &&
        existing.totalDue > existing.paidAmount &&
        !existing.isPaidThisCycle &&
        existing.activeStatementDate != null &&
        (inferredStmtDate == null ||
            inferredStmtDate.isAfter(existing.activeStatementDate!))) {
      // Preserve the incoming newer statement in card_billing_cycles flagged
      // for carry-forward reconciliation rather than silently discarding it or
      // double-summing / auto-closing the unpaid prior cycle.
      if (inferredStmtDate != null && totalDue >= 0) {
        final conflictDue = resolvedDueDate ??
            BillingCycleUtils.dueDateForStatement(
              statementDate: inferredStmtDate,
              statementDay: existing.statementDay,
              dueDay: dueDay ?? existing.dueDay,
            );
        await _db.into(_db.cardBillingCycles).insertOnConflictUpdate(
          CardBillingCyclesCompanion.insert(
            cardId: cardId,
            statementDate: BillingCycleUtils.dayOnly(inferredStmtDate),
            dueDate: BillingCycleUtils.dayOnly(conflictDue),
            billedPaise: Money.paise(totalDue),
            minimumPaise: Money.paise(minDue ?? 0),
            source: 'sms',
            needsReview: const Value(true),
          ),
        );
      }
      return false;
    }
    final nextDueDate =
        resolvedDueDate ??
        (inferredStmtDate != null
            ? BillingCycleUtils.dueDateForStatement(
                statementDate: inferredStmtDate,
                statementDay: existing.statementDay,
                dueDay: dueDay ?? existing.dueDay,
              )
            : existing.activeDueDate);

    await _db.transaction(() async {
      await (_db.update(
        _db.creditCards,
      )..where((t) => t.id.equals(cardId))).write(
        CreditCardsCompanion(
          totalDue: Value(totalDue),
          minDue: minDue != null ? Value(minDue) : const Value.absent(),
          dueDay: dueDate != null
              ? Value(dueDate.day)
              : (dueDay != null
                    ? Value(dueDay.clamp(1, 31))
                    : const Value.absent()),
          activeStatementDate: inferredStmtDate != null
              ? Value(inferredStmtDate)
              : const Value.absent(),
          activeDueDate: nextDueDate != null
              ? Value(nextDueDate)
              : const Value.absent(),
          billSource: const Value('sms'),
          paidAmount: isNewCycle ? const Value(0.0) : const Value.absent(),
          isPaidThisCycle: isNewCycle
              ? Value(totalDue <= 0)
              : (totalDue <= 0 ? const Value(true) : const Value.absent()),
          lastPaidCycleDate: isNewCycle
              ? (totalDue <= 0 ? Value(inferredStmtDate) : const Value(null))
              : const Value.absent(),
        ),
      );
      await _project(cardId, previous: existing.activeStatementDate);
    });
    final updated = (await getCardById(cardId))!;
    await _notifications.scheduleCard(updated, enabled: remindersEnabled);
    return true;
  }

  /// Applies a credit card bill payment confirmation SMS (deduplicated by
  /// SHA-256 `sourceSmsKey` + ref ID / amount / date), enforcing statement-date
  /// cutoff, manual edit/undo anchor, and reverted ledger checks.
  static Future<String> fingerprint(String scope, String text) async =>
      base64Url.encode(
        (await Sha256().hash(
          utf8.encode('$scope|${text.trim().toUpperCase()}'),
        )).bytes,
      );

  Future<bool> recordCardPaymentFromSms({
    required CreditCardEntry card,
    required double amount,
    required DateTime paidAt,
    DateTime? smsTimestamp,
    String? referenceId,
    String? sourceSmsKey,
    required bool remindersEnabled,
    String source = 'sms',
  }) async {
    final id = card.id;
    final saved = await _db.transaction(() async {
      final card = await getCardById(id);
      if (card == null ||
          !amount.isFinite ||
          Money.paise(amount) <= 0 ||
          Money.paise(amount) >
              Money.paise(card.totalDue) - Money.paise(card.paidAmount)) {
        return false;
      }
      final smsTime = smsTimestamp ?? paidAt;
      final cleanRef = referenceId?.trim().toUpperCase();
      final dayStart = BillingCycleUtils.dayOnly(paidAt);
      final stmtStart = BillingCycleUtils.dayOnly(
        card.activeStatementDate ??
            BillingCycleUtils.lastStatementDate(card.statementDay, smsTime),
      );

      // 1. Strict statement-date cutoff
      if (smsTime.isBefore(stmtStart) || paidAt.isBefore(stmtStart)) {
        return false;
      }

      // 2. Manual edit / Paid-Undo anchor guard
      if (card.manualBillAnchorAt != null &&
          !smsTime.isAfter(card.manualBillAnchorAt!)) {
        return false;
      }

      // 3. Persistent processed / reverted / dismissed SMS key check
      if (sourceSmsKey != null && sourceSmsKey.isNotEmpty) {
        final existingKey = await (_db.select(
          _db.processedSmsKeys,
        )..where((t) => t.dedupeKey.equals(sourceSmsKey))).getSingleOrNull();
        if (existingKey != null) return false;
      }

      final history =
          await (_db.select(_db.paymentHistory)..where(
                (t) =>
                    t.entityType.equals('card') &
                    t.entityId.equals(card.id) &
                    t.isReverted.not(),
              ))
              .get();

      final refHash = cleanRef == null || cleanRef.isEmpty
          ? null
          : await fingerprint('INR settlement', cleanRef);
      final isDup = history.any((h) {
        if (sourceSmsKey != null &&
            sourceSmsKey.isNotEmpty &&
            h.sourceSmsKey == sourceSmsKey) {
          return true;
        }
        if (refHash != null && h.referenceHash != null) {
          return refHash == h.referenceHash;
        }
        if (Money.paise(h.amount) != Money.paise(amount)) return false;
        if (cleanRef != null &&
            cleanRef.isNotEmpty &&
            h.note.toUpperCase().contains(cleanRef)) {
          return true;
        }
        return BillingCycleUtils.dayOnly(h.paidAt) == dayStart;
      });
      if (isDup) return false;

      final noteBase = source == 'imap'
          ? 'Confirmed via IMAP email alert'
          : 'Confirmed via on-device SMS sync';
      final note = noteBase;
      await _db
          .into(_db.paymentHistory)
          .insert(
            PaymentHistoryCompanion.insert(
              entityType: 'card',
              entityId: card.id,
              amount: Money.exact(amount),
              cycleAt: Value(stmtStart),
              paidAt: Value(paidAt),
              note: Value(note),
              referenceHash: Value(refHash),
              sourceSmsKey: Value(sourceSmsKey),
            ),
          );
      if (refHash != null) await _linkReference(refHash, Money.paise(amount));
      if (sourceSmsKey != null && sourceSmsKey.isNotEmpty) {
        await _db
            .into(_db.processedSmsKeys)
            .insert(
              ProcessedSmsKeysCompanion.insert(
                dedupeKey: sourceSmsKey,
                cardId: Value(card.id),
                cycleDate: Value(stmtStart),
                status: 'applied',
                smsDateMs: Value(smsTime.millisecondsSinceEpoch),
                updatedAt: Value(DateTime.now()),
              ),
              mode: InsertMode.insertOrReplace,
            );
      }
      await _project(id);
      return true;
    });
    if (!saved) return false;
    final isNowPaid = (await getCardById(id))?.isPaidThisCycle == true;

    if (isNowPaid) {
      await _notifications.cancelCard(card.id);
    } else {
      final updated = await (_db.select(
        _db.creditCards,
      )..where((t) => t.id.equals(card.id))).getSingle();
      await _notifications.scheduleCard(updated, enabled: remindersEnabled);
    }
    return true;
  }

  Future<StatementEntry?> getStatementById(int statementId) {
    return (_db.select(
      _db.statements,
    )..where((t) => t.id.equals(statementId))).getSingleOrNull();
  }

  /// Deletes a statement and its linked `statement_transactions` (plus
  /// PDF-only `card_transactions` so deleted rows never leak back into
  /// Unbilled). If the deleted statement owned the card's active cycle, either
  /// restores from a non-expired current-cycle statement or cleanly resets the
  /// card back to its `(statementDay, dueDay)` schedule with `totalDue = 0`.
  Future<({DeleteStatementOutcome outcome, String? restoredBillingMonth})>
  deleteStatement(int statementId, {bool remindersEnabled = true}) async {
    CreditCardEntry? updatedCard;
    DeleteStatementOutcome outcome = DeleteStatementOutcome.archivedDeleted;
    String? restoredMonth;

    await _db.transaction(() async {
      final stmt = await (_db.select(
        _db.statements,
      )..where((t) => t.id.equals(statementId))).getSingleOrNull();
      if (stmt == null) return;

      final card = await (_db.select(
        _db.creditCards,
      )..where((t) => t.id.equals(stmt.cardId))).getSingleOrNull();

      // Remove linked statement line items & PDF-sourced unified rows so old
      // charges never spill into Unbilled Spends.
      await (_db.delete(
        _db.statementTransactions,
      )..where((t) => t.statementId.equals(statementId))).go();
      await (_db.delete(_db.cardTransactions)..where(
            (t) => t.statementId.equals(statementId) & t.source.equals('pdf'),
          ))
          .go();
      await (_db.delete(
        _db.statements,
      )..where((t) => t.id.equals(statementId))).go();

      if (card == null) return;

      final wasActiveBill =
          !stmt.archived &&
          card.billSource == 'pdf' &&
          card.activeStatementDate != null &&
          BillingCycleUtils.dayOnly(stmt.statementDate)
                  .difference(
                    BillingCycleUtils.dayOnly(card.activeStatementDate!),
                  )
                  .inDays
                  .abs() <=
              2;

      if (!wasActiveBill) return;

      final remaining =
          await (_db.select(_db.statements)
                ..where((t) => t.cardId.equals(card.id))
                ..orderBy([
                  (t) => OrderingTerm(
                    expression: t.statementDate,
                    mode: OrderingMode.desc,
                  ),
                  (t) =>
                      OrderingTerm(expression: t.id, mode: OrderingMode.desc),
                ]))
              .get();

      final today = BillingCycleUtils.dayOnly(DateTime.now());
      final schedule = BillingCycleUtils.compute(
        statementDay: card.statementDay,
        dueDay: card.dueDay,
        now: today,
      );
      final validPrev = remaining.where((s) {
        final date = BillingCycleUtils.dayOnly(s.statementDate);
        return !s.archived &&
            !date.isBefore(schedule.lastStatementDate) &&
            !date.isAfter(today) &&
            !s.dueDate.isBefore(today);
      }).firstOrNull;

      if (validPrev != null) {
        final prevStmtDay = BillingCycleUtils.dayOnly(validPrev.statementDate);
        final prevDueDay = BillingCycleUtils.dayOnly(validPrev.dueDate);
        final stillPaid =
            card.isPaidThisCycle &&
            card.lastPaidCycleDate != null &&
            prevStmtDay
                    .difference(
                      BillingCycleUtils.dayOnly(card.lastPaidCycleDate!),
                    )
                    .inDays
                    .abs() <=
                4;
        await (_db.update(
          _db.creditCards,
        )..where((t) => t.id.equals(card.id))).write(
          CreditCardsCompanion(
            totalDue: Value(validPrev.totalDue),
            minDue: Value(validPrev.minDue),
            statementDay: Value(validPrev.statementDate.day),
            dueDay: Value(validPrev.dueDate.day),
            activeStatementDate: Value(prevStmtDay),
            activeDueDate: Value(prevDueDay),
            billSource: const Value('pdf'),
            paidAmount: stillPaid
                ? const Value.absent()
                : Value(validPrev.totalDue > 0 ? 0.0 : card.paidAmount),
            isPaidThisCycle: stillPaid
                ? const Value.absent()
                : Value(validPrev.totalDue <= 0),
            lastPaidCycleDate: stillPaid
                ? Value(prevStmtDay)
                : (validPrev.totalDue <= 0
                      ? Value(prevStmtDay)
                      : const Value(null)),
            manualBillAnchorAt: Value(DateTime.now()),
          ),
        );
        outcome = DeleteStatementOutcome.activeRestoredFromPrevious;
        restoredMonth = validPrev.billingMonth;
      } else {
        await (_db.update(
          _db.creditCards,
        )..where((t) => t.id.equals(card.id))).write(
          CreditCardsCompanion(
            totalDue: const Value(0.0),
            minDue: const Value(0.0),
            paidAmount: const Value(0.0),
            isPaidThisCycle: const Value(false),
            lastPaidCycleDate: const Value(null),
            activeStatementDate: Value(schedule.lastStatementDate),
            activeDueDate: Value(schedule.activeCycleDueDate),
            billSource: const Value('none'),
            manualBillAnchorAt: Value(DateTime.now()),
          ),
        );
        outcome = DeleteStatementOutcome.activeResetToSchedule;
      }

      await (_db.delete(_db.cardBillingCycles)..where(
            (b) =>
                b.cardId.equals(card.id) &
                b.statementDate.equals(card.activeStatementDate!),
          ))
          .go();
      if (validPrev != null) {
        await _project(card.id, previous: card.activeStatementDate);
      }
      updatedCard = await getCardById(card.id);
    });

    if (updatedCard != null) {
      if (updatedCard!.totalDue <= 0 || updatedCard!.isPaidThisCycle) {
        await _notifications.cancelCard(updatedCard!.id);
      } else {
        await _notifications.scheduleCard(
          updatedCard!,
          enabled: remindersEnabled,
        );
      }
    }

    return (outcome: outcome, restoredBillingMonth: restoredMonth);
  }

  // --- Processed SMS Keys Ledger (Schema v7 -- SHA-256 hashes only) ---

  Future<Map<String, String>> getProcessedSmsKeyStatuses() async {
    final rows = await _db.select(_db.processedSmsKeys).get();
    return {for (final r in rows) r.dedupeKey: r.status};
  }

  Future<void> upsertProcessedSmsKey({
    required String dedupeKey,
    int? cardId,
    DateTime? cycleDate,
    required String status, // 'applied' | 'reverted' | 'dismissed'
    int smsDateMs = 0,
  }) {
    return _db
        .into(_db.processedSmsKeys)
        .insert(
          ProcessedSmsKeysCompanion.insert(
            dedupeKey: dedupeKey,
            cardId: Value(cardId),
            cycleDate: Value(cycleDate),
            status: status,
            smsDateMs: Value(smsDateMs),
            updatedAt: Value(DateTime.now()),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> _revertCyclePayments({
    required int cardId,
    required DateTime cycleDate,
  }) async {
    final targetDay = BillingCycleUtils.dayOnly(cycleDate);
    final cycleStart = targetDay.subtract(const Duration(days: 4));
    final cycleEnd = targetDay.add(const Duration(days: 4));
    final now = DateTime.now();

    final keyRows =
        await (_db.select(_db.processedSmsKeys)..where(
              (t) => t.cardId.equals(cardId) & t.status.equals('applied'),
            ))
            .get();
    for (final row in keyRows) {
      final matchesCycle =
          row.cycleDate == null ||
          (!BillingCycleUtils.dayOnly(row.cycleDate!).isBefore(cycleStart) &&
              !BillingCycleUtils.dayOnly(row.cycleDate!).isAfter(cycleEnd));
      if (matchesCycle) {
        await (_db.update(
          _db.processedSmsKeys,
        )..where((t) => t.id.equals(row.id))).write(
          ProcessedSmsKeysCompanion(
            status: const Value('reverted'),
            updatedAt: Value(now),
          ),
        );
      }
    }

    final rows =
        await (_db.select(_db.paymentHistory)..where(
              (p) =>
                  p.entityType.equals('card') &
                  p.entityId.equals(cardId) &
                  p.isReverted.not() &
                  (p.cycleAt.equals(targetDay) |
                      (p.cycleAt.isNull() &
                          p.paidAt.isBiggerOrEqualValue(targetDay))),
            ))
            .get();
    for (final h in rows) {
      await _reverseDebit(h);
      await (_db.update(_db.paymentHistory)..where((p) => p.id.equals(h.id)))
          .write(const PaymentHistoryCompanion(isReverted: Value(true)));
      if (h.sourceSmsKey?.isNotEmpty == true) {
        await upsertProcessedSmsKey(
          dedupeKey: h.sourceSmsKey!,
          cardId: cardId,
          cycleDate: targetDay,
          status: 'reverted',
          smsDateMs: h.paidAt.millisecondsSinceEpoch,
        );
      }
    }
  }

  /// Reverts/deletes a single card payment ledger row, recalculates
  /// `paidAmount` / `isPaidThisCycle`, advances `manualBillAnchorAt`, and
  /// marks any linked SMS key as `'reverted'`.
  Future<bool> revertCardPayment(
    int paymentHistoryId, {
    required bool remindersEnabled,
  }) async {
    CreditCardEntry? updatedCard;
    bool reverted = false;

    await _db.transaction(() async {
      final entry = await (_db.select(
        _db.paymentHistory,
      )..where((t) => t.id.equals(paymentHistoryId))).getSingleOrNull();
      if (entry == null || entry.entityType != 'card' || entry.isReverted) {
        return;
      }

      final card = await (_db.select(
        _db.creditCards,
      )..where((t) => t.id.equals(entry.entityId))).getSingleOrNull();

      await (_db.update(_db.paymentHistory)
            ..where((t) => t.id.equals(paymentHistoryId)))
          .write(const PaymentHistoryCompanion(isReverted: Value(true)));

      await _reverseDebit(entry);
      if (entry.sourceSmsKey != null && entry.sourceSmsKey!.isNotEmpty) {
        final cycleDay = card != null
            ? BillingCycleUtils.dayOnly(
                card.activeStatementDate ??
                    BillingCycleUtils.lastStatementDate(card.statementDay),
              )
            : BillingCycleUtils.dayOnly(entry.paidAt);
        await upsertProcessedSmsKey(
          dedupeKey: entry.sourceSmsKey!,
          cardId: entry.entityId,
          cycleDate: cycleDay,
          status: 'reverted',
          smsDateMs: entry.paidAt.millisecondsSinceEpoch,
        );
      }

      if (card == null) {
        reverted = true;
        return;
      }

      await (_db.update(
        _db.creditCards,
      )..where((c) => c.id.equals(card.id))).write(
        CreditCardsCompanion(manualBillAnchorAt: Value(DateTime.now())),
      );
      await _project(card.id);
      updatedCard = await (_db.select(
        _db.creditCards,
      )..where((t) => t.id.equals(card.id))).getSingleOrNull();
      reverted = true;
    });

    if (updatedCard != null) {
      if (updatedCard!.isPaidThisCycle) {
        await _notifications.cancelCard(updatedCard!.id);
      } else {
        await _notifications.scheduleCard(
          updatedCard!,
          enabled: remindersEnabled,
        );
      }
    }
    return reverted;
  }

  // --- Processed IMAP UIDs by account and mailbox generation (schema v8) ---

  Future<Set<int>> getProcessedImapUids({required String scopeHash}) async {
    final rows = await (_db.select(
      _db.processedImapUids,
    )..where((t) => t.scopeHash.equals(scopeHash))).get();
    return {for (final r in rows) r.uid};
  }

  Future<void> markImapUidProcessed({
    required String scopeHash,
    required int uid,
    required String status, // 'imported' | 'dismissed'
  }) {
    return _db
        .into(_db.processedImapUids)
        .insert(
          ProcessedImapUidsCompanion.insert(
            scopeHash: scopeHash,
            uid: uid,
            status: status,
            processedAt: Value(DateTime.now()),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  // --- SMS Sync Checkpoints (Schema v3 -- NEVER stores raw SMS bodies) ---

  Future<({int lastDateMs, int lastId})> getSmsCheckpoint() async {
    final rows =
        await (_db.select(_db.smsSyncCheckpoints)
              ..orderBy([
                (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
              ])
              ..limit(1))
            .get();
    if (rows.isEmpty) return (lastDateMs: 0, lastId: 0);
    return (lastDateMs: rows.first.lastSmsDateMs, lastId: rows.first.lastSmsId);
  }

  /// Monotonically advances the SMS checkpoint so relaunches never reset the
  /// scan window backward.
  Future<void> saveSmsCheckpoint({
    required int lastDateMs,
    required int lastId,
  }) async {
    await _db.transaction(() async {
      final current = await getSmsCheckpoint();
      final shouldAdvance =
          lastDateMs > current.lastDateMs ||
          (lastDateMs == current.lastDateMs && lastId > current.lastId);
      final targetDate = shouldAdvance ? lastDateMs : current.lastDateMs;
      final targetId = shouldAdvance ? lastId : current.lastId;
      await _db.delete(_db.smsSyncCheckpoints).go();
      await _db
          .into(_db.smsSyncCheckpoints)
          .insert(
            SmsSyncCheckpointsCompanion.insert(
              lastSmsDateMs: Value(targetDate),
              lastSmsId: Value(targetId),
              updatedAt: Value(DateTime.now()),
            ),
          );
    });
  }

  // --- Credit Cards ---

  Future<int> saveCard({
    int? id,
    required String bankName,
    required String cardName,
    required String network,
    required String last4,
    required double creditLimit,
    required int statementDay,
    required int dueDay,
    required double totalDue,
    required double minDue,
    required double paidAmount,
    required bool isPaidThisCycle,
    required String skinId,
    String? billPayVpa,
    String? preferredUpiPackage,
    bool newCycle = false,
    required bool remindersEnabled,
  }) async {
    final normalizedNetwork = CardNetwork.normalizeLabel(network);
    final cleanVpa = (billPayVpa != null && billPayVpa.trim().isNotEmpty)
        ? billPayVpa.trim()
        : null;
    final nowCycle = BillingCycleUtils.compute(
      statementDay: statementDay,
      dueDay: dueDay,
    );
    final cardId = await _db.transaction(() async {
      int cardId;
      if (id == null) {
        final count = await _db.select(_db.creditCards).get();
        final hasBill = totalDue > 0 || isPaidThisCycle;
        cardId = await _db
            .into(_db.creditCards)
            .insert(
              CreditCardsCompanion.insert(
                bankName: bankName.trim(),
                cardName: cardName.trim(),
                network: Value(normalizedNetwork),
                last4: last4.trim(),
                creditLimit: Value(creditLimit),
                statementDay: statementDay,
                dueDay: dueDay,
                totalDue: Value(totalDue),
                minDue: Value(minDue),
                paidAmount: Value(isPaidThisCycle ? totalDue : paidAmount),
                isPaidThisCycle: Value(isPaidThisCycle),
                activeStatementDate: hasBill
                    ? Value(nowCycle.lastStatementDate)
                    : const Value.absent(),
                activeDueDate: hasBill
                    ? Value(nowCycle.activeCycleDueDate)
                    : const Value.absent(),
                billSource: Value(hasBill ? 'manual' : 'none'),
                lastPaidCycleDate: isPaidThisCycle
                    ? Value(nowCycle.lastStatementDate)
                    : const Value.absent(),
                manualBillAnchorAt: hasBill
                    ? Value(DateTime.now())
                    : const Value.absent(),
                skinId: Value(skinId),
                sortOrder: Value(count.length),
                billPayVpa: Value(cleanVpa),
                preferredUpiPackage: Value(preferredUpiPackage),
                createdAt: Value(DateTime.now()),
              ),
            );
      } else {
        cardId = id;
        final existing = await (_db.select(
          _db.creditCards,
        )..where((t) => t.id.equals(id))).getSingle();
        final isPdfOwned = existing.billSource == 'pdf';
        final daysChanged =
            existing.statementDay != statementDay || existing.dueDay != dueDay;
        final totalDueChanged =
            Money.paise(existing.totalDue) != Money.paise(totalDue);
        final amountsChanged =
            totalDueChanged ||
            Money.paise(existing.minDue) != Money.paise(minDue);
        final advance =
            newCycle &&
            existing.activeStatementDate != null &&
            nowCycle.lastStatementDate.isAfter(existing.activeStatementDate!);
        if (newCycle && !advance) throw StateError('Check the statement day');
        final markedUnpaidManually =
            !advance && existing.isPaidThisCycle && !isPaidThisCycle;
        final recomputeCycleDates =
            advance ||
            (!isPdfOwned &&
                (daysChanged ||
                    existing.activeStatementDate == null ||
                    existing.activeDueDate == null ||
                    (existing.totalDue == 0 && amountsChanged)));
        final nextStmtDate = recomputeCycleDates
            ? nowCycle.lastStatementDate
            : existing.activeStatementDate;
        final nextDueDate = recomputeCycleDates
            ? nowCycle.activeCycleDueDate
            : existing.activeDueDate;
        // An explicit schedule correction moves the same bill, including bank
        // links. Only the separate new-cycle action starts a different ledger.
        if (!advance &&
            daysChanged &&
            !isPdfOwned &&
            existing.activeStatementDate != null &&
            nextStmtDate != null &&
            nextStmtDate != existing.activeStatementDate) {
          final oldDate = existing.activeStatementDate!;
          final oldRows =
              await (_db.select(_db.paymentHistory)..where(
                    (p) => p.entityId.equals(id) & p.entityType.equals('card'),
                  ))
                  .get();
          final ids = BillingCycleUtils.paymentsForCurrentCycle(
            existing,
            oldRows,
          ).map((p) => p.id).toList();
          if (ids.isNotEmpty) {
            await (_db.update(_db.paymentHistory)..where((p) => p.id.isIn(ids)))
                .write(PaymentHistoryCompanion(cycleAt: Value(nextStmtDate)));
          }
          await (_db.delete(_db.cardBillingCycles)..where(
                (b) => b.cardId.equals(id) & b.statementDate.equals(oldDate),
              ))
              .go();
        }
        final nextSource = amountsChanged || advance
            ? (totalDue > 0 ? 'manual' : 'none')
            : existing.billSource;
        final shouldAdvanceAnchor =
            advance ||
            amountsChanged ||
            daysChanged ||
            markedUnpaidManually ||
            Money.paise(paidAmount) != Money.paise(existing.paidAmount);

        await _db.transaction(() async {
          await (_db.update(
            _db.creditCards,
          )..where((t) => t.id.equals(id))).write(
            CreditCardsCompanion(
              bankName: Value(bankName.trim()),
              cardName: Value(cardName.trim()),
              network: Value(normalizedNetwork),
              last4: Value(last4.trim()),
              creditLimit: Value(creditLimit),
              statementDay: Value(statementDay),
              dueDay: Value(dueDay),
              totalDue: Value(totalDue),
              minDue: Value(minDue),
              paidAmount: Value(
                isPaidThisCycle
                    ? totalDue
                    : (markedUnpaidManually ? 0.0 : paidAmount),
              ),
              isPaidThisCycle: Value(isPaidThisCycle),
              activeStatementDate: Value(nextStmtDate),
              activeDueDate: Value(nextDueDate),
              billSource: Value(nextSource),
              lastPaidCycleDate: isPaidThisCycle
                  ? Value(nextStmtDate ?? nowCycle.lastStatementDate)
                  : (existing.isPaidThisCycle
                        ? const Value(null)
                        : const Value.absent()),
              manualBillAnchorAt: shouldAdvanceAnchor
                  ? Value(DateTime.now())
                  : const Value.absent(),
              skinId: Value(skinId),
              billPayVpa: Value(cleanVpa),
              preferredUpiPackage: preferredUpiPackage != null
                  ? Value(preferredUpiPackage)
                  : const Value.absent(),
            ),
          );
          if (markedUnpaidManually ||
              (!advance &&
                  !isPaidThisCycle &&
                  Money.paise(existing.paidAmount) !=
                      Money.paise(paidAmount))) {
            await _revertCyclePayments(
              cardId: id,
              cycleDate: nextStmtDate ?? nowCycle.lastStatementDate,
            );
          }
        });
      }
      final saved = (await getCardById(cardId))!;
      final payments =
          await (_db.select(_db.paymentHistory)..where(
                (p) => p.entityType.equals('card') & p.entityId.equals(cardId),
              ))
              .get();
      final logged = BillingCycleUtils.paymentsForCurrentCycle(
        saved,
        payments,
      ).fold<int>(0, (s, p) => s + Money.paise(p.amount));
      final adjustment = Money.paise(saved.paidAmount) - logged;
      if (adjustment > 0) {
        await _db
            .into(_db.paymentHistory)
            .insert(
              PaymentHistoryCompanion.insert(
                entityType: 'card',
                entityId: cardId,
                amount: adjustment / 100,
                cycleAt: Value(
                  saved.activeStatementDate ?? nowCycle.lastStatementDate,
                ),
                note: const Value('Manual payment balance'),
              ),
            );
      }
      if (saved.activeStatementDate != null || saved.totalDue > 0) {
        await _project(cardId);
      }
      return cardId;
    });
    final entry = await (_db.select(
      _db.creditCards,
    )..where((t) => t.id.equals(cardId))).getSingle();
    await _notifications.scheduleCard(entry, enabled: remindersEnabled);
    return cardId;
  }

  Future<void> toggleCardPaid(
    CreditCardEntry card, {
    required bool markPaid,
    required bool remindersEnabled,
    String note = 'Marked paid in Folio',
  }) async {
    if (markPaid) {
      await recordPayment(
        card,
        amount: Money.remaining(card.totalDue, card.paidAmount),
        note: note,
        remindersEnabled: remindersEnabled,
      );
      return;
    }
    await _db.transaction(() async {
      final current = await getCardById(card.id);
      if (current == null ||
          card.activeStatementDate != current.activeStatementDate) {
        return;
      }
      await _revertCyclePayments(
        cardId: card.id,
        cycleDate:
            card.activeStatementDate ??
            BillingCycleUtils.lastStatementDate(card.statementDay),
      );
      await (_db.update(
        _db.creditCards,
      )..where((c) => c.id.equals(card.id))).write(
        CreditCardsCompanion(manualBillAnchorAt: Value(DateTime.now())),
      );
      await _project(card.id);
    });
    final updated = await getCardById(card.id);
    if (updated != null) {
      await _notifications.scheduleCard(updated, enabled: remindersEnabled);
    }
  }

  Future<void> recordCardPartialPayment(
    CreditCardEntry card, {
    required double amount,
    required bool remindersEnabled,
    String note = 'Partial payment',
  }) async {
    await recordPayment(
      card,
      amount: amount,
      remindersEnabled: remindersEnabled,
      note: note,
    );
  }

  Future<bool> recordPayment(
    CreditCardEntry card, {
    required double amount,
    required bool remindersEnabled,
    int? bankId,
    int? existingDebitId,
    DateTime? paidAt,
    String note = '',
  }) async {
    final date = paidAt ?? DateTime.now();
    final updated = await _db.transaction(() async {
      final live = await getCardById(card.id);
      if (live == null ||
          live.activeStatementDate != card.activeStatementDate ||
          live.paidAmount != card.paidAmount ||
          live.totalDue != card.totalDue ||
          !amount.isFinite ||
          Money.paise(amount) <= 0 ||
          Money.paise(amount) >
              Money.paise(live.totalDue) - Money.paise(live.paidAmount)) {
        return null;
      }
      final cycle =
          live.activeStatementDate ??
          BillingCycleUtils.lastStatementDate(live.statementDay);
      if (paidAt != null &&
          (date.isBefore(BillingCycleUtils.dayOnly(cycle)) ||
              date.isAfter(DateTime.now()))) {
        return null;
      }
      if (existingDebitId != null) {
        final linked = await (_db.select(
          _db.bankTransactions,
        )..where((t) => t.id.equals(existingDebitId))).getSingleOrNull();
        if (linked == null ||
            linked.accountId != bankId ||
            linked.direction != 'debit' ||
            Money.paise(linked.amount) != Money.paise(amount) ||
            linked.txDate.isBefore(cycle) ||
            await (_db.select(_db.paymentHistory)..where(
                      (p) =>
                          p.bankTxId.equals(existingDebitId) &
                          p.isReverted.not(),
                    ))
                    .getSingleOrNull() !=
                null) {
          return null;
        }
      }
      final debit =
          existingDebitId ??
          (bankId == null
              ? null
              : await recordManualBankTransaction(
                  accountId: bankId,
                  amount: amount,
                  direction: 'debit',
                  counterparty: '${live.bankName} \u2022\u2022 ${live.last4}',
                  paymentMode: 'Card payment',
                  txDate: date,
                ));
      await _db
          .into(_db.paymentHistory)
          .insert(
            PaymentHistoryCompanion.insert(
              entityType: 'card',
              entityId: live.id,
              amount: Money.exact(amount),
              paidAt: Value(date),
              cycleAt: Value(cycle),
              bankTxId: Value(debit),
              ownsDebit: Value(debit != null && existingDebitId == null),
              note: Value(note.trim().isEmpty ? 'Manual payment' : note.trim()),
            ),
          );
      await _project(live.id);
      return getCardById(live.id);
    });
    if (updated == null) return false;
    if (updated.isPaidThisCycle) {
      await _notifications.cancelCard(updated.id);
    } else {
      await _notifications.scheduleCard(updated, enabled: remindersEnabled);
    }
    return true;
  }

  Future<void> _linkReference(String digest, int paise) async {
    if (paise <= 0) return;
    final banks =
        await (_db.select(_db.bankTransactions)..where(
              (t) => t.referenceId.equals(digest) & t.amount.equals(paise),
            ))
            .get();
    final debits = banks.where((b) => b.direction == 'debit').toList();
    if (debits.length != 1) return;
    final debit = debits.single;
    final credits = banks
        .where((b) => b.direction == 'credit' && b.accountId != debit.accountId)
        .toList();
    final receipts =
        await (_db.select(_db.paymentHistory)..where(
              (p) =>
                  p.referenceHash.equals(digest) &
                  p.entityType.equals('card') &
                  p.amount.equals(paise) &
                  p.isReverted.not(),
            ))
            .get();
    if (receipts.length + credits.length != 1 || debit.transferTag != null) {
      return;
    }
    if (credits.isNotEmpty) {
      final credit = credits.single;
      if (credit.transferTag != null ||
          credit.txDate.difference(debit.txDate).inHours.abs() > 48) {
        return;
      }
      for (final id in [credit.id, debit.id]) {
        await tagBankTransactionTransfer(id, 'Transfer');
      }
      return;
    }
    final receipt = receipts.single;
    if (receipt.bankTxId != null ||
        receipt.cycleAt == null ||
        debit.txDate.isBefore(receipt.cycleAt!) ||
        debit.txDate.difference(receipt.paidAt).inHours.abs() > 48) {
      return;
    }
    final card = await getCardById(receipt.entityId);
    if (card == null ||
        card.fundingBankId != null && card.fundingBankId != debit.accountId) {
      return;
    }
    await (_db.update(
      _db.paymentHistory,
    )..where((p) => p.id.equals(receipt.id))).write(
      PaymentHistoryCompanion(
        bankTxId: Value(debit.id),
        ownsDebit: const Value(false),
      ),
    );
    await tagBankTransactionTransfer(debit.id, 'CC Bill Settlement');
  }

  Future<bool> confirmEmiAlert({
    bool explicitReview = false,
    required String lender,
    BankTransactionEntry? linkedDebit,
    String? sourceKey,
    required String? tail,
    required double amount,
    required DateTime at,
    required bool reminders,
  }) async {
    final now = DateTime.now();
    if (explicitReview &&
        linkedDebit != null &&
        sourceKey != null &&
        (Money.month(linkedDebit.txDate) != Money.month(at) ||
            Money.month(at) != Money.month(now))) {
      return _previousInstalment(
        lender,
        linkedDebit,
        tail,
        amount,
        at,
        sourceKey,
        reminders,
      );
    }
    if (at.isAfter(now) ||
        Money.month(at) != Money.month(now) ||
        tail?.length != 4) {
      return false;
    }
    final candidates = await (_db.select(
      _db.loans,
    )..where((l) => l.emiAmount.equals(Money.paise(amount)))).get();
    final matches = <LoanEntry>[];
    for (final loan in candidates) {
      if (loan.linkedBankAccountId == null || loan.paidEmis >= loan.totalEmis) {
        continue;
      }
      final bank =
          await (_db.select(_db.bankAccounts)
                ..where((b) => b.id.equals(loan.linkedBankAccountId!)))
              .getSingleOrNull();
      if (bank != null &&
          (linkedDebit == null || linkedDebit.accountId == bank.id) &&
          !(loan.isPaidThisMonth &&
              (loan.paidMonth == null || loan.paidMonth == Money.month(now))) &&
          bank.last4 == tail &&
          BankBalanceEngine.banksCompatible(loan.lenderName, lender) &&
          BillingCycleUtils.clampDay(
                now.year,
                now.month,
                loan.emiDay,
              ).difference(at).inDays.abs() <=
              5) {
        matches.add(loan);
      }
    }
    if (matches.length != 1) return false;
    await toggleLoanPaid(
      matches.single,
      linkedDebit: linkedDebit,
      sourceKey: sourceKey,
      markPaid: true,
      remindersEnabled: reminders,
    );
    return true;
  }

  Future<bool> _previousInstalment(String lender,BankTransactionEntry debit,String? tail,
      double amount,DateTime receipt,String key,bool reminders) async {
    final now=DateTime.now();
    if (receipt.isAfter(now) ||
        debit.txDate.isAfter(now) ||
        tail?.length != 4 ||
        debit.referenceId == null ||
        debit.direction != 'debit' ||
        debit.source != 'sms' ||
        Money.paise(debit.amount) != Money.paise(amount) ||
        debit.txDate.difference(receipt).abs() > const Duration(hours: 48)) {
      return false;
    }
    final bank=await (_db.select(_db.bankAccounts)..where((b)=>b.id.equals(debit.accountId))).getSingle();
    if(bank.last4!=tail)return false;
    final loans=await (_db.select(_db.loans)..where((l)=>
      l.linkedBankAccountId.equals(bank.id) & l.emiAmount.equals(Money.paise(amount)))).get();
    final choices=<(LoanEntry,DateTime)>[];
    for(final l in loans){
      if(l.paidEmis>=l.totalEmis||!BankBalanceEngine.banksCompatible(l.lenderName,lender))continue;
      for(final i in [-1,0,1]){
        final m=DateTime(debit.txDate.year,debit.txDate.month+i);
        final d=BillingCycleUtils.clampDay(m.year,m.month,l.emiDay);
        if (l.firstTrackedMonth == null ||
            Money.month(d) < Money.month(l.firstTrackedMonth!) ||
            Money.month(d) > Money.month(now) ||
            l.paidMonth == Money.month(d) ||
            (l.isPaidThisMonth &&
                l.paidMonth == null &&
                Money.month(d) == Money.month(now))) {
          continue;
        }
        final paidDay=DateTime(debit.txDate.year,debit.txDate.month,debit.txDate.day);
        if(d.difference(paidDay).inDays.abs()<=5)choices.add((l,m));
      }
    }
    if(choices.length!=1)return false;
    final (loan,cycle)=choices.single;
    final history=await (_db.select(_db.paymentHistory)..where((p)=>
      p.entityType.equals('loan') & p.entityId.equals(loan.id) &
      p.cycleAt.equals(cycle) & p.isReverted.not())).get();
    if(history.isNotEmpty)return false;
    await payInstalment(loan,cycle,Money.paise(amount),reminders:reminders,linked:debit,key:key);
    return true;
  }

  Future<void> _reverseDebit(PaymentHistoryEntry row) async {
    if (row.bankTxId != null && row.ownsDebit == false) {
      await (_db.update(_db.bankTransactions)..where(
            (b) =>
                b.id.equals(row.bankTxId!) &
                b.transferTag.equals('CC Bill Settlement'),
          ))
          .write(const BankTransactionsCompanion(transferTag: Value(null)));
      await (_db.update(_db.paymentHistory)..where((p) => p.id.equals(row.id)))
          .write(const PaymentHistoryCompanion(bankTxId: Value(null)));
      return;
    }
    if (row.bankTxId == null || row.ownsDebit == false) return;
    final debit = await (_db.select(
      _db.bankTransactions,
    )..where((t) => t.id.equals(row.bankTxId!))).getSingleOrNull();
    if (debit == null) return;
    await recordManualBankTransaction(
      accountId: debit.accountId,
      amount: debit.amount,
      direction: 'credit',
      paymentMode: 'Reversal',
      counterparty: 'Undo \u00B7 ${debit.counterparty}',
    );
  }

  /// Confirms whether a pending newer billing cycle supersedes (includes) an
  /// unpaid earlier cycle or represents a separate charge, preserving both
  /// cycles in history and recomputing card state atomically.
  Future<void> reconcileCarryForward({
    required int cardId,
    required DateTime newStatementDate,
    required bool includesPrior,
    required bool remindersEnabled,
  }) async {
    await _db.transaction(() async {
      final card = await getCardById(cardId);
      if (card == null) throw StateError('Card not found');
      final nextDay = BillingCycleUtils.dayOnly(newStatementDate);
      final incoming = await (_db.select(_db.cardBillingCycles)
            ..where(
              (b) => b.cardId.equals(cardId) & b.statementDate.equals(nextDay),
            ))
          .getSingleOrNull();
      if (incoming == null) throw StateError('Pending cycle not found');
      final priorDay = card.activeStatementDate != null
          ? BillingCycleUtils.dayOnly(card.activeStatementDate!)
          : null;
      if (priorDay != null && includesPrior) {
        await _db.into(_db.standardRecords).insertOnConflictUpdate(
          StandardRecordsCompanion.insert(
            kind: 'replaces4',
            token: '$cardId|${nextDay.millisecondsSinceEpoch}',
            owner: Value('$cardId'),
            at: nextDay,
            paise: Value(incoming.billedPaise),
            payload: Value(
              jsonEncode({'replaces': priorDay.millisecondsSinceEpoch}),
            ),
          ),
        );
      }
      await (_db.update(_db.cardBillingCycles)
            ..where(
              (b) => b.cardId.equals(cardId) & b.statementDate.equals(nextDay),
            ))
          .write(const CardBillingCyclesCompanion(needsReview: Value(false)));
      await (_db.update(_db.creditCards)..where((c) => c.id.equals(cardId)))
          .write(
        CreditCardsCompanion(
          totalDue: Value(incoming.billedPaise / 100),
          minDue: Value(incoming.minimumPaise / 100),
          activeStatementDate: Value(nextDay),
          activeDueDate: Value(incoming.dueDate),
          billSource: Value(incoming.source),
          paidAmount: const Value(0.0),
          isPaidThisCycle: Value(incoming.billedPaise <= 0),
          lastPaidCycleDate:
              incoming.billedPaise <= 0 ? Value(nextDay) : const Value(null),
        ),
      );
      await _project(cardId);
    });
    final updated = await getCardById(cardId);
    if (updated != null) {
      await _notifications.scheduleCard(updated, enabled: remindersEnabled);
    }
  }

  /// Idempotently applies a verified full or partial reversal against a
  /// confirmed card payment. Replaying the same [reversalKey] is a no-op.
  /// Never reverses more than the remaining confirmed amount on that payment.
  Future<bool> applyConfirmedReversal({
    required int paymentHistoryId,
    required int reversalPaise,
    required String reversalKey,
    required DateTime reversedAt,
    required bool remindersEnabled,
  }) async {
    if (reversalPaise <= 0 || reversalKey.trim().isEmpty) {
      throw const FormatException('Invalid reversal');
    }
    CreditCardEntry? updatedCard;
    var applied = false;
    await _db.transaction(() async {
      final seen = await (_db.select(_db.standardRecords)
            ..where(
              (r) => r.kind.equals('reversal4') & r.token.equals(reversalKey),
            ))
          .getSingleOrNull();
      if (seen != null) return;
      final entry = await (_db.select(_db.paymentHistory)
            ..where((t) => t.id.equals(paymentHistoryId)))
          .getSingleOrNull();
      if (entry == null || entry.entityType != 'card' || entry.isReverted) {
        return;
      }
      final remainingPaise = Money.paise(entry.amount);
      if (reversalPaise > remainingPaise) {
        throw StateError('Reversal exceeds confirmed payment amount');
      }
      await _db.into(_db.standardRecords).insert(
        StandardRecordsCompanion.insert(
          kind: 'reversal4',
          token: reversalKey,
          owner: Value('$paymentHistoryId'),
          at: reversedAt,
          paise: Value(reversalPaise),
          payload: Value(
            jsonEncode({'paymentId': paymentHistoryId, 'cardId': entry.entityId}),
          ),
        ),
      );
      final remainingPaymentPaise = remainingPaise - reversalPaise;
      if (remainingPaymentPaise == 0) {
        await _reverseDebit(entry);
        await (_db.update(_db.paymentHistory)
              ..where((t) => t.id.equals(paymentHistoryId)))
            .write(const PaymentHistoryCompanion(isReverted: Value(true)));
        if (entry.sourceSmsKey != null && entry.sourceSmsKey!.isNotEmpty) {
          final card = await getCardById(entry.entityId);
          await upsertProcessedSmsKey(
            dedupeKey: entry.sourceSmsKey!,
            cardId: entry.entityId,
            cycleDate: card?.activeStatementDate ?? entry.paidAt,
            status: 'reverted',
            smsDateMs: reversedAt.millisecondsSinceEpoch,
          );
        }
      } else {
        await (_db.update(_db.paymentHistory)
              ..where((t) => t.id.equals(paymentHistoryId)))
            .write(
          PaymentHistoryCompanion(amount: Value(remainingPaymentPaise / 100)),
        );
      }
      await _project(entry.entityId);
      updatedCard = await getCardById(entry.entityId);
      applied = true;
    });
    if (applied && updatedCard != null) {
      if (updatedCard!.isPaidThisCycle) {
        await _notifications.cancelCard(updatedCard!.id);
      } else {
        await _notifications.scheduleCard(
          updatedCard!,
          enabled: remindersEnabled,
        );
      }
    }
    return applied;
  }

  /// Merges a confirmed SMS/PDF duplicate card transaction pair atomically,
  /// preserving user category on [keepId] and recording undo metadata.
  Future<String> mergeDuplicateCardTransactions({
    required int keepId,
    required int duplicateId,
  }) async {
    if (keepId == duplicateId) throw ArgumentError('Cannot merge same row');
    return _db.transaction(() async {
      final keep = await (_db.select(_db.cardTransactions)
            ..where((t) => t.id.equals(keepId)))
          .getSingle();
      final dup = await (_db.select(_db.cardTransactions)
            ..where((t) => t.id.equals(duplicateId)))
          .getSingle();
      if (keep.cardId != dup.cardId ||
          keep.isCredit != dup.isCredit ||
          Money.paise(keep.amount) != Money.paise(dup.amount)) {
        throw StateError('Transactions do not match');
      }
      final keptCategory =
          keep.category != 'Other' ? keep.category : dup.category;
      final stmtLinks = await (_db.select(_db.statementTransactions)
            ..where((s) => s.ledgerId.equals(duplicateId)))
          .get();
      final token = 'merge_${DateTime.now().microsecondsSinceEpoch}';
      await _db.into(_db.standardRecords).insert(
        StandardRecordsCompanion.insert(
          kind: 'mergeUndo4',
          token: token,
          owner: Value('${keep.cardId}'),
          at: DateTime.now(),
          paise: Value(Money.paise(dup.amount)),
          payload: Value(jsonEncode({
            'keepId': keepId,
            'keepPrevCat': keep.category,
            'keepPrevStmt': keep.statementId,
            'dup': dup.toJson(),
            'stmtTxIds': stmtLinks.map((s) => s.id).toList(),
          })),
        ),
      );
      await (_db.update(_db.statementTransactions)
            ..where((s) => s.ledgerId.equals(duplicateId)))
          .write(
        StatementTransactionsCompanion(
          ledgerId: Value(keepId),
          category: Value(keptCategory),
        ),
      );
      await (_db.update(_db.cardTransactions)..where((t) => t.id.equals(keepId)))
          .write(
        CardTransactionsCompanion(
          category: Value(keptCategory),
          statementId: Value(keep.statementId ?? dup.statementId),
        ),
      );
      await (_db.delete(_db.cardTransactions)
            ..where((t) => t.id.equals(duplicateId)))
          .go();
      return token;
    });
  }

  Future<bool> undoMergeCardTransaction(String token) async {
    return _db.transaction(() async {
      final rec = await (_db.select(_db.standardRecords)
            ..where((r) => r.kind.equals('mergeUndo4') & r.token.equals(token)))
          .getSingleOrNull();
      if (rec == null) return false;
      final data = Map<String, dynamic>.from(jsonDecode(rec.payload) as Map);
      final dupRow = CardTransactionEntry.fromJson(
        Map<String, dynamic>.from(data['dup'] as Map),
      );
      final keepId = data['keepId'] as int;
      await _db.into(_db.cardTransactions).insert(dupRow);
      await (_db.update(_db.cardTransactions)..where((t) => t.id.equals(keepId)))
          .write(
        CardTransactionsCompanion(
          category: Value(data['keepPrevCat'] as String),
          statementId: Value(data['keepPrevStmt'] as int?),
        ),
      );
      final stmtIds = (data['stmtTxIds'] as List).cast<int>();
      if (stmtIds.isNotEmpty) {
        await (_db.update(_db.statementTransactions)
              ..where((s) => s.id.isIn(stmtIds)))
            .write(StatementTransactionsCompanion(ledgerId: Value(dupRow.id)));
      }
      await (_db.delete(_db.standardRecords)
            ..where((r) => r.kind.equals('mergeUndo4') & r.token.equals(token)))
          .go();
      return true;
    });
  }

  Future<void> deleteCard(int cardId) async {
    await _db.transaction(() async {
      await (_db.delete(_db.paymentHistory)..where(
            (t) => t.entityType.equals('card') & t.entityId.equals(cardId),
          ))
          .go();
      await (_db.delete(
        _db.creditCards,
      )..where((t) => t.id.equals(cardId))).go();
    });
    await _notifications.cancelCard(cardId);
  }

  // --- Loans / EMIs ---

  Future<int> saveLoan({
    int? id,
    required String lenderName,
    required String loanName,
    required String loanType,
    required double emiAmount,
    required int emiDay,
    required int totalEmis,
    required int paidEmis,
    required int? linkedBankAccountId,
    required bool isPaidThisMonth,
    required String skinId,
    required bool remindersEnabled,
  }) async {
    int loanId;
    if (id == null) {
      loanId = await _db
          .into(_db.loans)
          .insert(
            LoansCompanion.insert(
              firstTrackedMonth: Value(DateTime.now()),
              lenderName: lenderName.trim(),
              loanName: loanName.trim(),
              loanType: Value(loanType),
              emiAmount: Value(emiAmount),
              emiDay: emiDay,
              totalEmis: totalEmis,
              paidEmis: Value(paidEmis.clamp(0, totalEmis)),
              linkedBankAccountId: Value(linkedBankAccountId),
              isPaidThisMonth: Value(isPaidThisMonth),
              paidMonth: Value(
                isPaidThisMonth ? Money.month(DateTime.now()) : null,
              ),
              skinId: Value(skinId),
              createdAt: Value(DateTime.now()),
            ),
          );
    } else {
      loanId = id;
      await (_db.update(_db.loans)..where((t) => t.id.equals(id))).write(
        LoansCompanion(
          lenderName: Value(lenderName.trim()),
          loanName: Value(loanName.trim()),
          loanType: Value(loanType),
          emiAmount: Value(emiAmount),
          emiDay: Value(emiDay),
          totalEmis: Value(totalEmis),
          paidEmis: Value(paidEmis.clamp(0, totalEmis)),
          linkedBankAccountId: Value(linkedBankAccountId),
          isPaidThisMonth: Value(isPaidThisMonth),
          paidMonth: Value(
            isPaidThisMonth ? Money.month(DateTime.now()) : null,
          ),
          skinId: Value(skinId),
        ),
      );
    }
    final entry = await (_db.select(
      _db.loans,
    )..where((t) => t.id.equals(loanId))).getSingle();
    await _notifications.scheduleLoan(entry, enabled: remindersEnabled);
    return loanId;
  }

  Future<void> payInstalment(
    LoanEntry loan,
    DateTime scheduled,
    int paise, {
    required bool reminders,
    BankTransactionEntry? linked,
    String? key,
  }) async {
    final cycle = DateTime(scheduled.year, scheduled.month);
    await _db.transaction(() async {
      final live = await (_db.select(
        _db.loans,
      )..where((l) => l.id.equals(loan.id))).getSingle();
      final history =
          await (_db.select(_db.paymentHistory)..where(
                (p) =>
                    p.entityType.equals('loan') &
                    p.entityId.equals(loan.id) &
                    p.cycleAt.equals(cycle) &
                    p.isReverted.not(),
              ))
              .get();
      final left =
          Money.paise(live.emiAmount) -
          history.fold<int>(0, (s, h) => s + Money.paise(h.amount));
      if (paise <= 0 ||
          paise > left ||
          live.paidEmis >= live.totalEmis ||
          live.paidMonth == Money.month(cycle)) {
        throw StateError('Review this instalment');
      }
      await _db
          .into(_db.paymentHistory)
          .insert(
            PaymentHistoryCompanion.insert(
              entityType: 'loan',
              entityId: loan.id,
              cycleAt: Value(cycle),
              amount: paise / 100,
              paidAt: Value(linked?.txDate??DateTime.now()),
              bankTxId:Value(linked?.id),ownsDebit:const Value(false),
              sourceSmsKey:Value(key),referenceHash:Value(linked?.referenceId),
              note: const Value('Recorded instalment'),
            ),
          );
      if (left == paise) {
        final current = Money.month(cycle) == Money.month(DateTime.now());
        await (_db.update(_db.loans)..where((l) => l.id.equals(live.id))).write(
          LoansCompanion(
            paidEmis: Value(live.paidEmis + 1),
            paidMonth: current
                ? Value(Money.month(cycle))
                : const Value.absent(),
            isPaidThisMonth: current ? const Value(true) : const Value.absent(),
          ),
        );
      }
    });
    final updated = await (_db.select(
      _db.loans,
    )..where((l) => l.id.equals(loan.id))).getSingle();
    await _notifications.scheduleLoan(updated, enabled: reminders);
  }

  Future<void> toggleLoanPaid(
    LoanEntry loan, {
    BankTransactionEntry? linkedDebit,
    String? sourceKey,
    bool deduct = false,
    required bool markPaid,
    required bool remindersEnabled,
  }) async {
    final now = DateTime.now(), month = Money.month(DateTime.now());
    final cycle = DateTime(now.year, now.month);
    await _db.transaction(() async {
      final current = await (_db.select(
        _db.loans,
      )..where((l) => l.id.equals(loan.id))).getSingle();
      final paid =
          current.isPaidThisMonth &&
          (current.paidMonth == null || current.paidMonth == month);
      if (paid == markPaid ||
          (markPaid && current.paidEmis >= current.totalEmis)) {
        return;
      }
      final count = (current.paidEmis + (markPaid ? 1 : -1)).clamp(
        0,
        current.totalEmis,
      );
      if (markPaid) {
        final debit = deduct && current.linkedBankAccountId != null
            ? await recordManualBankTransaction(
                accountId: current.linkedBankAccountId!,
                direction: 'debit',
                amount: current.emiAmount,
                counterparty: current.lenderName,
                paymentMode: 'EMI',
              )
            : null;
        await _db
            .into(_db.paymentHistory)
            .insert(
              PaymentHistoryCompanion.insert(
                entityType: 'loan',
                entityId: loan.id,
                amount: Money.exact(current.emiAmount),
                cycleAt: Value(cycle),
                paidAt: Value(linkedDebit?.txDate ?? now),
                bankTxId: Value(linkedDebit?.id ?? debit),
                ownsDebit: Value(debit != null),
                referenceHash: Value(linkedDebit?.referenceId),
                sourceSmsKey: Value(sourceKey),
                note: Value('EMI #$count paid'),
              ),
            );
      } else {
        final rows =
            await (_db.select(_db.paymentHistory)..where(
                  (p) =>
                      p.entityType.equals('loan') &
                      p.entityId.equals(loan.id) &
                      p.isReverted.not() &
                      (p.cycleAt.equals(cycle) |
                          (p.cycleAt.isNull() &
                              p.paidAt.isBiggerOrEqualValue(cycle))),
                ))
                .get();
        for (final row in rows) {
          await _reverseDebit(row);
          await (_db.update(_db.paymentHistory)
                ..where((p) => p.id.equals(row.id)))
              .write(const PaymentHistoryCompanion(isReverted: Value(true)));
        }
      }
      await (_db.update(_db.loans)..where((l) => l.id.equals(loan.id))).write(
        LoansCompanion(
          paidEmis: Value(count),
          isPaidThisMonth: Value(markPaid),
          paidMonth: Value(markPaid ? month : null),
        ),
      );
    });
    {
      final updated = await (_db.select(
        _db.loans,
      )..where((t) => t.id.equals(loan.id))).getSingle();
      await _notifications.scheduleLoan(updated, enabled: remindersEnabled);
    }
  }

  Future<void> deleteLoan(int loanId) async {
    await _db.transaction(() async {
      await (_db.delete(_db.paymentHistory)..where(
            (t) => t.entityType.equals('loan') & t.entityId.equals(loanId),
          ))
          .go();
      await (_db.delete(_db.loans)..where((t) => t.id.equals(loanId))).go();
    });
    await _notifications.cancelLoan(loanId);
  }

  // --- Bank Accounts & Snapshot/Delta Ledger (Schema v6) ---

  Future<int> saveBankAccount({
    int? id,
    required String bankName,
    required String accountNickname,
    required String accountType,
    required String last4,
    required double currentBalance,
    double? originalBalance,
    bool balanceKnown = true,
    required String skinId,
  }) async {
    final now = DateTime.now();
    if (id == null) {
      return _db
          .into(_db.bankAccounts)
          .insert(
            BankAccountsCompanion.insert(
              bankName: bankName.trim(),
              accountNickname: accountNickname.trim(),
              accountType: Value(accountType),
              last4: last4.trim(),
              currentBalance: Value(currentBalance),
              balanceKnown: Value(balanceKnown),
              balanceUpdatedAt: Value(
                balanceKnown ? now : DateTime.fromMillisecondsSinceEpoch(0),
              ),
              lastBalanceSource: const Value('manual'),
              skinId: Value(skinId),
              updatedAt: Value(now),
            ),
          );
    }
    return _db.transaction(() async {
      final existing = await (_db.select(
        _db.bankAccounts,
      )..where((t) => t.id.equals(id))).getSingle();
      if (balanceKnown &&
          (existing.balanceKnown == false ||
              Money.paise(existing.currentBalance) !=
                  Money.paise(currentBalance)) &&
          (originalBalance == null ||
              Money.paise(originalBalance) != Money.paise(currentBalance) ||
              existing.balanceKnown == false)) {
        if (originalBalance != null &&
            Money.paise(originalBalance) !=
                Money.paise(existing.currentBalance)) {
          throw StateError('Balance changed. Reopen to reconcile.');
        }
        await updateBankBalance(id, currentBalance);
      }
      await (_db.update(_db.bankAccounts)..where((t) => t.id.equals(id))).write(
        BankAccountsCompanion(
          bankName: Value(bankName.trim()),
          accountNickname: Value(accountNickname.trim()),
          accountType: Value(accountType),
          last4: Value(last4.trim()),

          skinId: Value(skinId),
          updatedAt: Value(now),
        ),
      );
      return id;
    });
  }

  /// Sets an exact manual balance snapshot, resetting the delta baseline timestamp.
  Future<void> transfer(int from, int to, double amount) async {
    if (from == to) throw ArgumentError('Choose another bank account');
    await _db.transaction(() async {
      final target = await (_db.select(
        _db.bankAccounts,
      )..where((a) => a.id.equals(to))).getSingle();
      final source = await (_db.select(
        _db.bankAccounts,
      )..where((a) => a.id.equals(from))).getSingle();
      final debit = await recordManualBankTransaction(
        accountId: from,
        amount: amount,
        direction: 'debit',
        counterparty: 'To ${target.accountNickname}',
        paymentMode: 'Transfer',
      );
      final credit = await recordManualBankTransaction(
        accountId: to,
        amount: amount,
        direction: 'credit',
        counterparty: 'From ${source.accountNickname}',
        paymentMode: 'Transfer',
      );
      for (final id in [debit, credit]) {
        await tagBankTransactionTransfer(id, 'Transfer #$debit');
      }
    });
  }

  Future<void> updateBankBalance(
    int accountId,
    double newBalance, {
    DateTime? at,
  }) async {
    final ts = at ?? DateTime.now();
    await _db.transaction(() async {
      newBalance = Money.exact(newBalance);
      final current = await (_db.select(
        _db.bankAccounts,
      )..where((b) => b.id.equals(accountId))).getSingle();
      final delta = Money.exact(newBalance - current.currentBalance);
      if (current.balanceKnown != false && delta != 0) {
        await recordManualBankTransaction(
          accountId: accountId,
          amount: delta.abs(),
          direction: delta > 0 ? 'credit' : 'debit',
          counterparty: 'Balance reconciliation',
          paymentMode: 'Adjustment',
          txDate: ts,
        );
      }
      await (_db.update(
        _db.bankAccounts,
      )..where((t) => t.id.equals(accountId))).write(
        BankAccountsCompanion(
          currentBalance: Value(newBalance),
          balanceKnown: const Value(true),
          balanceUpdatedAt: Value(ts),
          lastBalanceSource: const Value('manual'),
          updatedAt: Value(ts),
        ),
      );
    });
  }

  /// Applies a bank SMS or IMAP update via [BankBalanceEngine] inside a single
  /// atomic SQLite transaction with deterministic deduplication.
  Future<
    ({BankApplyOutcome outcome, int? insertedId, BankAccountEntry? account})
  >
  applyBankSmsUpdate({
    required int accountId,
    required DateTime txDate,
    required double amount,
    required String direction, // 'debit' | 'credit'
    required String counterparty,
    required String paymentMode,
    String? referenceId,
    double? balanceAfter,
    String source = 'sms',
    bool hasTxAmount = true,
  }) async {
    return _db.transaction(() async {
      final account = await (_db.select(
        _db.bankAccounts,
      )..where((t) => t.id.equals(accountId))).getSingleOrNull();
      if (account == null) {
        return (
          outcome: BankApplyOutcome.unmatchedAccount,
          insertedId: null,
          account: null,
        );
      }

      if (referenceId != null && referenceId!.trim().isNotEmpty) {
        referenceId = await fingerprint('INR settlement', referenceId!);
      }
      final dedupeAmount = (hasTxAmount && amount > 0)
          ? amount
          : (balanceAfter ?? 0.0);
      final dedupeKey = BankBalanceEngine.buildDedupeKey(
        accountId: accountId,
        direction: direction,
        amount: dedupeAmount,
        referenceId: referenceId,
        txDate: txDate,
      );

      final existingDup = await (_db.select(
        _db.bankTransactions,
      )..where((t) => t.dedupeKey.equals(dedupeKey))).getSingleOrNull();

      // A later receipt for an existing reference can still supply the
      // authoritative balance missing from the original delta.
      final fillsSnapshot =
          existingDup != null &&
          existingDup.balanceAfter == null &&
          balanceAfter != null;
      if (fillsSnapshot) {
        await (_db.update(
          _db.bankTransactions,
        )..where((t) => t.id.equals(existingDup.id))).write(
          BankTransactionsCompanion(
            balanceAfter: Value(Money.exact(balanceAfter)),
          ),
        );
      }
      final eval = BankBalanceEngine.evaluate(
        account: account,
        txDate: txDate,
        amount: hasTxAmount ? amount : 0.0,
        direction: direction,
        balanceAfter: balanceAfter,
        source: source,
        isDuplicate: existingDup != null && !fillsSnapshot,
      );

      int? insertedId;
      if (eval.shouldInsertLedger && existingDup == null) {
        insertedId = await _db
            .into(_db.bankTransactions)
            .insert(
              BankTransactionsCompanion.insert(
                accountId: accountId,
                txDate: txDate,
                amount: hasTxAmount ? amount : 0.0,
                direction: direction,
                counterparty: Value(counterparty),
                paymentMode: Value(paymentMode),
                referenceId: Value(referenceId),
                balanceAfter: Value(balanceAfter),
                source: Value(source),
                dedupeKey: dedupeKey,
                createdAt: Value(DateTime.now()),
              ),
            );
      }

      if (insertedId != null &&
          referenceId != null &&
          referenceId!.isNotEmpty) {
        await _linkReference(referenceId!, Money.paise(amount));
      }
      final updatedAccount = insertedId == null && !fillsSnapshot
          ? account
          : await BalanceProjection(_db).refresh(account);

      return (
        outcome: eval.outcome,
        insertedId: insertedId,
        account: updatedAccount,
      );
    });
  }

  /// Records a manual debit or credit entry from the Bank Detail sheet and
  /// immediately updates the account balance and baseline timestamp.
  Future<int> recordManualBankTransaction({
    required int accountId,
    required double amount,
    required String direction, // 'debit' | 'credit'
    required String counterparty,
    String paymentMode = 'OTHER',
    DateTime? txDate,
  }) async {
    if (!amount.isFinite ||
        Money.paise(amount) <= 0 ||
        !{'debit', 'credit'}.contains(direction)) {
      throw ArgumentError('Invalid transaction');
    }
    amount = Money.exact(amount);
    final now = txDate ?? DateTime.now();
    return _db.transaction(() async {
      final account = await (_db.select(
        _db.bankAccounts,
      )..where((t) => t.id.equals(accountId))).getSingle();
      final signed = direction == 'credit' ? amount : -amount;
      final nextBalance = Money.exact(account.currentBalance + signed);
      final dedupeKey = BankBalanceEngine.buildDedupeKey(
        accountId: accountId,
        direction: direction,
        amount: amount,
        txDate: now,
        manualNonce: '${DateTime.now().microsecondsSinceEpoch}',
      );
      final id = await _db
          .into(_db.bankTransactions)
          .insert(
            BankTransactionsCompanion.insert(
              accountId: accountId,
              txDate: now,
              amount: amount,
              direction: direction,
              counterparty: Value(counterparty.trim()),
              paymentMode: Value(paymentMode),
              balanceAfter: Value(nextBalance),
              source: const Value('manual'),
              dedupeKey: dedupeKey,
              createdAt: Value(DateTime.now()),
            ),
          );
      await (_db.update(
        _db.bankAccounts,
      )..where((t) => t.id.equals(accountId))).write(
        BankAccountsCompanion(
          currentBalance: Value(nextBalance),
          balanceUpdatedAt: Value(DateTime.now()),
          lastBalanceSource: const Value('manual'),
          updatedAt: Value(now),
        ),
      );
      return id;
    });
  }

  Future<void> tagBankTransactionTransfer(int txId, String tag) {
    return (_db.update(_db.bankTransactions)..where((t) => t.id.equals(txId)))
        .write(BankTransactionsCompanion(transferTag: Value(tag)));
  }

  Future<bool> bankTransactionExistsByDedupeKey(String key) async {
    final row = await (_db.select(
      _db.bankTransactions,
    )..where((t) => t.dedupeKey.equals(key))).getSingleOrNull();
    return row != null;
  }

  Future<void> deleteBankAccount(int accountId) async {
    await (_db.delete(
      _db.bankAccounts,
    )..where((t) => t.id.equals(accountId))).go();
  }

  // --- Sample / Clear / Reminders ---

  Future<void> clearAllData() async {
    await _db.transaction(() async {
      await _db.delete(_db.standardRecords).go();
      await _db.delete(_db.syncReviewItems).go();
      await _db.delete(_db.cardBillingCycles).go();
      await _db.delete(_db.processedImapUids).go();
      await _db.delete(_db.processedSmsKeys).go();
      await _db.delete(_db.smsSyncCheckpoints).go();
      await _db.delete(_db.bankTransactions).go();
      await _db.delete(_db.cardTransactions).go();
      await _db.delete(_db.statementTransactions).go();
      await _db.delete(_db.statements).go();
      await _db.delete(_db.paymentHistory).go();
      await _db.delete(_db.loans).go();
      await _db.delete(_db.creditCards).go();
      await _db.delete(_db.bankAccounts).go();
    });
    await _notifications.cancelAll();
  }

  Future<void> syncReminders({required bool enabled}) async {
    final cards = await _db.select(_db.creditCards).get();
    final loans = await _db.select(_db.loans).get();
    final plans = await (_db.select(_db.standardRecords)
          ..where(
            (r) =>
                r.kind.isIn([
                  'recurring',
                  'monthly4',
                  'quarterly4',
                  'annual4',
                  'cleared4',
                ]) &
                r.status.equals('active'),
          ))
        .get();
    final cleared = plans
        .where((p) => p.kind == 'cleared4')
        .map((p) => p.token)
        .toSet();
    final now = DateTime.now();
    final horizon = now.add(const Duration(days: 90));
    final planned = <({String key, DateTime dueDate})>[];
    for (final p in plans) {
      if (p.kind == 'recurring' && !cleared.contains('single/${p.token}')) {
        planned.add((key: 'single/${p.token}', dueDate: p.at));
      } else if (const {'monthly4', 'quarterly4', 'annual4'}.contains(p.kind)) {
        final every = p.kind == 'quarterly4'
            ? 3
            : p.kind == 'annual4'
            ? 12
            : 1;
        for (final occ in RepeatRule(p.token, p.at, every).between(now, horizon)) {
          if (!cleared.contains(occ.id)) {
            planned.add((
              key: occ.id,
              dueDate: DateTime(occ.due.year, occ.due.month, occ.due.day),
            ));
          }
        }
      }
    }
    await _notifications.syncAll(
      cards: cards,
      loans: loans,
      planned: planned,
      enabled: enabled,
    );
  }

  // --- Encrypted Backup Serialization (v6, backward-compatible with v1..v5) ---

  Future<Map<String, dynamic>> exportSnapshot({String profile = "personal"}) =>
      _db.transaction(() async {
        final cards = await _db.select(_db.creditCards).get();
        final banks = await _db.select(_db.bankAccounts).get();
        final bankTxs = await _db.select(_db.bankTransactions).get();
        final loans = await _db.select(_db.loans).get();
        final history = await _db.select(_db.paymentHistory).get();
        final stmts = await _db.select(_db.statements).get();
        final stmtTxs = await _db.select(_db.statementTransactions).get();
        final cardTxs = await _db.select(_db.cardTransactions).get();
        final smsKeys = await _db.select(_db.processedSmsKeys).get();
        final imapUids = await _db.select(_db.processedImapUids).get();

        final data = <String, dynamic>{
          'app': 'Folio',
          'profile': profile,
          'standardRecords': (await _db.select(_db.standardRecords).get())
              .where((r) => r.kind != 'cursor' && r.kind != 'device')
              .map((r) => r.toJson())
              .toList(),
          'exportedAt': DateTime.now().toIso8601String(),
          'schemaVersion': _db.schemaVersion,
          'reviewItems': (await _db.select(_db.syncReviewItems).get())
              .map((r) => r.toJson())
              .toList(),
          'billingCycles': (await _db.select(_db.cardBillingCycles).get())
              .map((c) => c.toJson())
              .toList(),
          'bankAccounts': banks
              .map(
                (b) => {
                  'id': b.id,
                  'balanceKnown': b.balanceKnown,
                  'bankName': b.bankName,
                  'accountNickname': b.accountNickname,
                  'accountType': b.accountType,
                  'last4': b.last4,
                  'currentBalance': b.currentBalance,
                  'balanceUpdatedAt': b.balanceUpdatedAt.toIso8601String(),
                  'lastBalanceSource': b.lastBalanceSource,
                  'skinId': b.skinId,
                  'updatedAt': b.updatedAt.toIso8601String(),
                },
              )
              .toList(),
          'bankTransactions': bankTxs
              .map(
                (t) => {
                  'id': t.id,
                  'accountId': t.accountId,
                  'txDate': t.txDate.toIso8601String(),
                  'amount': t.amount,
                  'direction': t.direction,
                  'counterparty': t.counterparty,
                  'paymentMode': t.paymentMode,
                  'referenceId': t.referenceId,
                  'balanceAfter': t.balanceAfter,
                  'source': t.source,
                  'transferTag': t.transferTag,
                  'dedupeKey': t.dedupeKey,
                  'createdAt': t.createdAt.toIso8601String(),
                },
              )
              .toList(),
          'creditCards': cards
              .map(
                (c) => {
                  'id': c.id,
                  'fundingBankId': c.fundingBankId,
                  'bankName': c.bankName,
                  'cardName': c.cardName,
                  'network': c.network,
                  'last4': c.last4,
                  'creditLimit': c.creditLimit,
                  'availableLimit': c.availableLimit,
                  'cashLimit': c.cashLimit,
                  'limitUpdatedAt': c.limitUpdatedAt?.toIso8601String(),
                  'statementDay': c.statementDay,
                  'dueDay': c.dueDay,
                  'totalDue': c.totalDue,
                  'minDue': c.minDue,
                  'paidAmount': c.paidAmount,
                  'isPaidThisCycle': c.isPaidThisCycle,
                  'activeStatementDate': c.activeStatementDate
                      ?.toIso8601String(),
                  'activeDueDate': c.activeDueDate?.toIso8601String(),
                  'billSource': c.billSource,
                  'lastPaidCycleDate': c.lastPaidCycleDate?.toIso8601String(),
                  'manualBillAnchorAt': c.manualBillAnchorAt?.toIso8601String(),
                  'skinId': c.skinId,
                  'sortOrder': c.sortOrder,
                  'pdfPassword': c.pdfPassword,
                  'billPayVpa': c.billPayVpa,
                  'preferredUpiPackage': c.preferredUpiPackage,
                  'createdAt': c.createdAt.toIso8601String(),
                },
              )
              .toList(),
          'loans': loans
              .map(
                (l) => {
                  'id': l.id,
                  'firstTrackedMonth': l.firstTrackedMonth?.toIso8601String(),
                  'lenderName': l.lenderName,
                  'loanName': l.loanName,
                  'loanType': l.loanType,
                  'emiAmount': l.emiAmount,
                  'emiDay': l.emiDay,
                  'totalEmis': l.totalEmis,
                  'paidEmis': l.paidEmis,
                  'linkedBankAccountId': l.linkedBankAccountId,
                  'paidMonth': l.paidMonth,
                  'isPaidThisMonth': l.isPaidThisMonth,
                  'skinId': l.skinId,
                  'createdAt': l.createdAt.toIso8601String(),
                },
              )
              .toList(),
          'paymentHistory': history
              .map(
                (h) => {
                  'id': h.id,
                  'referenceHash': h.referenceHash,
                  'ownsDebit': h.ownsDebit,
                  'entityType': h.entityType,
                  'entityId': h.entityId,
                  'amount': h.amount,
                  'paidAt': h.paidAt.toIso8601String(),
                  'note': h.note,
                  'cycleAt': h.cycleAt?.toIso8601String(),
                  'bankTxId': h.bankTxId,
                  'sourceSmsKey': h.sourceSmsKey,
                  'isReverted': h.isReverted,
                },
              )
              .toList(),
          'statements': stmts
              .map(
                (s) => {
                  'id': s.id,
                  'cardId': s.cardId,
                  'archived': s.archived,
                  'fingerprint': s.fingerprint,
                  'billingMonth': s.billingMonth,
                  'statementDate': s.statementDate.toIso8601String(),
                  'dueDate': s.dueDate.toIso8601String(),
                  'billingPeriodStart': s.billingPeriodStart?.toIso8601String(),
                  'billingPeriodEnd': s.billingPeriodEnd?.toIso8601String(),
                  'totalDue': s.totalDue,
                  'minDue': s.minDue,
                  'totalSpend': s.totalSpend,
                  'totalCredits': s.totalCredits,
                  'totalFees': s.totalFees,
                  'previousDues': s.previousDues,
                  'paymentsCredits': s.paymentsCredits,
                  'purchasesDebit': s.purchasesDebit,
                  'financeCharges': s.financeCharges,
                  'availableCreditLimit': s.availableCreditLimit,
                  'availableCashLimit': s.availableCashLimit,
                  'rewardPoints': s.rewardPoints,
                  'parsedAt': s.parsedAt.toIso8601String(),
                },
              )
              .toList(),
          'statementTransactions': stmtTxs
              .map(
                (t) => {
                  'id': t.id,
                  'ledgerId': t.ledgerId,
                  'statementId': t.statementId,
                  'cardId': t.cardId,
                  'txDate': t.txDate.toIso8601String(),
                  'merchant': t.merchant,
                  'amount': t.amount,
                  'isCredit': t.isCredit,
                  'category': t.category,
                  'isFlaggedFee': t.isFlaggedFee,
                  'flagReason': t.flagReason,
                },
              )
              .toList(),
          'cardTransactions': cardTxs
              .map(
                (t) => {
                  'id': t.id,
                  'cardId': t.cardId,
                  'statementId': t.statementId,
                  'txDate': t.txDate.toIso8601String(),
                  'merchant': t.merchant,
                  'amount': t.amount,
                  'isCredit': t.isCredit,
                  'category': t.category,
                  'source': t.source,
                  'isFlaggedFee': t.isFlaggedFee,
                  'flagReason': t.flagReason,
                  'eventKey': t.eventKey,
                  'isEmiInstallment': t.isEmiInstallment,
                  'createdAt': t.createdAt.toIso8601String(),
                },
              )
              .toList(),
          'processedSmsKeys': smsKeys
              .map(
                (k) => {
                  'dedupeKey': k.dedupeKey,
                  'cardId': k.cardId,
                  'cycleDate': k.cycleDate?.toIso8601String(),
                  'status': k.status,
                  'smsDateMs': k.smsDateMs,
                  'updatedAt': k.updatedAt.toIso8601String(),
                },
              )
              .toList(),
          'processedImapUids': imapUids
              .map(
                (u) => {
                  'scopeHash': u.scopeHash,
                  'uid': u.uid,
                  'status': u.status,
                  'processedAt': u.processedAt.toIso8601String(),
                },
              )
              .toList(),
        };
        data['totals'] = SnapshotValidation.totals(data);
        return data;
      });

  Future<void> importSnapshot(
    Map<String, dynamic> snapshot, {
    String profile = "personal",
    required bool remindersEnabled,
  }) async {
    SnapshotValidation.check(snapshot, profile: profile);
    final banksRaw = (snapshot['bankAccounts'] as List?) ?? const [];
    final bankTxsRaw = (snapshot['bankTransactions'] as List?) ?? const [];
    final cardsRaw = (snapshot['creditCards'] as List?) ?? const [];
    final loansRaw = (snapshot['loans'] as List?) ?? const [];
    final historyRaw = (snapshot['paymentHistory'] as List?) ?? const [];
    final stmtsRaw = (snapshot['statements'] as List?) ?? const [];
    final stmtTxsRaw = (snapshot['statementTransactions'] as List?) ?? const [];
    final cardTxsRaw = (snapshot['cardTransactions'] as List?) ?? const [];
    final smsKeysRaw = (snapshot['processedSmsKeys'] as List?) ?? const [];
    final imapUidsRaw = (snapshot['processedImapUids'] as List?) ?? const [];

    await _db.transaction(() async {
      await _db.delete(_db.standardRecords).go();
      await _db.delete(_db.syncReviewItems).go();
      await _db.delete(_db.cardBillingCycles).go();
      await _db.delete(_db.processedImapUids).go();
      await _db.delete(_db.processedSmsKeys).go();
      await _db.delete(_db.bankTransactions).go();
      await _db.delete(_db.cardTransactions).go();
      await _db.delete(_db.statementTransactions).go();
      await _db.delete(_db.statements).go();
      await _db.delete(_db.paymentHistory).go();
      await _db.delete(_db.loans).go();
      await _db.delete(_db.creditCards).go();
      await _db.delete(_db.bankAccounts).go();

      final bankIdMap = <int, int>{};
      for (final raw in banksRaw) {
        final m = Map<String, dynamic>.from(raw as Map);
        final oldId = m['id'] as int?;
        final updatedAt =
            DateTime.tryParse(m['updatedAt'] as String? ?? '') ??
            DateTime.now();
        final balUpdatedAt = m['balanceUpdatedAt'] is String
            ? (DateTime.tryParse(m['balanceUpdatedAt'] as String) ?? updatedAt)
            : updatedAt;
        final newId = await _db
            .into(_db.bankAccounts)
            .insert(
              BankAccountsCompanion.insert(
                id: m['id'] == null
                    ? const Value.absent()
                    : Value(m['id'] as int),
                balanceKnown: Value(m['balanceKnown']),
                bankName: m['bankName'] as String,
                accountNickname: m['accountNickname'] as String,
                accountType: Value(m['accountType'] as String? ?? 'Savings'),
                last4: (m['last4'] as String).padLeft(4, '0').substring(0, 4),
                currentBalance: Value(
                  (m['currentBalance'] as num?)?.toDouble() ?? 0.0,
                ),
                balanceUpdatedAt: Value(balUpdatedAt),
                lastBalanceSource: Value(
                  m['lastBalanceSource'] as String? ?? 'manual',
                ),
                skinId: Value(m['skinId'] as String? ?? 'oceanic_slate'),
                updatedAt: Value(updatedAt),
              ),
            );
        if (oldId != null) bankIdMap[oldId] = newId;
      }

      final bankTxMap = <int, int>{};
      for (final raw in bankTxsRaw) {
        final m = Map<String, dynamic>.from(raw as Map);
        final oldAccountId = (m['accountId'] as num?)?.toInt();
        final newAccountId = oldAccountId != null
            ? bankIdMap[oldAccountId]
            : null;
        if (newAccountId == null) continue;
        final txDate =
            DateTime.tryParse(m['txDate'] as String? ?? '') ?? DateTime.now();
        final amt = (m['amount'] as num?)?.toDouble() ?? 0.0;
        final dir = m['direction'] as String? ?? 'debit';
        final rawKey =
            (m['dedupeKey'] as String?) ??
            BankBalanceEngine.buildDedupeKey(
              accountId: newAccountId,
              direction: dir,
              amount: amt,
              referenceId: m['referenceId'] as String?,
              txDate: txDate,
            );
        final remappedKey = rawKey.contains('|')
            ? '$newAccountId|${rawKey.substring(rawKey.indexOf('|') + 1)}'
            : rawKey;
        final restoredTx = await _db
            .into(_db.bankTransactions)
            .insert(
              BankTransactionsCompanion.insert(
                id: m['id'] == null
                    ? const Value.absent()
                    : Value(m['id'] as int),
                accountId: newAccountId,
                txDate: txDate,
                amount: amt,
                direction: dir,
                counterparty: Value(m['counterparty'] as String? ?? ''),
                paymentMode: Value(m['paymentMode'] as String? ?? 'OTHER'),
                referenceId: Value(m['referenceId'] as String?),
                balanceAfter: Value((m['balanceAfter'] as num?)?.toDouble()),
                source: Value(m['source'] as String? ?? 'sms'),
                transferTag: Value(m['transferTag'] as String?),
                dedupeKey: remappedKey,
                createdAt: Value(
                  DateTime.tryParse(m['createdAt'] as String? ?? '') ??
                      DateTime.now(),
                ),
              ),
              mode: InsertMode.insertOrIgnore,
            );
        if (m['id'] is int) bankTxMap[m['id'] as int] = restoredTx;
      }

      final cardIdMap = <int, int>{};
      for (final raw in cardsRaw) {
        final m = Map<String, dynamic>.from(raw as Map);
        final oldId = m['id'] as int?;
        final oldFunding = m['fundingBankId'] as int?;
        final newId = await _db
            .into(_db.creditCards)
            .insert(
              CreditCardsCompanion.insert(
                id: m['id'] == null
                    ? const Value.absent()
                    : Value(m['id'] as int),
                fundingBankId: Value(
                  oldFunding != null ? bankIdMap[oldFunding] : null,
                ),
                bankName: m['bankName'] as String,
                cardName: m['cardName'] as String,
                network: Value(
                  CardNetwork.normalizeLabel(m['network'] as String?),
                ),
                last4: (m['last4'] as String).padLeft(4, '0').substring(0, 4),
                creditLimit: Value(
                  (m['creditLimit'] as num?)?.toDouble() ?? 0.0,
                ),
                availableLimit: Value(
                  (m['availableLimit'] as num?)?.toDouble(),
                ),
                cashLimit: Value((m['cashLimit'] as num?)?.toDouble()),
                limitUpdatedAt: Value(
                  m['limitUpdatedAt'] is String
                      ? DateTime.tryParse(m['limitUpdatedAt'] as String)
                      : null,
                ),
                statementDay: (m['statementDay'] as num).toInt().clamp(1, 31),
                dueDay: (m['dueDay'] as num).toInt().clamp(1, 31),
                totalDue: Value((m['totalDue'] as num?)?.toDouble() ?? 0.0),
                minDue: Value((m['minDue'] as num?)?.toDouble() ?? 0.0),
                paidAmount: Value((m['paidAmount'] as num?)?.toDouble() ?? 0.0),
                isPaidThisCycle: Value(m['isPaidThisCycle'] as bool? ?? false),
                activeStatementDate: Value(
                  m['activeStatementDate'] is String
                      ? DateTime.tryParse(m['activeStatementDate'] as String)
                      : null,
                ),
                activeDueDate: Value(
                  m['activeDueDate'] is String
                      ? DateTime.tryParse(m['activeDueDate'] as String)
                      : null,
                ),
                billSource: Value(m['billSource'] as String? ?? 'none'),
                lastPaidCycleDate: Value(
                  m['lastPaidCycleDate'] is String
                      ? DateTime.tryParse(m['lastPaidCycleDate'] as String)
                      : null,
                ),
                manualBillAnchorAt: Value(
                  m['manualBillAnchorAt'] is String
                      ? DateTime.tryParse(m['manualBillAnchorAt'] as String)
                      : null,
                ),
                skinId: Value(m['skinId'] as String? ?? 'midnight_cyber'),
                sortOrder: Value((m['sortOrder'] as num?)?.toInt() ?? 0),
                pdfPassword: Value(m['pdfPassword'] as String?),
                billPayVpa: Value(m['billPayVpa'] as String?),
                preferredUpiPackage: Value(m['preferredUpiPackage'] as String?),
                createdAt: Value(
                  DateTime.tryParse(m['createdAt'] as String? ?? '') ??
                      DateTime.now(),
                ),
              ),
            );
        if (oldId != null) cardIdMap[oldId] = newId;
      }

      final loanIdMap = <int, int>{};
      for (final raw in loansRaw) {
        final m = Map<String, dynamic>.from(raw as Map);
        final oldId = m['id'] as int?;
        final oldLinkedBank = m['linkedBankAccountId'] as int?;
        final newId = await _db
            .into(_db.loans)
            .insert(
              LoansCompanion.insert(
                id: m['id'] == null
                    ? const Value.absent()
                    : Value(m['id'] as int),
                firstTrackedMonth: Value(
                  DateTime.tryParse(m['firstTrackedMonth'] ?? ''),
                ),
                lenderName: m['lenderName'] as String,
                loanName: m['loanName'] as String,
                loanType: Value(m['loanType'] as String? ?? 'Personal'),
                emiAmount: Value((m['emiAmount'] as num?)?.toDouble() ?? 0.0),
                emiDay: (m['emiDay'] as num).toInt().clamp(1, 31),
                totalEmis: (m['totalEmis'] as num).toInt().clamp(1, 600),
                paidEmis: Value((m['paidEmis'] as num?)?.toInt() ?? 0),
                linkedBankAccountId: Value(
                  oldLinkedBank != null ? bankIdMap[oldLinkedBank] : null,
                ),
                paidMonth: Value(m['paidMonth'] as int?),
                isPaidThisMonth: Value(m['isPaidThisMonth'] as bool? ?? false),
                skinId: Value(m['skinId'] as String? ?? 'brushed_obsidian'),
                createdAt: Value(
                  DateTime.tryParse(m['createdAt'] as String? ?? '') ??
                      DateTime.now(),
                ),
              ),
            );
        if (oldId != null) loanIdMap[oldId] = newId;
      }

      for (final raw in historyRaw) {
        final m = Map<String, dynamic>.from(raw as Map);
        final type = m['entityType'] as String? ?? 'card';
        final oldEntityId = (m['entityId'] as num?)?.toInt() ?? 0;
        final mappedId = type == 'loan'
            ? loanIdMap[oldEntityId]
            : cardIdMap[oldEntityId];
        if (mappedId == null) continue;
        await _db
            .into(_db.paymentHistory)
            .insert(
              PaymentHistoryCompanion.insert(
                id: m['id'] == null
                    ? const Value.absent()
                    : Value(m['id'] as int),
                ownsDebit: Value(m['ownsDebit']),
                referenceHash: Value(m['referenceHash']),
                entityType: type,
                entityId: mappedId,
                amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
                paidAt: Value(
                  DateTime.tryParse(m['paidAt'] as String? ?? '') ??
                      DateTime.now(),
                ),
                note: Value(m['note'] as String? ?? ''),
                cycleAt: Value(
                  DateTime.tryParse(m['cycleAt'] as String? ?? ''),
                ),
                bankTxId: Value(bankTxMap[m['bankTxId']]),
                sourceSmsKey: Value(m['sourceSmsKey'] as String?),
                isReverted: Value(m['isReverted'] == true),
              ),
            );
      }

      final stmtIdMap = <int, int>{};
      for (final raw in stmtsRaw) {
        final m = Map<String, dynamic>.from(raw as Map);
        final oldId = m['id'] as int?;
        final oldCardId = (m['cardId'] as num?)?.toInt();
        final newCardId = oldCardId != null ? cardIdMap[oldCardId] : null;
        if (newCardId == null) continue;
        final newStmtId = await _db
            .into(_db.statements)
            .insert(
              StatementsCompanion.insert(
                id: m['id'] == null
                    ? const Value.absent()
                    : Value(m['id'] as int),
                cardId: newCardId,
                archived: Value(m['archived'] == true),
                fingerprint: Value(m['fingerprint'] as String?),
                billingMonth: m['billingMonth'] as String? ?? '2026-01',
                statementDate:
                    DateTime.tryParse(m['statementDate'] as String? ?? '') ??
                    DateTime.now(),
                dueDate:
                    DateTime.tryParse(m['dueDate'] as String? ?? '') ??
                    DateTime.now(),
                billingPeriodStart: Value(
                  m['billingPeriodStart'] is String
                      ? DateTime.tryParse(m['billingPeriodStart'] as String)
                      : null,
                ),
                billingPeriodEnd: Value(
                  m['billingPeriodEnd'] is String
                      ? DateTime.tryParse(m['billingPeriodEnd'] as String)
                      : null,
                ),
                totalDue: Value((m['totalDue'] as num?)?.toDouble() ?? 0.0),
                minDue: Value((m['minDue'] as num?)?.toDouble() ?? 0.0),
                totalSpend: Value((m['totalSpend'] as num?)?.toDouble() ?? 0.0),
                totalCredits: Value(
                  (m['totalCredits'] as num?)?.toDouble() ?? 0.0,
                ),
                totalFees: Value((m['totalFees'] as num?)?.toDouble() ?? 0.0),
                previousDues: Value((m['previousDues'] as num?)?.toDouble()),
                paymentsCredits: Value(
                  (m['paymentsCredits'] as num?)?.toDouble(),
                ),
                purchasesDebit: Value(
                  (m['purchasesDebit'] as num?)?.toDouble(),
                ),
                financeCharges: Value(
                  (m['financeCharges'] as num?)?.toDouble(),
                ),
                availableCreditLimit: Value(
                  (m['availableCreditLimit'] as num?)?.toDouble(),
                ),
                availableCashLimit: Value(
                  (m['availableCashLimit'] as num?)?.toDouble(),
                ),
                rewardPoints: Value((m['rewardPoints'] as num?)?.toInt()),
                parsedAt: Value(
                  DateTime.tryParse(m['parsedAt'] as String? ?? '') ??
                      DateTime.now(),
                ),
              ),
            );
        if (oldId != null) stmtIdMap[oldId] = newStmtId;
      }

      final cardTxMap = <int, int>{};
      for (final raw in cardTxsRaw) {
        final m = Map<String, dynamic>.from(raw as Map);
        final oldId = m['id'] as int?;
        final oldCardId = (m['cardId'] as num?)?.toInt();
        final newCardId = oldCardId != null ? cardIdMap[oldCardId] : null;
        if (newCardId == null) continue;
        final oldStmtId = (m['statementId'] as num?)?.toInt();
        final newStmtId = oldStmtId != null ? stmtIdMap[oldStmtId] : null;
        final newTxId = await _db
            .into(_db.cardTransactions)
            .insert(
              CardTransactionsCompanion.insert(
                id: m['id'] == null
                    ? const Value.absent()
                    : Value(m['id'] as int),
                cardId: newCardId,
                statementId: Value(newStmtId),
                txDate:
                    DateTime.tryParse(m['txDate'] as String? ?? '') ??
                    DateTime.now(),
                merchant: m['merchant'] as String? ?? 'Transaction',
                amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
                isCredit: Value(m['isCredit'] as bool? ?? false),
                category: Value(m['category'] as String? ?? 'Other'),
                source: Value(m['source'] as String? ?? 'manual'),
                isFlaggedFee: Value(m['isFlaggedFee'] as bool? ?? false),
                flagReason: Value(m['flagReason'] as String? ?? ''),
                eventKey: Value(m['eventKey'] as String?),
                isEmiInstallment: Value(
                  m['isEmiInstallment'] as bool? ?? false,
                ),
                createdAt: Value(
                  DateTime.tryParse(m['createdAt'] as String? ?? '') ??
                      DateTime.now(),
                ),
              ),
            );
        if (oldId != null) cardTxMap[oldId] = newTxId;
      }

      for (final raw in stmtTxsRaw) {
        final m = Map<String, dynamic>.from(raw as Map);
        final oldStmtId = (m['statementId'] as num?)?.toInt();
        final oldCardId = (m['cardId'] as num?)?.toInt();
        final oldLedgerId = (m['ledgerId'] as num?)?.toInt();
        final newStmtId = oldStmtId != null ? stmtIdMap[oldStmtId] : null;
        final newCardId = oldCardId != null ? cardIdMap[oldCardId] : null;
        if (newStmtId == null || newCardId == null) continue;
        await _db
            .into(_db.statementTransactions)
            .insert(
              StatementTransactionsCompanion.insert(
                id: m['id'] == null
                    ? const Value.absent()
                    : Value(m['id'] as int),
                ledgerId: Value(
                  oldLedgerId != null ? cardTxMap[oldLedgerId] : null,
                ),
                statementId: newStmtId,
                cardId: newCardId,
                txDate:
                    DateTime.tryParse(m['txDate'] as String? ?? '') ??
                    DateTime.now(),
                merchant: m['merchant'] as String? ?? 'Transaction',
                amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
                isCredit: Value(m['isCredit'] as bool? ?? false),
                category: Value(m['category'] as String? ?? 'Other'),
                isFlaggedFee: Value(m['isFlaggedFee'] as bool? ?? false),
                flagReason: Value(m['flagReason'] as String? ?? ''),
              ),
            );
      }

      for (final raw in smsKeysRaw) {
        final m = Map<String, dynamic>.from(raw as Map);
        final key = m['dedupeKey'] as String?;
        final status = m['status'] as String?;
        if (key == null || key.isEmpty || status == null || status.isEmpty) {
          continue;
        }
        final oldCardId = (m['cardId'] as num?)?.toInt();
        await _db
            .into(_db.processedSmsKeys)
            .insert(
              ProcessedSmsKeysCompanion.insert(
                dedupeKey: key,
                cardId: Value(oldCardId != null ? cardIdMap[oldCardId] : null),
                cycleDate: Value(
                  m['cycleDate'] is String
                      ? DateTime.tryParse(m['cycleDate'] as String)
                      : null,
                ),
                status: status,
                smsDateMs: Value((m['smsDateMs'] as num?)?.toInt() ?? 0),
                updatedAt: Value(
                  DateTime.tryParse(m['updatedAt'] as String? ?? '') ??
                      DateTime.now(),
                ),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }

      if (snapshot['schemaVersion'] == 7) await _db.reconcileLegacyUndo();
      for (final raw in (snapshot['reviewItems'] as List? ?? const [])) {
        final review = ReviewEntry.fromJson(
          Map<String, dynamic>.from(raw as Map),
        );
        await _db
            .into(_db.syncReviewItems)
            .insert(review, mode: InsertMode.insertOrIgnore);
      }
      if (snapshot['billingCycles'] is List) {
        for (final raw in snapshot['billingCycles'] as List) {
          final cycle = BillingEntry.fromJson(
            Map<String, dynamic>.from(raw as Map),
          );
          final id = cardIdMap[cycle.cardId];
          if (id != null) {
            await _db
                .into(_db.cardBillingCycles)
                .insert(cycle.copyWith(cardId: id));
          }
        }
      } else {
        await _db.migrateActiveCycles(paise: true);
      }
      await _db.linkStatementRows();
      for (final raw in snapshot['standardRecords'] ?? []) {
        final row = StandardRow.fromJson(Map<String, dynamic>.from(raw));
        if (row.kind == 'cursor' || row.kind == 'device') continue;
        var mappedOwner = row.owner;
        if (const {'income', 'recurring', 'monthly4', 'quarterly4', 'annual4'}
            .contains(row.kind)) {
          final oldBank = int.tryParse(row.owner);
          if (oldBank != null && bankIdMap.containsKey(oldBank)) {
            mappedOwner = '${bankIdMap[oldBank]}';
          }
        }
        await _db
            .into(_db.standardRecords)
            .insert(row.copyWith(owner: mappedOwner));
      }
      for (final raw in imapUidsRaw) {
        final m = Map<String, dynamic>.from(raw as Map);
        final scope = m['scopeHash'];
        if (scope is! String || !RegExp(r'^[a-f0-9]{64}$').hasMatch(scope)) {
          continue; // Includes legacy host-only cache entries.
        }
        final uid = (m['uid'] as num?)?.toInt();
        final status = m['status'] as String?;
        if (uid == null || uid <= 0 || status == null || status.isEmpty) {
          continue;
        }
        await _db
            .into(_db.processedImapUids)
            .insert(
              ProcessedImapUidsCompanion.insert(
                scopeHash: scope,
                uid: uid,
                status: status,
                processedAt: Value(
                  DateTime.tryParse(m['processedAt'] as String? ?? '') ??
                      DateTime.now(),
                ),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
    });

    await syncReminders(enabled: remindersEnabled);
  }
}
