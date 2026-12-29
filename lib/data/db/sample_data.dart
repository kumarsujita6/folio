import '../../features/cards/domain/billing_cycle_utils.dart';

import 'package:drift/drift.dart';

import 'app_database.dart';

/// Realistic, anonymized sample dataset showcasing all features & skins.
/// Strictly uses fake last-4 digits only.
abstract final class SampleData {
  static Future<void> seed(AppDatabase db) async {
    final now = DateTime.now();

    // Bank accounts first so loans can link via FK.
    final hdfcBankId = await db
        .into(db.bankAccounts)
        .insert(
          BankAccountsCompanion.insert(
            bankName: 'HDFC Bank',
            accountNickname: 'Primary Salary',
            accountType: const Value('Salary'),
            last4: '4821',
            currentBalance: const Value(142500),
            skinId: const Value('royal_sapphire'),
            updatedAt: Value(now),
          ),
        );

    final sbiBankId = await db
        .into(db.bankAccounts)
        .insert(
          BankAccountsCompanion.insert(
            bankName: 'SBI',
            accountNickname: 'Emergency Savings',
            accountType: const Value('Savings'),
            last4: '9034',
            currentBalance: const Value(84000),
            skinId: const Value('oceanic_slate'),
            updatedAt: Value(now),
          ),
        );

    await db
        .into(db.bankAccounts)
        .insert(
          BankAccountsCompanion.insert(
            bankName: 'Federal Bank',
            accountNickname: 'Everyday Spend',
            accountType: const Value('Savings'),
            last4: '3107',
            currentBalance: const Value(18600),
            skinId: const Value('emerald_carbon'),
            updatedAt: Value(now),
          ),
        );

    // Helper: pick due day offsets relative to today so Red/Amber/Normal/Paid
    // urgency badges all shine immediately on first launch!
    int dayOffset(int days) {
      final d = now.add(Duration(days: days));
      return d.day.clamp(1, 28);
    }

    final c1 = await db
        .into(db.creditCards)
        .insert(
          CreditCardsCompanion.insert(
            bankName: 'HDFC',
            cardName: 'Infinia Reserve',
            network: const Value('Visa'),
            last4: '4682',
            creditLimit: const Value(800000),
            statementDay: dayOffset(-15),
            dueDay: dayOffset(2), // Critical (Red <= 3 days)
            totalDue: const Value(48250),
            minDue: const Value(2410),
            paidAmount: const Value(0),
            isPaidThisCycle: const Value(false),
            skinId: const Value('brushed_obsidian'),
            sortOrder: const Value(0),
            createdAt: Value(now),
          ),
        );

    await db
        .into(db.creditCards)
        .insert(
          CreditCardsCompanion.insert(
            bankName: 'Axis',
            cardName: 'Burgundy Silk',
            network: const Value('Mastercard'),
            last4: '7194',
            creditLimit: const Value(450000),
            statementDay: dayOffset(-12),
            dueDay: dayOffset(5), // Warning (Amber <= 7 days)
            totalDue: const Value(26800),
            minDue: const Value(1340),
            paidAmount: const Value(5000),
            isPaidThisCycle: const Value(false),
            skinId: const Value('crimson_silk'),
            sortOrder: const Value(1),
            createdAt: Value(now),
          ),
        );

    await db
        .into(db.creditCards)
        .insert(
          CreditCardsCompanion.insert(
            bankName: 'ICICI',
            cardName: 'Coral Rewards',
            network: const Value('RuPay'),
            last4: '5510',
            creditLimit: const Value(250000),
            statementDay: dayOffset(-8),
            dueDay: dayOffset(11), // Normal
            totalDue: const Value(14320),
            minDue: const Value(720),
            paidAmount: const Value(0),
            isPaidThisCycle: const Value(false),
            skinId: const Value('terracotta_glow'),
            sortOrder: const Value(2),
            createdAt: Value(now),
          ),
        );

    await db
        .into(db.creditCards)
        .insert(
          CreditCardsCompanion.insert(
            bankName: 'SBI',
            cardName: 'Cashback Elite',
            network: const Value('Visa'),
            last4: '8823',
            creditLimit: const Value(300000),
            statementDay: dayOffset(-20),
            dueDay: dayOffset(14),
            totalDue: const Value(19400),
            minDue: const Value(970),
            paidAmount: const Value(19400),
            isPaidThisCycle: const Value(true),
            skinId: const Value('oceanic_slate'),
            sortOrder: const Value(3),
            createdAt: Value(now),
          ),
        );

    await db
        .into(db.creditCards)
        .insert(
          CreditCardsCompanion.insert(
            bankName: 'Amex',
            cardName: 'Gold Charge',
            network: const Value('Amex'),
            last4: '1009',
            creditLimit: const Value(500000),
            statementDay: dayOffset(-6),
            dueDay: dayOffset(18),
            totalDue: const Value(9850),
            minDue: const Value(9850),
            paidAmount: const Value(0),
            isPaidThisCycle: const Value(false),
            skinId: const Value('matte_gold'),
            sortOrder: const Value(4),
            createdAt: Value(now),
          ),
        );

    await db
        .into(db.creditCards)
        .insert(
          CreditCardsCompanion.insert(
            bankName: 'HDFC',
            cardName: 'Diners Club Black',
            network: const Value('Diners Club'),
            last4: '6420',
            creditLimit: const Value(650000),
            statementDay: dayOffset(-10),
            dueDay: dayOffset(9),
            totalDue: const Value(16400),
            minDue: const Value(820),
            paidAmount: const Value(0),
            isPaidThisCycle: const Value(false),
            skinId: const Value('arctic_silver'),
            sortOrder: const Value(5),
            createdAt: Value(now),
          ),
        );

    // Loans & EMIs
    await db
        .into(db.loans)
        .insert(
          LoansCompanion.insert(
            lenderName: 'HDFC Home Loans',
            loanName: 'Residence Mortgage',
            loanType: const Value('Home'),
            emiAmount: const Value(42500),
            emiDay: dayOffset(3),
            totalEmis: 240,
            paidEmis: const Value(38),
            linkedBankAccountId: Value(hdfcBankId),
            isPaidThisMonth: const Value(false),
            skinId: const Value('midnight_cyber'),
            createdAt: Value(now),
          ),
        );

    await db
        .into(db.loans)
        .insert(
          LoansCompanion.insert(
            lenderName: 'SBI Auto',
            loanName: 'SUV Car Loan',
            loanType: const Value('Auto'),
            emiAmount: const Value(18900),
            emiDay: dayOffset(10),
            totalEmis: 60,
            paidEmis: const Value(22),
            linkedBankAccountId: Value(sbiBankId),
            isPaidThisMonth: const Value(true),
            skinId: const Value('velvet_violet'),
            createdAt: Value(now),
          ),
        );

    final cards = await db.select(db.creditCards).get();
    for (final c in cards) {
      final date = BillingCycleUtils.lastStatementDate(c.statementDay, now);
      final due = BillingCycleUtils.dueDateForStatement(
        statementDate: date,
        statementDay: c.statementDay,
        dueDay: c.dueDay,
      );
      await (db.update(db.creditCards)..where((r) => r.id.equals(c.id))).write(
        CreditCardsCompanion(
          activeStatementDate: Value(date),
          activeDueDate: Value(due),
          billSource: const Value('manual'),
        ),
      );
      if (c.paidAmount > 0) {
        await db
            .into(db.paymentHistory)
            .insert(
              PaymentHistoryCompanion.insert(
                entityType: 'card',
                entityId: c.id,
                amount: c.paidAmount,
                cycleAt: Value(date),
                paidAt: Value(now),
                note: const Value('Demo payment'),
              ),
            );
      }
    }
    await (db.update(db.loans)..where((l) => l.isPaidThisMonth)).write(
      LoansCompanion(paidMonth: Value(now.year * 100 + now.month)),
    );
    const categories = [
      'Groceries',
      'Dining',
      'Travel',
      'Shopping',
      'Utilities',
      'Fees',
    ];
    const shops = [
      'Market Square',
      'Banyan Cafe',
      'Coastal Rail',
      'Studio North',
      'City Energy',
      'Forex fee',
    ];
    for (int i = 0; i < 6; i++) {
      final date = DateTime(now.year, now.month - i, 1);
      if (i > 0 &&
          !cards.any(
            (c) =>
                c.id == c1 &&
                BillingCycleUtils.lastStatementDate(
                      c.statementDay,
                      now,
                    ).month ==
                    date.month,
          )) {
        await db
            .into(db.cardBillingCycles)
            .insert(
              CardBillingCyclesCompanion.insert(
                cardId: c1,
                statementDate: date,
                dueDate: date.add(const Duration(days: 18)),
                billedPaise: 2410000 + (i * 1399897) % 3100000,
                minimumPaise: 140000,
                source: 'manual',
              ),
            );
      }
      for (int j = 0; j < 6; j++) {
        await db
            .into(db.cardTransactions)
            .insert(
              CardTransactionsCompanion.insert(
                cardId: cards[j].id,
                merchant: shops[j],
                category: Value(categories[j]),
                isFlaggedFee: Value(j == 5),
                txDate: i == 0
                    ? now
                    : DateTime(date.year, date.month, 3 + j * 4),
                amount: j == 5
                    ? 120.50 + i
                    : 1250.0 + (i * 1837 + j * 2873) % 8500,
              ),
            );
      }
    }
  }
}
