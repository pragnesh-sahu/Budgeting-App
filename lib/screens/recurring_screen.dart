import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class RecurringScreen extends StatelessWidget {
  const RecurringScreen({super.key});

  String _freqLabel(Frequency f) {
    switch (f) {
      case Frequency.daily:
        return 'Daily';
      case Frequency.weekly:
        return 'Weekly';
      case Frequency.monthly:
        return 'Monthly';
      case Frequency.yearly:
        return 'Yearly';
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Recurring')),
      body: s.recurrings.isEmpty
          ? const EmptyState(
              icon: Icons.event_repeat_outlined,
              message:
                  'No recurring bills or subscriptions yet.\nTap + to add one.')
          : ListView(
              children: [
                const SectionHeader('Scheduled'),
                ...s.recurrings.map((r) {
                  final cat = s.categoryById(r.categoryId);
                  final acc = s.accountById(r.accountId);
                  final code = acc?.currency ?? s.currency.baseCurrency;
                  final isIncome = r.type == TxnType.income;
                  return ListTile(
                    leading: RoundIcon(
                        icon: cat?.icon ?? Icons.event_repeat,
                        color: r.active
                            ? (cat?.color ?? Theme.of(context).colorScheme.primary)
                            : Colors.grey),
                    title: Text(
                        r.note.isEmpty ? (cat?.name ?? 'Recurring') : r.note,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                        '${_freqLabel(r.frequency)} · next ${r.nextDate.year}-${r.nextDate.month.toString().padLeft(2, '0')}-${r.nextDate.day.toString().padLeft(2, '0')}'),
                    trailing: Text(
                      '${isIncome ? '+' : '-'}${s.currency.format(r.amount, code)}',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: isIncome
                              ? const Color(0xFF10B981)
                              : const Color(0xFFEF4444)),
                    ),
                    onTap: () => _edit(context, s, r),
                  );
                }),
                const SizedBox(height: 40),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _edit(context, s, null),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _edit(BuildContext context, AppState s, Recurring? existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _RecurringSheet(existing: existing),
    );
  }
}

class _RecurringSheet extends StatefulWidget {
  final Recurring? existing;
  const _RecurringSheet({this.existing});

  @override
  State<_RecurringSheet> createState() => _RecurringSheetState();
}

class _RecurringSheetState extends State<_RecurringSheet> {
  late TextEditingController _amount;
  late TextEditingController _note;
  late TxnType _type;
  late Frequency _freq;
  String? _accountId;
  String? _categoryId;
  late DateTime _next;
  bool _active = true;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _amount = TextEditingController(
        text: e == null ? '' : e.amount.toStringAsFixed(2));
    _note = TextEditingController(text: e?.note ?? '');
    _type = e?.type ?? TxnType.expense;
    _freq = e?.frequency ?? Frequency.monthly;
    _accountId = e?.accountId;
    _categoryId = e?.categoryId;
    _next = e?.nextDate ?? DateTime.now().add(const Duration(days: 1));
    _active = e?.active ?? true;
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final cats = _type == TxnType.income
        ? s.categoriesOfType(CategoryType.income)
        : s.categoriesOfType(CategoryType.expense);
    return Padding(
      padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.existing == null ? 'New recurring' : 'Edit recurring',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            SegmentedButton<TxnType>(
              segments: const [
                ButtonSegment(value: TxnType.expense, label: Text('Expense')),
                ButtonSegment(value: TxnType.income, label: Text('Income')),
              ],
              selected: {_type},
              onSelectionChanged: (v) => setState(() {
                _type = v.first;
                _categoryId = null;
              }),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amount,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Amount'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              decoration: const InputDecoration(labelText: 'Name / note'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _accountId ??
                  (s.accounts.isNotEmpty ? s.accounts.first.id : null),
              decoration: const InputDecoration(labelText: 'Account'),
              items: s.accounts
                  .map((a) =>
                      DropdownMenuItem(value: a.id, child: Text(a.name)))
                  .toList(),
              onChanged: (v) => setState(() => _accountId = v),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _categoryId,
              decoration: const InputDecoration(labelText: 'Category'),
              items: cats
                  .map((c) =>
                      DropdownMenuItem(value: c.id, child: Text(c.name)))
                  .toList(),
              onChanged: (v) => setState(() => _categoryId = v),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<Frequency>(
              value: _freq,
              decoration: const InputDecoration(labelText: 'Frequency'),
              items: Frequency.values
                  .map((f) => DropdownMenuItem(
                      value: f,
                      child: Text(f.toString().split('.').last)))
                  .toList(),
              onChanged: (v) => setState(() => _freq = v ?? Frequency.monthly),
            ),
            const SizedBox(height: 4),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event),
              title: Text(
                  'Next: ${_next.year}-${_next.month.toString().padLeft(2, '0')}-${_next.day.toString().padLeft(2, '0')}'),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _next,
                  firstDate: DateTime(2010),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => _next = picked);
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Active'),
              value: _active,
              onChanged: (v) => setState(() => _active = v),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (widget.existing != null)
                  TextButton(
                    onPressed: () {
                      s.deleteRecurring(widget.existing!.id);
                      Navigator.pop(context);
                    },
                    child: const Text('Delete'),
                  ),
                const Spacer(),
                FilledButton(
                  onPressed: () {
                    final v = double.tryParse(_amount.text.trim());
                    if (v == null || v <= 0) return;
                    final accId = _accountId ??
                        (s.accounts.isNotEmpty ? s.accounts.first.id : null);
                    if (accId == null) return;
                    s.saveRecurring(Recurring(
                      id: widget.existing?.id ?? s.newId(),
                      accountId: accId,
                      categoryId: _categoryId,
                      type: _type,
                      amount: v,
                      note: _note.text.trim(),
                      frequency: _freq,
                      nextDate: _next,
                      active: _active,
                    ));
                    Navigator.pop(context);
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
