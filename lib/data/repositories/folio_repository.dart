import 'package:drift/drift.dart';

import '../../core/services/notification_service.dart';
import '../../features/cards/skins/card_network.dart';
import '../../features/statements/domain/statement_reconciler.dart';
import '../../features/statements/parser/statement_models.dart';
import '../db/app_database.dart';
import '../db/sample_data.dart';

/// Unified repository encapsulating all encrypted Drift operations,
/// payment-history logging, parsed statement storage, optional AI chat history,
/// SMS sync checkpoints, backup serialization, and reminder syncing.
class FolioRepository {
  FolioRepository({
    required this._db,
    required this._notifications,
  });

  final AppDatabase _db;
  final NotificationService _notifications;

  // --- Reactive Streams ---

  Stream<List<CreditCardEntry>> watchCards() {
    return (_db.select(_db.creditCards)
          ..orderBy([
            (t) => OrderingTerm(expression: t.sortOrder),
            (t) => OrderingTerm(expression: t.id),
          ]))
        .watch();
  }

  Stream<List<LoanEntry>> watchLoans() {
    return (_db.select(_db.loans)
          ..orderBy([
            (t) => OrderingTerm(expression: t.emiDay),
            (t) => OrderingTerm(expression: t.id),
          ]))
        .watch();
  }

  Stream<List<BankAccountEntry>> watchBankAccounts() {
    return (_db.select(_db.bankAccounts)
          ..orderBy([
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
    final query = _db.select(_db.paymentHistory);
    if (entityType != null && entityId != null) {
      query.where(
        (t) =>
            t.entityType.equals(entityType) & t.entityId.equals(entityId),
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
    return (_db.select(_db.statements)
          ..orderBy([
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
            (t) => OrderingTerm(
                  expression: t.txDate,
                  mode: OrderingMode.desc,
                ),
            (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  // --- Unified Card Transactions (Schema v4: Unbilled + Billed) ---

  Stream<List<CardTransactionEntry>> watchUnbilledTransactions() {
    return (_db.select(_db.cardTransactions)
          ..where((t) => t.statementId.isNull())
          ..orderBy([
            (t) => OrderingTerm(
                  expression: t.txDate,
                  mode: OrderingMode.desc,
                ),
            (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  Stream<List<CardTransactionEntry>> watchCardTransactions(int cardId) {
    return (_db.select(_db.cardTransactions)
          ..where((t) => t.cardId.equals(cardId))
          ..orderBy([
            (t) => OrderingTerm(
                  expression: t.txDate,
                  mode: OrderingMode.desc,
                ),
            (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  Future<List<CardTransactionEntry>> getUnbilledForCard(int cardId) {
    return (_db.select(_db.cardTransactions)
          ..where((t) => t.cardId.equals(cardId) & t.statementId.isNull()))
        .get();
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
    bool isFlaggedFee = false,
    String flagReason = '',
    bool isEmiInstallment = false,
    double? updatedAvailableLimit,
  }) async {
    return _db.transaction(() async {
      final id = await _db.into(_db.cardTransactions).insert(
            CardTransactionsCompanion.insert(
              cardId: cardId,
              statementId: Value(statementId),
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
        await (_db.update(_db.creditCards)..where((t) => t.id.equals(cardId)))
            .write(
          CreditCardsCompanion(
            availableLimit: Value(updatedAvailableLimit),
            limitUpdatedAt: Value(DateTime.now()),
          ),
        );
      }
      return id;
    });
  }

  Future<void> updateCardAvailableLimit({
    required int cardId,
    required double availableLimit,
    double? cashLimit,
  }) {
    return (_db.update(_db.creditCards)..where((t) => t.id.equals(cardId)))
        .write(
      CreditCardsCompanion(
        availableLimit: Value(availableLimit),
        cashLimit: cashLimit != null ? Value(cashLimit) : const Value.absent(),
        limitUpdatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteCardTransaction(int id) {
    return (_db.delete(_db.cardTransactions)..where((t) => t.id.equals(id)))
        .go();
  }

  Future<void> updateUnifiedTransactionCategory(int id, String category) {
    return (_db.update(_db.cardTransactions)..where((t) => t.id.equals(id)))
        .write(CardTransactionsCompanion(category: Value(category)));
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
    required bool remindersEnabled,
  }) async {
    final statementId = await _db.transaction(() async {
      final existingCard = await (_db.select(_db.creditCards)
            ..where((t) => t.id.equals(cardId)))
          .getSingle();

      final newStmtId = await _db.into(_db.statements).insert(
            StatementsCompanion.insert(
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
      for (final tx in transactions) {
        await _db.into(_db.statementTransactions).insert(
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
      final existingUnbilled = await (_db.select(_db.cardTransactions)
            ..where((t) => t.cardId.equals(cardId) & t.statementId.isNull()))
          .get();

      final recon = StatementReconciler.reconcile(
        unbilledTransactions: existingUnbilled,
        parsedPdfTransactions: transactions,
      );

      for (final m in recon.matched) {
        await (_db.update(_db.cardTransactions)
              ..where((t) => t.id.equals(m.unbilledTxId)))
            .write(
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
        await _db.into(_db.cardTransactions).insert(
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
      }

      await (_db.update(_db.creditCards)..where((t) => t.id.equals(cardId)))
          .write(
        CreditCardsCompanion(
          totalDue: Value(totalDue),
          minDue: Value(minDue),
          dueDay: updateDueDay ? Value(dueDate.day) : const Value.absent(),
          statementDay:
              updateStatementDay ? Value(statementDate.day) : const Value.absent(),
          creditLimit: creditLimitFromStatement != null &&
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
          paidAmount: Value(totalDue > 0 ? 0.0 : existingCard.paidAmount),
          isPaidThisCycle: Value(totalDue <= 0),
          pdfPassword: savePdfPassword != null && savePdfPassword.isNotEmpty
              ? Value(savePdfPassword)
              : const Value.absent(),
        ),
      );

      return newStmtId;
    });

    final updated = await (_db.select(_db.creditCards)
          ..where((t) => t.id.equals(cardId)))
        .getSingle();
    await _notifications.scheduleCard(updated, enabled: remindersEnabled);
    return statementId;
  }

  Future<void> updateTransactionCategory(int transactionId, String category) {
    return (_db.update(_db.statementTransactions)
          ..where((t) => t.id.equals(transactionId)))
        .write(StatementTransactionsCompanion(category: Value(category)));
  }

  Future<void> saveCardPdfPassword(int cardId, String? password) {
    return (_db.update(_db.creditCards)..where((t) => t.id.equals(cardId)))
        .write(CreditCardsCompanion(pdfPassword: Value(password)));
  }

  Future<void> updateCardPreferredUpiApp(int cardId, String? packageName) {
    return (_db.update(_db.creditCards)..where((t) => t.id.equals(cardId)))
        .write(
      CreditCardsCompanion(preferredUpiPackage: Value(packageName)),
    );
  }

  Future<void> updateCardBillDueFromSms({
    required int cardId,
    required double totalDue,
    double? minDue,
    int? dueDay,
    required bool remindersEnabled,
  }) async {
    await (_db.update(_db.creditCards)..where((t) => t.id.equals(cardId)))
        .write(
      CreditCardsCompanion(
        totalDue: Value(totalDue),
        minDue: minDue != null ? Value(minDue) : const Value.absent(),
        dueDay: dueDay != null ? Value(dueDay.clamp(1, 31)) : const Value.absent(),
        paidAmount: const Value(0.0),
        isPaidThisCycle: Value(totalDue <= 0),
      ),
    );
    final updated = await (_db.select(_db.creditCards)
          ..where((t) => t.id.equals(cardId)))
        .getSingle();
    await _notifications.scheduleCard(updated, enabled: remindersEnabled);
  }

  Future<void> deleteStatement(int statementId) {
    return (_db.delete(_db.statements)
          ..where((t) => t.id.equals(statementId)))
        .go();
  }

  // --- AI Messages (Schema v3, optional encrypted persistence) ---

  Stream<List<AiMessageEntry>> watchAiMessages() {
    return (_db.select(_db.aiMessages)
          ..orderBy([(t) => OrderingTerm(expression: t.id)]))
        .watch();
  }

  Future<int> saveAiMessage({
    required String role,
    required String content,
  }) {
    return _db.into(_db.aiMessages).insert(
          AiMessagesCompanion.insert(
            role: role,
            content: content,
            createdAt: Value(DateTime.now()),
          ),
        );
  }

  Future<void> clearAiMessages() {
    return _db.delete(_db.aiMessages).go();
  }

  // --- SMS Sync Checkpoints (Schema v3 -- NEVER stores raw SMS bodies) ---

  Future<({int lastDateMs, int lastId})> getSmsCheckpoint() async {
    final rows = await (_db.select(_db.smsSyncCheckpoints)
          ..orderBy([(t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc)])
          ..limit(1))
        .get();
    if (rows.isEmpty) return (lastDateMs: 0, lastId: 0);
    return (lastDateMs: rows.first.lastSmsDateMs, lastId: rows.first.lastSmsId);
  }

  Future<void> saveSmsCheckpoint({
    required int lastDateMs,
    required int lastId,
  }) async {
    await _db.transaction(() async {
      await _db.delete(_db.smsSyncCheckpoints).go();
      await _db.into(_db.smsSyncCheckpoints).insert(
            SmsSyncCheckpointsCompanion.insert(
              lastSmsDateMs: Value(lastDateMs),
              lastSmsId: Value(lastId),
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
    required bool remindersEnabled,
  }) async {
    final normalizedNetwork = CardNetwork.normalizeLabel(network);
    final cleanVpa =
        (billPayVpa != null && billPayVpa.trim().isNotEmpty)
            ? billPayVpa.trim()
            : null;
    int cardId;
    if (id == null) {
      final count = await _db.select(_db.creditCards).get();
      cardId = await _db.into(_db.creditCards).insert(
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
              skinId: Value(skinId),
              sortOrder: Value(count.length),
              billPayVpa: Value(cleanVpa),
              preferredUpiPackage: Value(preferredUpiPackage),
              createdAt: Value(DateTime.now()),
            ),
          );
    } else {
      cardId = id;
      await (_db.update(_db.creditCards)..where((t) => t.id.equals(id))).write(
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
          paidAmount: Value(isPaidThisCycle ? totalDue : paidAmount),
          isPaidThisCycle: Value(isPaidThisCycle),
          skinId: Value(skinId),
          billPayVpa: Value(cleanVpa),
          preferredUpiPackage: preferredUpiPackage != null
              ? Value(preferredUpiPackage)
              : const Value.absent(),
        ),
      );
    }
    final entry = await (_db.select(_db.creditCards)
          ..where((t) => t.id.equals(cardId)))
        .getSingle();
    await _notifications.scheduleCard(entry, enabled: remindersEnabled);
    return cardId;
  }

  Future<void> toggleCardPaid(
    CreditCardEntry card, {
    required bool markPaid,
    required bool remindersEnabled,
    String note = 'Marked paid in Folio',
  }) async {
    final remaining = (card.totalDue - card.paidAmount).clamp(0.0, card.totalDue);
    await _db.transaction(() async {
      await (_db.update(_db.creditCards)..where((t) => t.id.equals(card.id)))
          .write(
        CreditCardsCompanion(
          isPaidThisCycle: Value(markPaid),
          paidAmount: Value(markPaid ? card.totalDue : 0.0),
        ),
      );
      if (markPaid && remaining > 0) {
        await _db.into(_db.paymentHistory).insert(
              PaymentHistoryCompanion.insert(
                entityType: 'card',
                entityId: card.id,
                amount: remaining,
                paidAt: Value(DateTime.now()),
                note: Value(note),
              ),
            );
      }
    });

    if (markPaid) {
      await _notifications.cancelCard(card.id);
    } else {
      final updated = await (_db.select(_db.creditCards)
            ..where((t) => t.id.equals(card.id)))
          .getSingle();
      await _notifications.scheduleCard(updated, enabled: remindersEnabled);
    }
  }

  Future<void> recordCardPartialPayment(
    CreditCardEntry card, {
    required double amount,
    required bool remindersEnabled,
    String note = 'Partial payment',
  }) async {
    if (amount <= 0) return;
    final newPaid = (card.paidAmount + amount).clamp(
      0.0,
      card.totalDue > 0 ? card.totalDue : card.paidAmount + amount,
    );
    final isNowPaid = card.totalDue > 0 && newPaid >= card.totalDue;
    await _db.transaction(() async {
      await (_db.update(_db.creditCards)..where((t) => t.id.equals(card.id)))
          .write(
        CreditCardsCompanion(
          paidAmount: Value(newPaid),
          isPaidThisCycle: Value(isNowPaid),
        ),
      );
      await _db.into(_db.paymentHistory).insert(
            PaymentHistoryCompanion.insert(
              entityType: 'card',
              entityId: card.id,
              amount: amount,
              paidAt: Value(DateTime.now()),
              note: Value(note),
            ),
          );
    });
    if (isNowPaid) {
      await _notifications.cancelCard(card.id);
    } else {
      final updated = await (_db.select(_db.creditCards)
            ..where((t) => t.id.equals(card.id)))
          .getSingle();
      await _notifications.scheduleCard(updated, enabled: remindersEnabled);
    }
  }

  Future<void> deleteCard(int cardId) async {
    await _db.transaction(() async {
      await (_db.delete(_db.paymentHistory)
            ..where(
              (t) => t.entityType.equals('card') & t.entityId.equals(cardId),
            ))
          .go();
      await (_db.delete(_db.creditCards)..where((t) => t.id.equals(cardId)))
          .go();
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
      loanId = await _db.into(_db.loans).insert(
            LoansCompanion.insert(
              lenderName: lenderName.trim(),
              loanName: loanName.trim(),
              loanType: Value(loanType),
              emiAmount: Value(emiAmount),
              emiDay: emiDay,
              totalEmis: totalEmis,
              paidEmis: Value(paidEmis.clamp(0, totalEmis)),
              linkedBankAccountId: Value(linkedBankAccountId),
              isPaidThisMonth: Value(isPaidThisMonth),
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
          skinId: Value(skinId),
        ),
      );
    }
    final entry = await (_db.select(_db.loans)
          ..where((t) => t.id.equals(loanId)))
        .getSingle();
    await _notifications.scheduleLoan(entry, enabled: remindersEnabled);
    return loanId;
  }

  Future<void> toggleLoanPaid(
    LoanEntry loan, {
    required bool markPaid,
    required bool remindersEnabled,
  }) async {
    final nextPaidEmis = markPaid
        ? (loan.paidEmis + 1).clamp(0, loan.totalEmis)
        : (loan.paidEmis - 1).clamp(0, loan.totalEmis);
    await _db.transaction(() async {
      await (_db.update(_db.loans)..where((t) => t.id.equals(loan.id))).write(
        LoansCompanion(
          isPaidThisMonth: Value(markPaid),
          paidEmis: Value(nextPaidEmis),
        ),
      );
      if (markPaid && loan.emiAmount > 0) {
        await _db.into(_db.paymentHistory).insert(
              PaymentHistoryCompanion.insert(
                entityType: 'loan',
                entityId: loan.id,
                amount: loan.emiAmount,
                paidAt: Value(DateTime.now()),
                note: Value('EMI #$nextPaidEmis paid'),
              ),
            );
      }
    });
    if (markPaid) {
      await _notifications.cancelLoan(loan.id);
    } else {
      final updated = await (_db.select(_db.loans)
            ..where((t) => t.id.equals(loan.id)))
          .getSingle();
      await _notifications.scheduleLoan(updated, enabled: remindersEnabled);
    }
  }

  Future<void> deleteLoan(int loanId) async {
    await _db.transaction(() async {
      await (_db.delete(_db.paymentHistory)
            ..where(
              (t) => t.entityType.equals('loan') & t.entityId.equals(loanId),
            ))
          .go();
      await (_db.delete(_db.loans)..where((t) => t.id.equals(loanId))).go();
    });
    await _notifications.cancelLoan(loanId);
  }

  // --- Bank Accounts ---

  Future<int> saveBankAccount({
    int? id,
    required String bankName,
    required String accountNickname,
    required String accountType,
    required String last4,
    required double currentBalance,
    required String skinId,
  }) async {
    if (id == null) {
      return _db.into(_db.bankAccounts).insert(
            BankAccountsCompanion.insert(
              bankName: bankName.trim(),
              accountNickname: accountNickname.trim(),
              accountType: Value(accountType),
              last4: last4.trim(),
              currentBalance: Value(currentBalance),
              skinId: Value(skinId),
              updatedAt: Value(DateTime.now()),
            ),
          );
    }
    await (_db.update(_db.bankAccounts)..where((t) => t.id.equals(id))).write(
      BankAccountsCompanion(
        bankName: Value(bankName.trim()),
        accountNickname: Value(accountNickname.trim()),
        accountType: Value(accountType),
        last4: Value(last4.trim()),
        currentBalance: Value(currentBalance),
        skinId: Value(skinId),
        updatedAt: Value(DateTime.now()),
      ),
    );
    return id;
  }

  Future<void> updateBankBalance(int accountId, double newBalance) async {
    await (_db.update(_db.bankAccounts)..where((t) => t.id.equals(accountId)))
        .write(
      BankAccountsCompanion(
        currentBalance: Value(newBalance),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteBankAccount(int accountId) async {
    await (_db.delete(_db.bankAccounts)..where((t) => t.id.equals(accountId)))
        .go();
  }

  // --- Sample / Clear / Reminders ---

  Future<void> loadSampleData({required bool remindersEnabled}) async {
    await SampleData.seed(_db);
    await syncReminders(enabled: remindersEnabled);
  }

  Future<void> clearAllData() async {
    await _db.transaction(() async {
      await _db.delete(_db.smsSyncCheckpoints).go();
      await _db.delete(_db.aiMessages).go();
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
    await _notifications.syncAll(
      cards: cards,
      loans: loans,
      enabled: enabled,
    );
  }

  // --- Encrypted Backup Serialization (v4, backward-compatible with v1..v3) ---

  Future<Map<String, dynamic>> exportSnapshot() async {
    final cards = await _db.select(_db.creditCards).get();
    final banks = await _db.select(_db.bankAccounts).get();
    final loans = await _db.select(_db.loans).get();
    final history = await _db.select(_db.paymentHistory).get();
    final stmts = await _db.select(_db.statements).get();
    final stmtTxs = await _db.select(_db.statementTransactions).get();
    final cardTxs = await _db.select(_db.cardTransactions).get();

    return {
      'app': 'Folio',
      'exportedAt': DateTime.now().toIso8601String(),
      'schemaVersion': 4,
      'bankAccounts': banks
          .map(
            (b) => {
              'id': b.id,
              'bankName': b.bankName,
              'accountNickname': b.accountNickname,
              'accountType': b.accountType,
              'last4': b.last4,
              'currentBalance': b.currentBalance,
              'skinId': b.skinId,
              'updatedAt': b.updatedAt.toIso8601String(),
            },
          )
          .toList(),
      'creditCards': cards
          .map(
            (c) => {
              'id': c.id,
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
              'lenderName': l.lenderName,
              'loanName': l.loanName,
              'loanType': l.loanType,
              'emiAmount': l.emiAmount,
              'emiDay': l.emiDay,
              'totalEmis': l.totalEmis,
              'paidEmis': l.paidEmis,
              'linkedBankAccountId': l.linkedBankAccountId,
              'isPaidThisMonth': l.isPaidThisMonth,
              'skinId': l.skinId,
              'createdAt': l.createdAt.toIso8601String(),
            },
          )
          .toList(),
      'paymentHistory': history
          .map(
            (h) => {
              'entityType': h.entityType,
              'entityId': h.entityId,
              'amount': h.amount,
              'paidAt': h.paidAt.toIso8601String(),
              'note': h.note,
            },
          )
          .toList(),
      'statements': stmts
          .map(
            (s) => {
              'id': s.id,
              'cardId': s.cardId,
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
              'isEmiInstallment': t.isEmiInstallment,
              'createdAt': t.createdAt.toIso8601String(),
            },
          )
          .toList(),
    };
  }

  Future<void> importSnapshot(
    Map<String, dynamic> snapshot, {
    required bool remindersEnabled,
  }) async {
    final banksRaw = (snapshot['bankAccounts'] as List?) ?? const [];
    final cardsRaw = (snapshot['creditCards'] as List?) ?? const [];
    final loansRaw = (snapshot['loans'] as List?) ?? const [];
    final historyRaw = (snapshot['paymentHistory'] as List?) ?? const [];
    final stmtsRaw = (snapshot['statements'] as List?) ?? const [];
    final stmtTxsRaw =
        (snapshot['statementTransactions'] as List?) ?? const [];
    final cardTxsRaw = (snapshot['cardTransactions'] as List?) ?? const [];

    await _db.transaction(() async {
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
        final newId = await _db.into(_db.bankAccounts).insert(
              BankAccountsCompanion.insert(
                bankName: m['bankName'] as String,
                accountNickname: m['accountNickname'] as String,
                accountType: Value(m['accountType'] as String? ?? 'Savings'),
                last4: (m['last4'] as String).padLeft(4, '0').substring(0, 4),
                currentBalance:
                    Value((m['currentBalance'] as num?)?.toDouble() ?? 0.0),
                skinId: Value(m['skinId'] as String? ?? 'oceanic_slate'),
                updatedAt: Value(
                  DateTime.tryParse(m['updatedAt'] as String? ?? '') ??
                      DateTime.now(),
                ),
              ),
            );
        if (oldId != null) bankIdMap[oldId] = newId;
      }

      final cardIdMap = <int, int>{};
      for (final raw in cardsRaw) {
        final m = Map<String, dynamic>.from(raw as Map);
        final oldId = m['id'] as int?;
        final newId = await _db.into(_db.creditCards).insert(
              CreditCardsCompanion.insert(
                bankName: m['bankName'] as String,
                cardName: m['cardName'] as String,
                network: Value(CardNetwork.normalizeLabel(m['network'] as String?)),
                last4: (m['last4'] as String).padLeft(4, '0').substring(0, 4),
                creditLimit:
                    Value((m['creditLimit'] as num?)?.toDouble() ?? 0.0),
                availableLimit:
                    Value((m['availableLimit'] as num?)?.toDouble()),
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
                isPaidThisCycle:
                    Value(m['isPaidThisCycle'] as bool? ?? false),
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
        final newId = await _db.into(_db.loans).insert(
              LoansCompanion.insert(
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
                isPaidThisMonth:
                    Value(m['isPaidThisMonth'] as bool? ?? false),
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
        final mappedId =
            type == 'loan' ? loanIdMap[oldEntityId] : cardIdMap[oldEntityId];
        if (mappedId == null) continue;
        await _db.into(_db.paymentHistory).insert(
              PaymentHistoryCompanion.insert(
                entityType: type,
                entityId: mappedId,
                amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
                paidAt: Value(
                  DateTime.tryParse(m['paidAt'] as String? ?? '') ??
                      DateTime.now(),
                ),
                note: Value(m['note'] as String? ?? ''),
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
        final newStmtId = await _db.into(_db.statements).insert(
              StatementsCompanion.insert(
                cardId: newCardId,
                billingMonth: m['billingMonth'] as String? ?? '2026-01',
                statementDate:
                    DateTime.tryParse(m['statementDate'] as String? ?? '') ??
                        DateTime.now(),
                dueDate: DateTime.tryParse(m['dueDate'] as String? ?? '') ??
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
                totalSpend:
                    Value((m['totalSpend'] as num?)?.toDouble() ?? 0.0),
                totalCredits:
                    Value((m['totalCredits'] as num?)?.toDouble() ?? 0.0),
                totalFees: Value((m['totalFees'] as num?)?.toDouble() ?? 0.0),
                previousDues: Value((m['previousDues'] as num?)?.toDouble()),
                paymentsCredits:
                    Value((m['paymentsCredits'] as num?)?.toDouble()),
                purchasesDebit:
                    Value((m['purchasesDebit'] as num?)?.toDouble()),
                financeCharges:
                    Value((m['financeCharges'] as num?)?.toDouble()),
                availableCreditLimit:
                    Value((m['availableCreditLimit'] as num?)?.toDouble()),
                availableCashLimit:
                    Value((m['availableCashLimit'] as num?)?.toDouble()),
                rewardPoints: Value((m['rewardPoints'] as num?)?.toInt()),
                parsedAt: Value(
                  DateTime.tryParse(m['parsedAt'] as String? ?? '') ??
                      DateTime.now(),
                ),
              ),
            );
        if (oldId != null) stmtIdMap[oldId] = newStmtId;
      }

      for (final raw in stmtTxsRaw) {
        final m = Map<String, dynamic>.from(raw as Map);
        final oldStmtId = (m['statementId'] as num?)?.toInt();
        final oldCardId = (m['cardId'] as num?)?.toInt();
        final newStmtId = oldStmtId != null ? stmtIdMap[oldStmtId] : null;
        final newCardId = oldCardId != null ? cardIdMap[oldCardId] : null;
        if (newStmtId == null || newCardId == null) continue;
        await _db.into(_db.statementTransactions).insert(
              StatementTransactionsCompanion.insert(
                statementId: newStmtId,
                cardId: newCardId,
                txDate: DateTime.tryParse(m['txDate'] as String? ?? '') ??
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

      for (final raw in cardTxsRaw) {
        final m = Map<String, dynamic>.from(raw as Map);
        final oldCardId = (m['cardId'] as num?)?.toInt();
        final newCardId = oldCardId != null ? cardIdMap[oldCardId] : null;
        if (newCardId == null) continue;
        final oldStmtId = (m['statementId'] as num?)?.toInt();
        final newStmtId = oldStmtId != null ? stmtIdMap[oldStmtId] : null;
        await _db.into(_db.cardTransactions).insert(
              CardTransactionsCompanion.insert(
                cardId: newCardId,
                statementId: Value(newStmtId),
                txDate: DateTime.tryParse(m['txDate'] as String? ?? '') ??
                    DateTime.now(),
                merchant: m['merchant'] as String? ?? 'Transaction',
                amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
                isCredit: Value(m['isCredit'] as bool? ?? false),
                category: Value(m['category'] as String? ?? 'Other'),
                source: Value(m['source'] as String? ?? 'manual'),
                isFlaggedFee: Value(m['isFlaggedFee'] as bool? ?? false),
                flagReason: Value(m['flagReason'] as String? ?? ''),
                isEmiInstallment:
                    Value(m['isEmiInstallment'] as bool? ?? false),
                createdAt: Value(
                  DateTime.tryParse(m['createdAt'] as String? ?? '') ??
                      DateTime.now(),
                ),
              ),
            );
      }
    });

    await syncReminders(enabled: remindersEnabled);
  }
}
