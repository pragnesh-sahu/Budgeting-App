import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'add_transaction_screen.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final txns = s.transactions;

    final groups = <String, List<TxnModel>>{};
    for (final t in txns) {
      groups.putIfAbsent(_dayKey(t.date), () => []).add(t);
    }
    final keys = groups.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: txns.isEmpty
          ? const EmptyState(
              icon: Icons.receipt_long_outlined,
              message: 'No transactions yet.')
          : ListView.builder(
              itemCount: keys.length,
              itemBuilder: (context, i) {
                final key = keys[i];
                final dayTxns = groups[key]!;
                double dayNet = 0;
                for (final t in dayTxns) {
                  final acc = s.accountById(t.accountId);
                  final v = s.currency
                      .toBase(t.amount, acc?.currency ?? s.currency.baseCurrency);
                  if (t.type == TxnType.income) dayNet += v;
                  if (t.type == TxnType.expense) dayNet -= v;
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(key,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700)),
                          Text(s.currency.formatBase(dayNet),
                              style: TextStyle(
                                  color: dayNet >= 0
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFFEF4444),
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    ...dayTxns.map((t) => _Row(txn: t)),
                  ],
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final TxnModel txn;
  const _Row({required this.txn});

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
    final title = isTransfer
        ? 'Transfer → ${s.accountById(txn.toAccountId)?.name ?? ''}'
        : (cat?.name ?? (isIncome ? 'Income' : 'Expense'));
    final sign = isIncome ? '+' : (isTransfer ? '' : '-');
    final code = acc?.currency ?? s.currency.baseCurrency;

    return Dismissible(
      key: ValueKey(txn.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: const Color(0xFFEF4444),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => s.deleteTransaction(txn.id),
      child: ListTile(
        leading: RoundIcon(
            icon: isTransfer
                ? Icons.swap_horiz
                : (cat?.icon ?? Icons.payments_outlined),
            color: cat?.color ?? color),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(txn.note.isEmpty ? (acc?.name ?? '') : txn.note),
        trailing: Text('$sign${s.currency.format(txn.amount, code)}',
            style: TextStyle(color: color, fontWeight: FontWeight.w700)),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => AddTransactionScreen(existing: txn))),
      ),
    );
  }
}
