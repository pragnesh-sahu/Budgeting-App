import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';

class AddTransactionScreen extends StatefulWidget {
  final TxnModel? existing;
  const AddTransactionScreen({super.key, this.existing});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  late TxnType _type;
  late TextEditingController _amount;
  late TextEditingController _note;
  String? _accountId;
  String? _toAccountId;
  String? _categoryId;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _type = e?.type ?? TxnType.expense;
    _amount =
        TextEditingController(text: e == null ? '' : e.amount.toStringAsFixed(2));
    _note = TextEditingController(text: e?.note ?? '');
    _accountId = e?.accountId;
    _toAccountId = e?.toAccountId;
    _categoryId = e?.categoryId;
    _date = e?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save(AppState s) {
    final amount = double.tryParse(_amount.text.trim());
    if (amount == null || amount <= 0) {
      _toast('Enter a valid amount');
      return;
    }
    _accountId ??= s.accounts.isNotEmpty ? s.accounts.first.id : null;
    if (_accountId == null) {
      _toast('Create an account first');
      return;
    }
    if (_type == TxnType.transfer) {
      if (_toAccountId == null || _toAccountId == _accountId) {
        _toast('Pick a different destination account');
        return;
      }
    }
    final txn = TxnModel(
      id: widget.existing?.id ?? s.newId(),
      accountId: _accountId!,
      toAccountId: _type == TxnType.transfer ? _toAccountId : null,
      categoryId: _type == TxnType.transfer ? null : _categoryId,
      type: _type,
      amount: amount,
      note: _note.text.trim(),
      date: _date,
    );
    s.saveTransaction(txn);
    Navigator.pop(context);
  }

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final cats = _type == TxnType.income
        ? s.categoriesOfType(CategoryType.income)
        : s.categoriesOfType(CategoryType.expense);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'New Transaction' : 'Edit Transaction'),
        actions: [
          if (widget.existing != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                s.deleteTransaction(widget.existing!.id);
                Navigator.pop(context);
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<TxnType>(
            segments: const [
              ButtonSegment(value: TxnType.expense, label: Text('Expense')),
              ButtonSegment(value: TxnType.income, label: Text('Income')),
              ButtonSegment(value: TxnType.transfer, label: Text('Transfer')),
            ],
            selected: {_type},
            onSelectionChanged: (v) => setState(() {
              _type = v.first;
              _categoryId = null;
            }),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
            decoration: const InputDecoration(labelText: 'Amount'),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _accountId ??
                (s.accounts.isNotEmpty ? s.accounts.first.id : null),
            decoration: InputDecoration(
                labelText: _type == TxnType.transfer ? 'From account' : 'Account'),
            items: s.accounts
                .map((a) => DropdownMenuItem(
                    value: a.id, child: Text('${a.name} (${a.currency})')))
                .toList(),
            onChanged: (v) => setState(() => _accountId = v),
          ),
          if (_type == TxnType.transfer) ...[
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _toAccountId,
              decoration: const InputDecoration(labelText: 'To account'),
              items: s.accounts
                  .map((a) => DropdownMenuItem(
                      value: a.id, child: Text('${a.name} (${a.currency})')))
                  .toList(),
              onChanged: (v) => setState(() => _toAccountId = v),
            ),
          ],
          if (_type != TxnType.transfer) ...[
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _categoryId,
              decoration: const InputDecoration(labelText: 'Category'),
              items: cats
                  .map((c) => DropdownMenuItem(
                        value: c.id,
                        child: Row(
                          children: [
                            Icon(c.icon, color: c.color, size: 18),
                            const SizedBox(width: 8),
                            Text(c.name),
                          ],
                        ),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _categoryId = v),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            decoration: const InputDecoration(labelText: 'Note (optional)'),
          ),
          const SizedBox(height: 16),
          ListTile(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
            tileColor: Theme.of(context)
                .colorScheme
                .surfaceContainerHighest
                .withOpacity(0.4),
            leading: const Icon(Icons.calendar_today_outlined),
            title: Text(
                '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2010),
                lastDate: DateTime(2100),
              );
              if (picked != null) setState(() => _date = picked);
            },
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: () => _save(s),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
