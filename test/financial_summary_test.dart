import 'package:flutter_test/flutter_test.dart';
import 'package:gk_mobiles/core/utils/money.dart';
import 'package:gk_mobiles/features/ledger/domain/financial_summary.dart';
import 'package:gk_mobiles/features/ledger/domain/ledger_entry.dart';

void main() {
  group('Money', () {
    test('parses decimal input into exact integer paise', () {
      expect(Money.parseCents('1234.5'), 123450);
      expect(Money.formatCents(123450), '₹1234.50');
    });

    test('rejects malformed and over-precision amounts', () {
      expect(() => Money.parseCents('1.234'), throwsFormatException);
      expect(() => Money.parseCents('-3'), throwsFormatException);
    });
  });

  group('FinancialSummary', () {
    final entries = [
      _entry(
        type: TransactionType.income,
        kind: IncomeKind.product,
        amount: 50000,
        paid: 30000,
        cost: 15000,
        quantity: 2,
        date: DateTime(2026, 5, 10),
      ),
      _entry(
        type: TransactionType.income,
        kind: IncomeKind.service,
        amount: 10000,
        paid: 5000,
        cost: 4000,
        date: DateTime(2026, 5, 10),
      ),
      _entry(
        type: TransactionType.expense,
        kind: IncomeKind.product,
        amount: 6000,
        paid: 6000,
        date: DateTime(2026, 5, 10),
      ),
      _entry(
        type: TransactionType.income,
        kind: IncomeKind.product,
        amount: 20000,
        paid: 20000,
        cost: 10000,
        date: DateTime(2026, 5, 11),
      ),
    ];

    test('calculates profit, pending service, and inventory cost once', () {
      final summary = FinancialSummary.calculate(entries);

      expect(summary.totalRevenueCents, 80000);
      expect(summary.grossProfitCents, 36000);
      expect(summary.netProfitCents, 30000);
      expect(summary.netLossCents, 0);
      expect(summary.pendingServiceCents, 5000);
      expect(summary.cashReceivedCents, 55000);
      expect(summary.productUnitsSold, 3);
    });

    test('includes the selected date endpoints and excludes other dates', () {
      final summary = FinancialSummary.calculate(
        entries,
        start: DateTime(2026, 5, 10, 14),
        end: DateTime(2026, 5, 10, 14),
      );

      expect(summary.totalRevenueCents, 60000);
      expect(summary.expensesCents, 6000);
    });

    test('reports net loss as a positive absolute amount', () {
      final summary = FinancialSummary.calculate([
        _entry(
          type: TransactionType.expense,
          kind: IncomeKind.product,
          amount: 1000,
          paid: 1000,
          date: DateTime(2026, 5, 10),
        ),
      ]);

      expect(summary.netProfitCents, -1000);
      expect(summary.netLossCents, 1000);
    });
  });
}

LedgerEntry _entry({
  required TransactionType type,
  required IncomeKind kind,
  required int amount,
  required int paid,
  required DateTime date,
  int cost = 0,
  int quantity = 1,
}) => LedgerEntry(
  type: type,
  incomeKind: kind,
  itemName: 'Test entry',
  category: 'Test',
  quantity: quantity,
  unitCostCents: cost,
  unitPriceCents: amount ~/ quantity,
  amountCents: amount,
  paidCents: paid,
  paymentMethod: 'Cash',
  occurredAt: date,
);
