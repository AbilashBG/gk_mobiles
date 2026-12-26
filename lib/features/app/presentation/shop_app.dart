import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../localization/app_strings.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
import '../../ledger/domain/ledger_entry.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../transactions/presentation/transactions_screen.dart';
import '../../ledger/application/shop_controller.dart';

class ShopApp extends ConsumerWidget {
  const ShopApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    return MaterialApp(
      title: 'GK Mobile Shop',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: Locale(language),
      supportedLocales: const [Locale('en'), Locale('ta')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: ShopShell(strings: AppStrings(language)),
    );
  }
}

class ShopShell extends StatefulWidget {
  const ShopShell({required this.strings, super.key});

  final AppStrings strings;

  @override
  State<ShopShell> createState() => _ShopShellState();
}

class _ShopShellState extends State<ShopShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final titles = [
      widget.strings.dashboard,
      widget.strings.transactions,
      widget.strings.settings,
    ];
    final pages = [
      DashboardScreen(strings: widget.strings),
      TransactionsScreen(strings: widget.strings),
      SettingsScreen(strings: widget.strings),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_selectedIndex]),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '₹',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: pages),
      floatingActionButton: _selectedIndex == 2
          ? null
          : FloatingActionButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                builder: (context) => SafeArea(
                  child: Wrap(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.add_shopping_cart),
                        title: Text(widget.strings.addSale),
                        onTap: () {
                          Navigator.pop(context);
                          TransactionsScreen.openForm(
                            this.context,
                            widget.strings,
                            type: TransactionType.income,
                          );
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.payments_outlined),
                        title: Text(widget.strings.addExpense),
                        onTap: () {
                          Navigator.pop(context);
                          TransactionsScreen.openForm(
                            this.context,
                            widget.strings,
                            type: TransactionType.expense,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              child: const Icon(Icons.add),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.space_dashboard_outlined),
            selectedIcon: const Icon(Icons.space_dashboard),
            label: widget.strings.dashboard,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: widget.strings.transactions,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: widget.strings.settings,
          ),
        ],
      ),
    );
  }
}
