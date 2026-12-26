import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/money.dart';
import '../../app/localization/app_strings.dart';
import '../../ledger/application/shop_controller.dart';
import '../../ledger/domain/financial_summary.dart';
import '../../ledger/domain/ledger_entry.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({required this.strings, super.key});

  final AppStrings strings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(shopControllerProvider);
    return state.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) =>
          Center(child: Text('Unable to load records: $error')),
      data: (shop) {
        final now = DateTime.now();
        final today = FinancialSummary.calculate(
          shop.entries,
          start: now,
          end: now,
        );
        final monthStart = DateTime(now.year, now.month);
        final month = FinancialSummary.calculate(
          shop.entries,
          start: monthStart,
          end: now,
        );
        final weekStart = DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(Duration(days: now.weekday - 1));
        final week = FinancialSummary.calculate(
          shop.entries,
          start: weekStart,
          end: now,
        );
        return LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 850 ? 4 : 2;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              children: [
                Text(
                  DateFormat.yMMMMEEEEd(strings.languageCode).format(now),
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: Colors.black54),
                ),
                const SizedBox(height: 6),
                Text(
                  strings.todayOverview,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                _SummaryGrid(
                  columns: columns,
                  items: [
                    _SummaryItem(
                      strings.sales,
                      today.totalRevenueCents,
                      Icons.trending_up,
                      const Color(0xFF2478C2),
                    ),
                    _SummaryItem(
                      strings.expenses,
                      today.expensesCents,
                      Icons.payments_outlined,
                      const Color(0xFFE18422),
                    ),
                    _SummaryItem(
                      today.netProfitCents < 0
                          ? strings.netLoss
                          : strings.netProfit,
                      today.netProfitCents.abs(),
                      today.netProfitCents < 0
                          ? Icons.trending_down
                          : Icons.savings_outlined,
                      today.netProfitCents < 0
                          ? const Color(0xFFD44848)
                          : const Color(0xFF168354),
                    ),
                    _SummaryItem(
                      strings.cashReceived,
                      today.cashReceivedCents,
                      Icons.account_balance_wallet_outlined,
                      const Color(0xFF5E63B5),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  strings.thisMonth,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                _PeriodCard(
                  revenue: month.totalRevenueCents,
                  expenses: month.expensesCents,
                  profit: month.netProfitCents,
                  strings: strings,
                ),
                const SizedBox(height: 14),
                _DetailGrid(
                  items: [
                    _DetailItem(
                      strings.products,
                      Money.formatCents(today.productSalesCents),
                      Icons.inventory_2_outlined,
                    ),
                    _DetailItem(
                      strings.services,
                      Money.formatCents(today.serviceIncomeCents),
                      Icons.build_outlined,
                    ),
                    _DetailItem(
                      strings.pendingServices,
                      Money.formatCents(
                        FinancialSummary.calculate(shop.entries)
                            .pendingServiceCents,
                      ),
                      Icons.hourglass_bottom,
                    ),
                    _DetailItem(
                      strings.unitsSold,
                      '${today.productUnitsSold}',
                      Icons.shopping_bag_outlined,
                    ),
                    _DetailItem(
                      strings.thisWeek,
                      Money.formatCents(week.netProfitCents),
                      Icons.date_range_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  strings.recentActivity,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                if (shop.entries.isEmpty)
                  _EmptyCard(message: strings.noTransactions)
                else
                  ...shop.entries
                      .take(5)
                      .map((entry) => _RecentEntry(entry: entry)),
              ],
            );
          },
        );
      },
    );
  }
}

class _SummaryItem {
  const _SummaryItem(this.label, this.value, this.icon, this.color);
  final String label;
  final int value;
  final IconData icon;
  final Color color;
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.columns, required this.items});
  final int columns;
  final List<_SummaryItem> items;

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: columns,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    crossAxisSpacing: 10,
    mainAxisSpacing: 10,
    childAspectRatio: columns == 4 ? 1.25 : 1.48,
    children: items
        .map(
          (item) => Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(item.icon, color: item.color),
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      Money.formatCents(item.value),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: item.color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .toList(),
  );
}

class _PeriodCard extends StatelessWidget {
  const _PeriodCard({
    required this.revenue,
    required this.expenses,
    required this.profit,
    required this.strings,
  });
  final int revenue;
  final int expenses;
  final int profit;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _MetricLine(
            label: strings.monthlyRevenue,
            amount: revenue,
            color: const Color(0xFF2478C2),
          ),
          const Divider(height: 20),
          _MetricLine(
            label: strings.monthlyExpenses,
            amount: expenses,
            color: const Color(0xFFE18422),
          ),
          const Divider(height: 20),
          _MetricLine(
            label: profit < 0 ? strings.netLoss : strings.netProfit,
            amount: profit,
            color: profit < 0
                ? const Color(0xFFD44848)
                : const Color(0xFF168354),
          ),
        ],
      ),
    ),
  );
}

class _MetricLine extends StatelessWidget {
  const _MetricLine({
    required this.label,
    required this.amount,
    required this.color,
  });
  final String label;
  final int amount;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label),
      Text(
        Money.formatCents(amount.abs()),
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
    ],
  );
}

class _DetailItem {
  const _DetailItem(this.label, this.value, this.icon);
  final String label;
  final String value;
  final IconData icon;
}

class _DetailGrid extends StatelessWidget {
  const _DetailGrid({required this.items});
  final List<_DetailItem> items;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 10,
    runSpacing: 10,
    children: items
        .map(
          (item) => SizedBox(
            width: (MediaQuery.sizeOf(context).width - 42) / 2,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: Row(
                  children: [
                    Icon(
                      item.icon,
                      size: 19,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        )
        .toList(),
  );
}

class _RecentEntry extends StatelessWidget {
  const _RecentEntry({required this.entry});
  final LedgerEntry entry;

  @override
  Widget build(BuildContext context) {
    final income = entry.type == TransactionType.income;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: income
              ? const Color(0xFFE6F4EC)
              : const Color(0xFFFFF0E0),
          child: Icon(
            income ? Icons.arrow_downward : Icons.arrow_upward,
            color: income ? const Color(0xFF168354) : const Color(0xFFE18422),
          ),
        ),
        title: Text(entry.itemName),
        subtitle: Text(DateFormat.MMMd().format(entry.occurredAt)),
        trailing: Text(
          '${income ? '+' : '-'}${Money.formatCents(entry.amountCents)}',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: income ? const Color(0xFF168354) : const Color(0xFFE18422),
          ),
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Center(child: Text(message, textAlign: TextAlign.center)),
    ),
  );
}
