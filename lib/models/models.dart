import 'package:flutter/material.dart';

/// ---- Enums ----

enum TxnType { income, expense, transfer }

enum CategoryType { income, expense }

enum Frequency { daily, weekly, monthly, yearly }

String enumName(Object e) => e.toString().split('.').last;

T enumFromName<T>(List<T> values, String name, T fallback) {
  for (final v in values) {
    if (enumName(v as Object) == name) return v;
  }
  return fallback;
}

/// ---- Account ----

class Account {
  final String id;
  String name;
  String currency; // ISO code, e.g. "USD"
  double openingBalance;
  int colorValue;
  int iconCodePoint;

  Account({
    required this.id,
    required this.name,
    required this.currency,
    this.openingBalance = 0,
    this.colorValue = 0xFF4F46E5,
    this.iconCodePoint = 0xe19c, // account_balance_wallet
  });

  Color get color => Color(colorValue);
  IconData get icon => IconData(iconCodePoint, fontFamily: 'MaterialIcons');

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'currency': currency,
        'openingBalance': openingBalance,
        'colorValue': colorValue,
        'iconCodePoint': iconCodePoint,
      };

  factory Account.fromMap(Map<String, Object?> m) => Account(
        id: m['id'] as String,
        name: m['name'] as String,
        currency: m['currency'] as String,
        openingBalance: (m['openingBalance'] as num).toDouble(),
        colorValue: m['colorValue'] as int,
        iconCodePoint: m['iconCodePoint'] as int,
      );
}

/// ---- Category ----

class CategoryModel {
  final String id;
  String name;
  CategoryType type;
  int colorValue;
  int iconCodePoint;

  CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    this.colorValue = 0xFF6366F1,
    this.iconCodePoint = 0xe25a, // category
  });

  Color get color => Color(colorValue);
  IconData get icon => IconData(iconCodePoint, fontFamily: 'MaterialIcons');

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'type': enumName(type),
        'colorValue': colorValue,
        'iconCodePoint': iconCodePoint,
      };

  factory CategoryModel.fromMap(Map<String, Object?> m) => CategoryModel(
        id: m['id'] as String,
        name: m['name'] as String,
        type: enumFromName(CategoryType.values, m['type'] as String,
            CategoryType.expense),
        colorValue: m['colorValue'] as int,
        iconCodePoint: m['iconCodePoint'] as int,
      );
}

/// ---- Transaction ----

class TxnModel {
  final String id;
  String accountId;
  String? toAccountId; // for transfers
  String? categoryId;
  TxnType type;
  double amount; // always stored positive
  String note;
  DateTime date;

  TxnModel({
    required this.id,
    required this.accountId,
    this.toAccountId,
    this.categoryId,
    required this.type,
    required this.amount,
    this.note = '',
    required this.date,
  });

  /// Signed effect on the [accountId] account balance.
  double get signedAmount {
    switch (type) {
      case TxnType.income:
        return amount;
      case TxnType.expense:
        return -amount;
      case TxnType.transfer:
        return -amount; // leaves the source account
    }
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'accountId': accountId,
        'toAccountId': toAccountId,
        'categoryId': categoryId,
        'type': enumName(type),
        'amount': amount,
        'note': note,
        'date': date.millisecondsSinceEpoch,
      };

  factory TxnModel.fromMap(Map<String, Object?> m) => TxnModel(
        id: m['id'] as String,
        accountId: m['accountId'] as String,
        toAccountId: m['toAccountId'] as String?,
        categoryId: m['categoryId'] as String?,
        type: enumFromName(TxnType.values, m['type'] as String, TxnType.expense),
        amount: (m['amount'] as num).toDouble(),
        note: (m['note'] as String?) ?? '',
        date: DateTime.fromMillisecondsSinceEpoch(m['date'] as int),
      );
}

/// ---- Budget (monthly envelope per category) ----

class Budget {
  final String id;
  String categoryId;
  double amount; // monthly limit

  Budget({required this.id, required this.categoryId, required this.amount});

  Map<String, Object?> toMap() =>
      {'id': id, 'categoryId': categoryId, 'amount': amount};

  factory Budget.fromMap(Map<String, Object?> m) => Budget(
        id: m['id'] as String,
        categoryId: m['categoryId'] as String,
        amount: (m['amount'] as num).toDouble(),
      );
}

/// ---- Recurring rule ----

class Recurring {
  final String id;
  String accountId;
  String? categoryId;
  TxnType type;
  double amount;
  String note;
  Frequency frequency;
  DateTime nextDate;
  bool active;

  Recurring({
    required this.id,
    required this.accountId,
    this.categoryId,
    required this.type,
    required this.amount,
    this.note = '',
    required this.frequency,
    required this.nextDate,
    this.active = true,
  });

  DateTime advance(DateTime from) {
    switch (frequency) {
      case Frequency.daily:
        return from.add(const Duration(days: 1));
      case Frequency.weekly:
        return from.add(const Duration(days: 7));
      case Frequency.monthly:
        return DateTime(from.year, from.month + 1, from.day);
      case Frequency.yearly:
        return DateTime(from.year + 1, from.month, from.day);
    }
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'accountId': accountId,
        'categoryId': categoryId,
        'type': enumName(type),
        'amount': amount,
        'note': note,
        'frequency': enumName(frequency),
        'nextDate': nextDate.millisecondsSinceEpoch,
        'active': active ? 1 : 0,
      };

  factory Recurring.fromMap(Map<String, Object?> m) => Recurring(
        id: m['id'] as String,
        accountId: m['accountId'] as String,
        categoryId: m['categoryId'] as String?,
        type: enumFromName(TxnType.values, m['type'] as String, TxnType.expense),
        amount: (m['amount'] as num).toDouble(),
        note: (m['note'] as String?) ?? '',
        frequency: enumFromName(
            Frequency.values, m['frequency'] as String, Frequency.monthly),
        nextDate: DateTime.fromMillisecondsSinceEpoch(m['nextDate'] as int),
        active: (m['active'] as int) == 1,
      );
}

/// ---- Savings goal ----

class Goal {
  final String id;
  String name;
  double targetAmount;
  double savedAmount;
  int colorValue;
  DateTime? deadline;

  Goal({
    required this.id,
    required this.name,
    required this.targetAmount,
    this.savedAmount = 0,
    this.colorValue = 0xFF10B981,
    this.deadline,
  });

  Color get color => Color(colorValue);
  double get progress =>
      targetAmount <= 0 ? 0 : (savedAmount / targetAmount).clamp(0, 1);

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'targetAmount': targetAmount,
        'savedAmount': savedAmount,
        'colorValue': colorValue,
        'deadline': deadline?.millisecondsSinceEpoch,
      };

  factory Goal.fromMap(Map<String, Object?> m) => Goal(
        id: m['id'] as String,
        name: m['name'] as String,
        targetAmount: (m['targetAmount'] as num).toDouble(),
        savedAmount: (m['savedAmount'] as num).toDouble(),
        colorValue: m['colorValue'] as int,
        deadline: m['deadline'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(m['deadline'] as int),
      );
}
