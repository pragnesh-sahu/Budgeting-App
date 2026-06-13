import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/models.dart';

/// Offline-first local store backed by SQLite. Nothing leaves the device.
class AppDatabase {
  static final AppDatabase instance = AppDatabase._();
  AppDatabase._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'budget_buddy.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createSchema,
    );
  }

  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE accounts(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        currency TEXT NOT NULL,
        openingBalance REAL NOT NULL,
        colorValue INTEGER NOT NULL,
        iconCodePoint INTEGER NOT NULL
      )''');

    await db.execute('''
      CREATE TABLE categories(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        colorValue INTEGER NOT NULL,
        iconCodePoint INTEGER NOT NULL
      )''');

    await db.execute('''
      CREATE TABLE transactions_t(
        id TEXT PRIMARY KEY,
        accountId TEXT NOT NULL,
        toAccountId TEXT,
        categoryId TEXT,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        note TEXT,
        date INTEGER NOT NULL
      )''');

    await db.execute('''
      CREATE TABLE budgets(
        id TEXT PRIMARY KEY,
        categoryId TEXT NOT NULL,
        amount REAL NOT NULL
      )''');

    await db.execute('''
      CREATE TABLE recurrings(
        id TEXT PRIMARY KEY,
        accountId TEXT NOT NULL,
        categoryId TEXT,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        note TEXT,
        frequency TEXT NOT NULL,
        nextDate INTEGER NOT NULL,
        active INTEGER NOT NULL
      )''');

    await db.execute('''
      CREATE TABLE goals(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        targetAmount REAL NOT NULL,
        savedAmount REAL NOT NULL,
        colorValue INTEGER NOT NULL,
        deadline INTEGER
      )''');
  }

  // ---- Accounts ----
  Future<List<Account>> getAccounts() async {
    final db = await database;
    final rows = await db.query('accounts', orderBy: 'name');
    return rows.map(Account.fromMap).toList();
  }

  Future<void> upsertAccount(Account a) async {
    final db = await database;
    await db.insert('accounts', a.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteAccount(String id) async {
    final db = await database;
    await db.delete('accounts', where: 'id = ?', whereArgs: [id]);
    await db.delete('transactions_t',
        where: 'accountId = ? OR toAccountId = ?', whereArgs: [id, id]);
  }

  // ---- Categories ----
  Future<List<CategoryModel>> getCategories() async {
    final db = await database;
    final rows = await db.query('categories', orderBy: 'name');
    return rows.map(CategoryModel.fromMap).toList();
  }

  Future<void> upsertCategory(CategoryModel c) async {
    final db = await database;
    await db.insert('categories', c.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteCategory(String id) async {
    final db = await database;
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
    await db.delete('budgets', where: 'categoryId = ?', whereArgs: [id]);
  }

  // ---- Transactions ----
  Future<List<TxnModel>> getTransactions() async {
    final db = await database;
    final rows = await db.query('transactions_t', orderBy: 'date DESC');
    return rows.map(TxnModel.fromMap).toList();
  }

  Future<void> upsertTransaction(TxnModel t) async {
    final db = await database;
    await db.insert('transactions_t', t.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteTransaction(String id) async {
    final db = await database;
    await db.delete('transactions_t', where: 'id = ?', whereArgs: [id]);
  }

  // ---- Budgets ----
  Future<List<Budget>> getBudgets() async {
    final db = await database;
    final rows = await db.query('budgets');
    return rows.map(Budget.fromMap).toList();
  }

  Future<void> upsertBudget(Budget b) async {
    final db = await database;
    await db.insert('budgets', b.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteBudget(String id) async {
    final db = await database;
    await db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }

  // ---- Recurrings ----
  Future<List<Recurring>> getRecurrings() async {
    final db = await database;
    final rows = await db.query('recurrings', orderBy: 'nextDate');
    return rows.map(Recurring.fromMap).toList();
  }

  Future<void> upsertRecurring(Recurring r) async {
    final db = await database;
    await db.insert('recurrings', r.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteRecurring(String id) async {
    final db = await database;
    await db.delete('recurrings', where: 'id = ?', whereArgs: [id]);
  }

  // ---- Goals ----
  Future<List<Goal>> getGoals() async {
    final db = await database;
    final rows = await db.query('goals', orderBy: 'name');
    return rows.map(Goal.fromMap).toList();
  }

  Future<void> upsertGoal(Goal g) async {
    final db = await database;
    await db.insert('goals', g.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteGoal(String id) async {
    final db = await database;
    await db.delete('goals', where: 'id = ?', whereArgs: [id]);
  }
}
