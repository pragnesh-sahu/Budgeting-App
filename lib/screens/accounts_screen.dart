import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/currency_service.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Accounts')),
      body: s.accounts.isEmpty
          ? const EmptyState(
              icon: Icons.account_balance_wallet_outlined,
              message: 'No accounts yet.')
          : ListView(
              padding: const EdgeInsets.only(bottom: 90),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Card(
                    child: ListTile(
                      title: const Text('Total net worth'),
                      subtitle: Text('in ${s.currency.baseCurrency}'),
                      trailing: Text(
                        s.currency.formatBase(s.netWorthInBase()),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ),
                const SectionHeader('Your accounts'),
                ...s.accounts.map((a) {
                  final bal = s.accountBalance(a);
                  return ListTile(
                    leading: RoundIcon(icon: a.icon, color: a.color),
                    title: Text(a.name,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(a.currency),
                    trailing: Text(
                      s.currency.format(bal, a.currency),
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: bal < 0 ? const Color(0xFFEF4444) : null),
                    ),
                    onTap: () => _edit(context, s, a),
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

  void _edit(BuildContext context, AppState s, Account? existing) {
    final name = TextEditingController(text: existing?.name ?? '');
    final opening = TextEditingController(
        text: existing == null ? '0' : existing.openingBalance.toStringAsFixed(2));
    String currencyCode = existing?.currency ?? s.currency.baseCurrency;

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
              Text(existing == null ? 'New account' : 'Edit account',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: opening,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration:
                    const InputDecoration(labelText: 'Opening balance'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: currencyCode,
                decoration: const InputDecoration(labelText: 'Currency'),
                items: CurrencyService.commonCurrencies
                    .map((c) =>
                        DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) =>
                    setSheet(() => currencyCode = v ?? currencyCode),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (existing != null)
                    TextButton(
                      onPressed: () {
                        s.deleteAccount(existing.id);
                        Navigator.pop(ctx);
                      },
                      child: const Text('Delete'),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () {
                      if (name.text.trim().isEmpty) return;
                      s.saveAccount(Account(
                        id: existing?.id ?? s.newId(),
                        name: name.text.trim(),
                        currency: currencyCode,
                        openingBalance:
                            double.tryParse(opening.text.trim()) ?? 0,
                        colorValue: existing?.colorValue ?? 0xFF3B82F6,
                        iconCodePoint: existing?.iconCodePoint ?? 0xe19c,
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
