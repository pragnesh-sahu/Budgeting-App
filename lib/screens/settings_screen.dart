import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/currency_service.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatelessWidget {
  final ValueNotifier<ThemeMode> themeMode;
  const SettingsScreen({super.key, required this.themeMode});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const SectionHeader('Appearance'),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: themeMode,
            builder: (_, mode, __) => Column(
              children: [
                RadioListTile<ThemeMode>(
                  title: const Text('System'),
                  value: ThemeMode.system,
                  groupValue: mode,
                  onChanged: (v) => themeMode.value = v!,
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('Light'),
                  value: ThemeMode.light,
                  groupValue: mode,
                  onChanged: (v) => themeMode.value = v!,
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('Dark'),
                  value: ThemeMode.dark,
                  groupValue: mode,
                  onChanged: (v) => themeMode.value = v!,
                ),
              ],
            ),
          ),
          const SectionHeader('Currency'),
          ListTile(
            leading: const Icon(Icons.attach_money),
            title: const Text('Base currency'),
            subtitle: const Text('Used for totals and net worth'),
            trailing: DropdownButton<String>(
              value: s.currency.baseCurrency,
              underline: const SizedBox(),
              items: CurrencyService.commonCurrencies
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                if (v != null) s.setBaseCurrency(v);
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.currency_exchange),
            title: const Text('Exchange rates'),
            subtitle: const Text('Manual rates for other currencies'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _editRates(context, s),
          ),
          const SectionHeader('Categories'),
          ...s.categories.map((c) => ListTile(
                leading: RoundIcon(icon: c.icon, color: c.color, size: 36),
                title: Text(c.name),
                subtitle: Text(enumName(c.type)),
                trailing: IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _editCategory(context, s, c),
                ),
              )),
          Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton.icon(
              onPressed: () => _editCategory(context, s, null),
              icon: const Icon(Icons.add),
              label: const Text('Add category'),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text('Budget Buddy · offline-first',
                style: TextStyle(color: Theme.of(context).colorScheme.outline)),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _editRates(BuildContext context, AppState s) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('1 unit = ? ${s.currency.baseCurrency}',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              ...CurrencyService.commonCurrencies
                  .where((c) => c != s.currency.baseCurrency)
                  .map((c) {
                final controller = TextEditingController(
                    text: s.currency.rateFor(c).toString());
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      SizedBox(width: 60, child: Text(c)),
                      Expanded(
                        child: TextField(
                          controller: controller,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration:
                              const InputDecoration(isDense: true, labelText: 'rate'),
                          onSubmitted: (v) {
                            final r = double.tryParse(v.trim());
                            if (r != null && r > 0) s.setRate(c, r);
                          },
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 8),
              const Text('Tap a field and press enter to save each rate.',
                  style: TextStyle(fontSize: 12)),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _editCategory(BuildContext context, AppState s, CategoryModel? existing) {
    final name = TextEditingController(text: existing?.name ?? '');
    CategoryType type = existing?.type ?? CategoryType.expense;
    final colors = [
      0xFF16A34A, 0xFFEA580C, 0xFF0EA5E9, 0xFF7C3AED, 0xFFEAB308,
      0xFFDB2777, 0xFFE11D48, 0xFF059669, 0xFF2563EB, 0xFF9333EA,
    ];
    int color = existing?.colorValue ?? colors.first;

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
              Text(existing == null ? 'New category' : 'Edit category',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 12),
              SegmentedButton<CategoryType>(
                segments: const [
                  ButtonSegment(
                      value: CategoryType.expense, label: Text('Expense')),
                  ButtonSegment(
                      value: CategoryType.income, label: Text('Income')),
                ],
                selected: {type},
                onSelectionChanged: (v) => setSheet(() => type = v.first),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                children: colors.map((c) {
                  return GestureDetector(
                    onTap: () => setSheet(() => color = c),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Color(c),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: color == c ? Colors.white : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: color == c
                          ? const Icon(Icons.check,
                              color: Colors.white, size: 18)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (existing != null)
                    TextButton(
                      onPressed: () {
                        s.deleteCategory(existing.id);
                        Navigator.pop(ctx);
                      },
                      child: const Text('Delete'),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () {
                      if (name.text.trim().isEmpty) return;
                      s.saveCategory(CategoryModel(
                        id: existing?.id ?? s.newId(),
                        name: name.text.trim(),
                        type: type,
                        colorValue: color,
                        iconCodePoint: existing?.iconCodePoint ?? 0xe25a,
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
