import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final now = DateTime.now();
    final expenseCats = s.categoriesOfType(CategoryType.expense);

    double totalBudget = 0;
    double totalSpent = 0;
    for (final c in expenseCats) {
      final b = s.budgetForCategory(c.id);
      if (b != null) {
        totalBudget += b.amount;
        totalSpent += s.spentForCategory(c.id, now);
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Budgets')),
      body: ListView(
        children: [
          if (totalBudget > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('This month',
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.outline)),
                      const SizedBox(height: 6),
                      Text(
                        '${s.currency.formatBase(totalSpent)} of ${s.currency.formatBase(totalBudget)}',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      ProgressBar(
                        value: totalBudget == 0 ? 0 : totalSpent / totalBudget,
                        color: totalSpent > totalBudget
                            ? const Color(0xFFEF4444)
                            : Theme.of(context).colorScheme.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SectionHeader('Category budgets'),
          if (expenseCats.isEmpty)
            const EmptyState(
                icon: Icons.pie_chart_outline,
                message: 'Add expense categories first.')
          else
            ...expenseCats.map((c) {
              final b = s.budgetForCategory(c.id);
              final spent = s.spentForCategory(c.id, now);
              final limit = b?.amount ?? 0;
              final over = limit > 0 && spent > limit;
              return ListTile(
                leading: RoundIcon(icon: c.icon, color: c.color),
                title: Text(c.name,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: limit > 0
                    ? Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: ProgressBar(
                          value: limit == 0 ? 0 : spent / limit,
                          color: over ? const Color(0xFFEF4444) : c.color,
                        ),
                      )
                    : const Text('No budget set'),
                trailing: Text(
                  limit > 0
                      ? '${s.currency.formatBase(spent)} / ${s.currency.formatBase(limit)}'
                      : 'Set',
                  style: TextStyle(
                      color: over ? const Color(0xFFEF4444) : null,
                      fontWeight: FontWeight.w600),
                ),
                onTap: () => _editBudget(context, s, c, b),
              );
            }),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  void _editBudget(
      BuildContext context, AppState s, CategoryModel c, Budget? existing) {
    final controller = TextEditingController(
        text: existing == null ? '' : existing.amount.toStringAsFixed(2));
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Monthly budget · ${c.name}',
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Limit'),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (existing != null)
                  TextButton(
                    onPressed: () {
                      s.deleteBudget(existing.id);
                      Navigator.pop(ctx);
                    },
                    child: const Text('Remove'),
                  ),
                const Spacer(),
                FilledButton(
                  onPressed: () {
                    final v = double.tryParse(controller.text.trim());
                    if (v == null || v <= 0) return;
                    s.saveBudget(Budget(
                      id: existing?.id ?? s.newId(),
                      categoryId: c.id,
                      amount: v,
                    ));
                    Navigator.pop(ctx);
                  },
                  child: const Text('Save'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
