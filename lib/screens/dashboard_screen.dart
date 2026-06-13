import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'add_transaction_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final now = DateTime.now();
    final income = s.incomeInMonth(now);
    final expense = s.expenseInMonth(now);
    final recent = s.transactions.take(8).toList();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Overview')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Card(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [scheme.primary, scheme.tertiary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Net worth',
                        style: TextStyle(
                            color: scheme.onPrimary.withOpacity(0.85))),
                    const SizedBox(height: 6),
                    Text(
                      s.currency.formatBase(s.netWorthInBase()),
                      style: TextStyle(
                        color: scheme.onPrimary,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('Across ${s.accounts.length} accounts',
                        style: TextStyle(
                            color: scheme.onPrimary.withOpacity(0.85))),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: _StatTile(
                    label: 'Income (this month)',
                    value: s.currency.formatBase(income),
                    color: const Color(0xFF10B981),
                    icon: Icons.south_west,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatTile(
                    label: 'Spent (this month)',
                    value: s.currency.formatBase(expense),
                    color: const Color(0xFFEF4444),
                    icon: Icons.north_east,
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader('Recent activity'),
          if (recent.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: EmptyState(
                  icon: Icons.receipt_long_outlined,
                  message: 'No transactions yet.\nTap + to add your first one.'),
            )
          else
            ...recent.map((t) => _TxnTile(txn: t)),
          const SizedBox(height: 90),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  const _StatTile(
      {required this.label,
      required this.value,
      required this.color,
      required this.icon});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RoundIcon(icon: icon, color: color, size: 36),
            const SizedBox(height: 10),
            Text(value,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.outline)),
          ],
        ),
      ),
    );
  }
}

class _TxnTile extends StatelessWidget {
  final TxnModel txn;
  const _TxnTile({required this.txn});

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    final cat = s.categoryById(txn.categoryId);
    final acc = s.accountById(txn.accountId);
    final isTransfer = txn.type == TxnType.transfer;
    final isIncome = txn.type == TxnType.income;
    final color = isTransfer
        ? Colors.blueGrey
        : (isIncome ? const Color(0xFF10B981) : const Color(0xFFEF4444));
    final icon = isTransfer
        ? Icons.swap_horiz
        : (cat?.icon ?? (isIncome ? Icons.south_west : Icons.north_east));
    final title = isTransfer
        ? 'Transfer'
        : (cat?.name ?? (isIncome ? 'Income' : 'Expense'));
    final sign = isIncome ? '+' : (isTransfer ? '' : '-');
    final currencyCode = acc?.currency ?? s.currency.baseCurrency;

    return ListTile(
      leading: RoundIcon(icon: icon, color: cat?.color ?? color),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        '${txn.note.isEmpty ? (acc?.name ?? '') : txn.note} · '
        '${txn.date.year}-${txn.date.month.toString().padLeft(2, '0')}-${txn.date.day.toString().padLeft(2, '0')}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        '$sign${s.currency.format(txn.amount, currencyCode)}',
        style: TextStyle(fontWeight: FontWeight.w700, color: color),
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
            builder: (_) => AddTransactionScreen(existing: txn)),
      ),
    );
  }
}
