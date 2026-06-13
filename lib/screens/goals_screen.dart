import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Savings goals')),
      body: s.goals.isEmpty
          ? const EmptyState(
              icon: Icons.savings_outlined,
              message: 'No goals yet.\nTap + to start saving toward something.')
          : ListView(
              padding: const EdgeInsets.only(bottom: 90),
              children: s.goals.map((g) {
                final pct = (g.progress * 100).toStringAsFixed(0);
                return Card(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            RoundIcon(icon: Icons.flag, color: g.color),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(g.name,
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700)),
                                  if (g.deadline != null)
                                    Text(
                                        'by ${g.deadline!.year}-${g.deadline!.month.toString().padLeft(2, '0')}-${g.deadline!.day.toString().padLeft(2, '0')}',
                                        style: TextStyle(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .outline)),
                                ],
                              ),
                            ),
                            Text('$pct%',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: g.color)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ProgressBar(value: g.progress, color: g.color),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                                '${s.currency.formatBase(g.savedAmount)} / ${s.currency.formatBase(g.targetAmount)}'),
                            Row(
                              children: [
                                OutlinedButton(
                                  onPressed: () =>
                                      _contribute(context, s, g, false),
                                  child: const Text('Withdraw'),
                                ),
                                const SizedBox(width: 8),
                                FilledButton(
                                  onPressed: () =>
                                      _contribute(context, s, g, true),
                                  child: const Text('Add'),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => _edit(context, s, g),
                            child: const Text('Edit'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _edit(context, s, null),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _contribute(BuildContext context, AppState s, Goal g, bool add) {
    final controller = TextEditingController();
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
            Text('${add ? 'Add to' : 'Withdraw from'} ${g.name}',
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Amount'),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: () {
                  final v = double.tryParse(controller.text.trim());
                  if (v == null || v <= 0) return;
                  s.contributeToGoal(g, add ? v : -v);
                  Navigator.pop(ctx);
                },
                child: const Text('Confirm'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _edit(BuildContext context, AppState s, Goal? existing) {
    final name = TextEditingController(text: existing?.name ?? '');
    final target = TextEditingController(
        text: existing == null ? '' : existing.targetAmount.toStringAsFixed(2));
    DateTime? deadline = existing?.deadline;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(existing == null ? 'New goal' : 'Edit goal',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: target,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Target amount'),
              ),
              const SizedBox(height: 4),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_outlined),
                title: Text(deadline == null
                    ? 'No deadline'
                    : 'Deadline: ${deadline!.year}-${deadline!.month.toString().padLeft(2, '0')}-${deadline!.day.toString().padLeft(2, '0')}'),
                trailing: deadline == null
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setSheet(() => deadline = null),
                      ),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: deadline ?? DateTime.now(),
                    firstDate: DateTime(2010),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setSheet(() => deadline = picked);
                },
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (existing != null)
                    TextButton(
                      onPressed: () {
                        s.deleteGoal(existing.id);
                        Navigator.pop(ctx);
                      },
                      child: const Text('Delete'),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () {
                      final t = double.tryParse(target.text.trim());
                      if (name.text.trim().isEmpty || t == null || t <= 0) {
                        return;
                      }
                      s.saveGoal(Goal(
                        id: existing?.id ?? s.newId(),
                        name: name.text.trim(),
                        targetAmount: t,
                        savedAmount: existing?.savedAmount ?? 0,
                        colorValue: existing?.colorValue ?? 0xFF10B981,
                        deadline: deadline,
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
      ),
    );
  }
}
