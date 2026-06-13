import 'package:flutter/material.dart';

import 'accounts_screen.dart';
import 'budgets_screen.dart';
import 'dashboard_screen.dart';
import 'goals_screen.dart';
import 'recurring_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';
import 'transactions_screen.dart';

class HomeShell extends StatefulWidget {
  final ValueNotifier<ThemeMode> themeMode;
  const HomeShell({super.key, required this.themeMode});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const DashboardScreen(),
      const TransactionsScreen(),
      const BudgetsScreen(),
      const ReportsScreen(),
      _MoreScreen(themeMode: widget.themeMode),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Overview'),
          NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Activity'),
          NavigationDestination(
              icon: Icon(Icons.pie_chart_outline),
              selectedIcon: Icon(Icons.pie_chart),
              label: 'Budgets'),
          NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'Reports'),
          NavigationDestination(
              icon: Icon(Icons.more_horiz),
              selectedIcon: Icon(Icons.more_horiz),
              label: 'More'),
        ],
      ),
    );
  }
}

/// Secondary hub for accounts, recurring, goals and settings.
class _MoreScreen extends StatelessWidget {
  final ValueNotifier<ThemeMode> themeMode;
  const _MoreScreen({required this.themeMode});

  @override
  Widget build(BuildContext context) {
    void open(Widget page) => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => page),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: const Text('Accounts'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => open(const AccountsScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.event_repeat_outlined),
            title: const Text('Recurring bills & subscriptions'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => open(const RecurringScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.savings_outlined),
            title: const Text('Savings goals'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => open(const GoalsScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => open(SettingsScreen(themeMode: themeMode)),
          ),
        ],
      ),
    );
  }
}
