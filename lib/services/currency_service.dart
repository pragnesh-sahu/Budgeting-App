import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Handles formatting and (manual, offline) conversion between currencies.
///
/// Conversion rates are entered by the user and stored on-device. A rate is
/// expressed as "1 unit of [code] = rate units of base currency". Missing
/// rates fall back to 1.0 so the app never crashes on an unknown currency.
class CurrencyService {
  static const _baseKey = 'base_currency';
  static const _ratesKey = 'fx_rates';

  String baseCurrency = 'USD';
  Map<String, double> _rates = {};

  static const Map<String, String> symbols = {
    'USD': r'$',
    'EUR': '€',
    'GBP': '£',
    'INR': '₹',
    'JPY': '¥',
    'CNY': '¥',
    'AUD': r'A$',
    'CAD': r'C$',
    'CHF': 'CHF ',
    'SGD': r'S$',
    'AED': 'AED ',
    'BRL': r'R$',
    'ZAR': 'R',
  };

  static const List<String> commonCurrencies = [
    'USD', 'EUR', 'GBP', 'INR', 'JPY', 'CNY', 'AUD',
    'CAD', 'CHF', 'SGD', 'AED', 'BRL', 'ZAR',
  ];

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    baseCurrency = prefs.getString(_baseKey) ?? 'USD';
    final raw = prefs.getString(_ratesKey);
    if (raw != null) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _rates = decoded.map((k, v) => MapEntry(k, (v as num).toDouble()));
    }
  }

  Future<void> setBaseCurrency(String code) async {
    baseCurrency = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_baseKey, code);
  }

  double rateFor(String code) {
    if (code == baseCurrency) return 1.0;
    return _rates[code] ?? 1.0;
  }

  Future<void> setRate(String code, double rate) async {
    _rates[code] = rate;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_ratesKey, jsonEncode(_rates));
  }

  Map<String, double> get allRates => Map.unmodifiable(_rates);

  /// Converts [amount] given in [fromCode] into the base currency.
  double toBase(double amount, String fromCode) => amount * rateFor(fromCode);

  String symbolFor(String code) => symbols[code] ?? '$code ';

  String format(double amount, String code) {
    final f = NumberFormat.currency(
      symbol: symbolFor(code),
      decimalDigits: code == 'JPY' ? 0 : 2,
    );
    return f.format(amount);
  }

  String formatBase(double amount) => format(amount, baseCurrency);
}
