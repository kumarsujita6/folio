import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/utils/cash_flow_utils.dart';

void main() {
  group('CashFlowSummary', () {
    test('reports covered when bank balances exceed remaining dues with >=15% buffer', () {
      final summary = CashFlowSummary.compute(
        cards: [
          (totalDue: 40000, paidAmount: 10000, isPaid: false), // 30k remaining
          (totalDue: 15000, paidAmount: 15000, isPaid: true), // paid
        ],
        loans: [
          (emiAmount: 20000, isPaid: false, paidEmis: 5, totalEmis: 24), // 20k remaining
          (emiAmount: 10000, isPaid: false, paidEmis: 12, totalEmis: 12), // completed -> ignored
        ],
        bankBalances: [60000, 15000], // 75k total
      );

      expect(summary.totalMonthlyDue, 75000);
      expect(summary.totalMonthlyPaid, 25000);
      expect(summary.totalRemainingDue, 50000);
      expect(summary.totalBankBalance, 75000);
      expect(summary.unpaidCardCount, 1);
      expect(summary.unpaidLoanCount, 1);
      expect(summary.totalUnpaidCount, 2);
      expect(summary.netAfterDues, 25000);
      expect(summary.shortfallAmount, 0);
      expect(summary.paidProgress, closeTo(25000 / 75000, 0.0001));
      expect(summary.status, CashFlowStatus.covered);
    });

    test('reports tight when bank balances cover dues with <15% buffer', () {
      final summary = CashFlowSummary.compute(
        cards: [(totalDue: 10000, paidAmount: 0, isPaid: false)],
        loans: const [],
        bankBalances: [11000], // 10% buffer
      );

      expect(summary.status, CashFlowStatus.tight);
      expect(summary.netAfterDues, 1000);
      expect(summary.shortfallAmount, 0);
    });

    test('reports shortfall when bank balances are below remaining dues', () {
      final summary = CashFlowSummary.compute(
        cards: [(totalDue: 30000, paidAmount: 5000, isPaid: false)],
        loans: [(emiAmount: 15000, isPaid: false, paidEmis: 2, totalEmis: 10)],
        bankBalances: [22000],
      );

      expect(summary.totalRemainingDue, 40000);
      expect(summary.shortfallAmount, 18000);
      expect(summary.netAfterDues, -18000);
      expect(summary.status, CashFlowStatus.shortfall);
    });

    test('handles empty state gracefully', () {
      final summary = CashFlowSummary.compute(
        cards: const [],
        loans: const [],
        bankBalances: const [],
      );

      expect(summary.totalRemainingDue, 0);
      expect(summary.paidProgress, 1.0);
      expect(summary.status, CashFlowStatus.covered);
    });
  });
}
