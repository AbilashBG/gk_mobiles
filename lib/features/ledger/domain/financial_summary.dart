import 'ledger_entry.dart';

class FinancialSummary {
  const FinancialSummary({
    required this.productSalesCents,
    required this.serviceIncomeCents,
    required this.productCostCents,
    required this.serviceCostCents,
    required this.expensesCents,
    required this.cashReceivedCents,
    required this.pendingServiceCents,
    required this.productUnitsSold,
  });

  final int productSalesCents;
  final int serviceIncomeCents;
  final int productCostCents;
  final int serviceCostCents;
  final int expensesCents;
  final int cashReceivedCents;
  final int pendingServiceCents;
  final int productUnitsSold;

  int get totalRevenueCents => productSalesCents + serviceIncomeCents;

  int get grossProfitCents =>
      productSalesCents -
      productCostCents +
      serviceIncomeCents -
      serviceCostCents;

  int get netProfitCents => grossProfitCents - expensesCents;

  int get netLossCents => netProfitCents < 0 ? -netProfitCents : 0;

  factory FinancialSummary.calculate(
    Iterable<LedgerEntry> entries, {
    DateTime? start,
    DateTime? end,
  }) {
    var productSales = 0;
    var serviceIncome = 0;
    var productCost = 0;
    var serviceCost = 0;
    var expenses = 0;
    var received = 0;
    var pendingServices = 0;
    var productUnits = 0;

    for (final entry in entries) {
      final day = DateTime(
        entry.occurredAt.year,
        entry.occurredAt.month,
        entry.occurredAt.day,
      );
      if (start != null && day.isBefore(_dateOnly(start))) continue;
      if (end != null && day.isAfter(_dateOnly(end))) continue;

      if (entry.type == TransactionType.expense) {
        expenses += entry.amountCents;
        continue;
      }

      received += entry.paidCents;
      if (entry.incomeKind == IncomeKind.service) {
        serviceIncome += entry.amountCents;
        serviceCost += entry.unitCostCents * entry.quantity;
        pendingServices += entry.pendingCents;
      } else {
        productSales += entry.amountCents;
        productCost += entry.unitCostCents * entry.quantity;
        productUnits += entry.quantity;
      }
    }

    return FinancialSummary(
      productSalesCents: productSales,
      serviceIncomeCents: serviceIncome,
      productCostCents: productCost,
      serviceCostCents: serviceCost,
      expensesCents: expenses,
      cashReceivedCents: received,
      pendingServiceCents: pendingServices,
      productUnitsSold: productUnits,
    );
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}
