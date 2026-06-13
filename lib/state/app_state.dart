import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../models/models.dart';
import '../services/currency_service.dart';

class AppState extends ChangeNotifier {
  final AppDatabase _db = AppDatabase.instance;
  final CurrencyService currency = CurrencyService();
  final _uuid = const Uuid();

  bool loading = true;

  List<Account> accounts = [];
  List<CategoryModel> categories = [];
  List<TxnModel> transactions = [];
  List<Budget> budgets = [];
  List<Recurring> recurrings = [];
  List<Goal> goals = [];

  String newId() => _uuid.v4();

  Future<void> init() async {
    await currency.load();
    await _reloadAll();
    if (accounts.isEmpty && categories.isEmpty) {
      await _seedDefaults();
      await _reloadAll();
    }
    await processDueRecurring();
    loading = false;
    notifyListeners();
  }

  Future<void> _reloadAll() async {
    accounts = await _db.getAccounts();
    categories = await _db.getCategories();
    transactions = await _db.getTransactions();
    budgets = await _db.getBudgets();
    recurrings = await _db.getRecurrings();
    goals = await _db.getGoals();
  }

  Future<void> _seedDefaults() async {
    final cash = Account(
      id: newId(),
      name: 'Cash',
      currency: currency.baseCurrency,
      openingBalance: 0,
      colorValue: 0xFF22C55E,
      iconCodePoint: 0xe263, // payments
    );
    final bank = Account(
      id: newId(),
      name: 'Bank',
      currency: currency.baseCurrency,
      openingBalance: 0,
      colorValue: 0xFF3B82F6,
      iconCodePoint: 0xe19c,
    );
    await _db.upsertAccount(cash);
    await _db.upsertAccount(bank);

    final defaults = <List<Object>>[
      ['Groceries', CategoryType.expense, 0xFF16A34A, 0xe57d],
      ['Dining', CategoryType.expense, 0xFFEA580C, 0xe56c],
      ['Transport', CategoryType.expense, 0xFF0EA5E9, 0xe571],
      ['Rent', CategoryType.expense, 0xFF7C3AED, 0xe88a],
      ['Utilities', CategoryType.expense, 0xFFEAB308, 0xe1ac],
      ['Entertainment', CategoryType.expense, 0xFFDB2777, 0xe40f],
      ['Shopping', CategoryType.expense, 0xFFE11D48, 0xe8cc],
      ['Health', CategoryType.expense, 0xFF059669, 0xe305],
      ['Salary', CategoryType.income, 0xFF10B981, 0xe263],
      ['Other Income', CategoryType.income, 0xFF14B8A6, 0xe227],
    ];
    for (final d in defaults) {
      await _db.upsertCategory(CategoryModel(
        id: newId(),
        name: d[0] as String,
        type: d[1] as CategoryType,
        colorValue: d[2] as int,
        iconCodePoint: d[3] as int,
      ));
    }
  }

  // ---------- Accounts ----------
  Future<void> saveAccount(Account a) async {
    await _db.upsertAccount(a);
    accounts = await _db.getAccounts();
    notifyListeners();
  }

  Future<void> deleteAccount(String id) async {
    await _db.deleteAccount(id);
    accounts = await _db.getAccounts();
    transactions = await _db.getTransactions();
    notifyListeners();
  }

  double accountBalance(Account a) {
    double bal = a.openingBalance;
    for (final t in transactions) {
      if (t.accountId == a.id) bal += t.signedAmount;
      if (t.type == TxnType.transfer && t.toAccountId == a.id) {
        bal += t.amount; // incoming side of a transfer
      }
    }
    return bal;
  }

  double netWorthInBase() {
    double total = 0;
    for (final a in accounts) {
      total += currency.toBase(accountBalance(a), a.currency);
    }
    return total;
  }

  Account? accountById(String? id) {
    if (id == null) return null;
    for (final a in accounts) {
      if (a.id == id) return a;
    }
    return null;
  }

  // ---------- Categories ----------
  Future<void> saveCategory(CategoryModel c) async {
    await _db.upsertCategory(c);
    categories = await _db.getCategories();
    notifyListeners();
  }

  Future<void> deleteCategory(String id) async {
    await _db.deleteCategory(id);
    categories = await _db.getCategories();
    budgets = await _db.getBudgets();
    notifyListeners();
  }

  CategoryModel? categoryById(String? id) {
    if (id == null) return null;
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<CategoryModel> categoriesOfType(CategoryType type) =>
      categories.where((c) => c.type == type).toList();

  // ---------- Transactions ----------
  Future<void> saveTransaction(TxnModel t) async {
    await _db.upsertTransaction(t);
    transactions = await _db.getTransactions();
    notifyListeners();
  }

  Future<void> deleteTransaction(String id) async {
    await _db.deleteTransaction(id);
    transactions = await _db.getTransactions();
    notifyListeners();
  }

  List<TxnModel> transactionsInMonth(DateTime month) {
    return transactions
        .where((t) => t.date.year == month.year && t.date.month == month.month)
        .toList();
  }

  double incomeInMonth(DateTime month) {
    double total = 0;
    for (final t in transactionsInMonth(month)) {
      if (t.type == TxnType.income) {
        final a = accountById(t.accountId);
        total += currency.toBase(t.amount, a?.currency ?? currency.baseCurrency);
      }
    }
    return total;
  }

  double expenseInMonth(DateTime month) {
    double total = 0;
    for (final t in transactionsInMonth(month)) {
      if (t.type == TxnType.expense) {
        final a = accountById(t.accountId);
        total += currency.toBase(t.amount, a?.currency ?? currency.baseCurrency);
      }
    }
    return total;
  }

  /// Amount spent (in base currency) for a category within [month].
  double spentForCategory(String categoryId, DateTime month) {
    double total = 0;
    for (final t in transactionsInMonth(month)) {
      if (t.type == TxnType.expense && t.categoryId == categoryId) {
        final a = accountById(t.accountId);
        total += currency.toBase(t.amount, a?.currency ?? currency.baseCurrency);
      }
    }
    return total;
  }

  /// Map of categoryId -> spent (base) for the given month, expenses only.
  Map<String, double> spendingByCategory(DateTime month) {
    final map = <String, double>{};
    for (final t in transactionsInMonth(month)) {
      if (t.type == TxnType.expense && t.categoryId != null) {
        final a = accountById(t.accountId);
        final v =
            currency.toBase(t.amount, a?.currency ?? currency.baseCurrency);
        map.update(t.categoryId!, (e) => e + v, ifAbsent: () => v);
      }
    }
    return map;
  }

  // ---------- Budgets ----------
  Future<void> saveBudget(Budget b) async {
    await _db.upsertBudget(b);
    budgets = await _db.getBudgets();
    notifyListeners();
  }

  Future<void> deleteBudget(String id) async {
    await _db.deleteBudget(id);
    budgets = await _db.getBudgets();
    notifyListeners();
  }

  Budget? budgetForCategory(String categoryId) {
    for (final b in budgets) {
      if (b.categoryId == categoryId) return b;
    }
    return null;
  }

  // ---------- Recurrings ----------
  Future<void> saveRecurring(Recurring r) async {
    await _db.upsertRecurring(r);
    recurrings = await _db.getRecurrings();
    notifyListeners();
  }

  Future<void> deleteRecurring(String id) async {
    await _db.deleteRecurring(id);
    recurrings = await _db.getRecurrings();
    notifyListeners();
  }

  /// Generates real transactions for every recurring rule whose nextDate has
  /// passed, advancing the rule forward until it is in the future.
  Future<void> processDueRecurring() async {
    final now = DateTime.now();
    bool changed = false;
    final rules = await _db.getRecurrings();
    for (final r in rules) {
      if (!r.active) continue;
      var guard = 0;
      while (r.nextDate.isBefore(now) && guard < 500) {
        await _db.upsertTransaction(TxnModel(
          id: newId(),
          accountId: r.accountId,
          categoryId: r.categoryId,
          type: r.type,
          amount: r.amount,
          note: r.note.isEmpty ? 'Recurring' : r.note,
          date: r.nextDate,
        ));
        r.nextDate = r.advance(r.nextDate);
        changed = true;
        guard++;
      }
      if (changed) await _db.upsertRecurring(r);
    }
    if (changed) {
      transactions = await _db.getTransactions();
      recurrings = await _db.getRecurrings();
    }
  }

  // ---------- Goals ----------
  Future<void> saveGoal(Goal g) async {
    await _db.upsertGoal(g);
    goals = await _db.getGoals();
    notifyListeners();
  }

  Future<void> deleteGoal(String id) async {
    await _db.deleteGoal(id);
    goals = await _db.getGoals();
    notifyListeners();
  }

  Future<void> contributeToGoal(Goal g, double amount) async {
    g.savedAmount += amount;
    if (g.savedAmount < 0) g.savedAmount = 0;
    await saveGoal(g);
  }

  // ---------- Settings ----------
  Future<void> setBaseCurrency(String code) async {
    await currency.setBaseCurrency(code);
    notifyListeners();
  }

  Future<void> setRate(String code, double rate) async {
    await currency.setRate(code, rate);
    notifyListeners();
  }
}
