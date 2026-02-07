import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../../models/currency_model.dart';

class CurrencyProvider with ChangeNotifier {
  static final CurrencyProvider _instance = CurrencyProvider._internal();
  factory CurrencyProvider() => _instance;
  CurrencyProvider._internal();

  String _currentCurrencyCode = 'INR';
  Currency? _currentCurrency;

  // Getters
  String get currentCurrencyCode => _currentCurrencyCode;
  Currency get currentCurrency => _currentCurrency ?? Currency.inr;
  String get currencySymbol => currentCurrency.symbol;

  // Initialize with default currency
  void initialize() {
    _currentCurrency = Currency.getByCode(_currentCurrencyCode) ?? Currency.inr;
    notifyListeners();
  }

  // Update currency
  void updateCurrency(String currencyCode) {
    if (currencyCode != _currentCurrencyCode) {
      _currentCurrencyCode = currencyCode;
      _currentCurrency = Currency.getByCode(currencyCode) ?? Currency.inr;
      notifyListeners();
    }
  }

  // Format amount with current currency
  String formatAmount(double amount, {int decimalDigits = 2}) {
    try {
      final formatter = NumberFormat.currency(
        locale: _getLocaleForCurrency(_currentCurrencyCode),
        symbol: currentCurrency.symbol,
        decimalDigits: decimalDigits,
      );
      return formatter.format(amount);
    } catch (e) {
      // Fallback to simple formatting
      return '${currentCurrency.symbol}${amount.toStringAsFixed(decimalDigits)}';
    }
  }

  // Format amount without symbol (for charts, etc.)
  String formatAmountWithoutSymbol(double amount, {int decimalDigits = 2}) {
    try {
      final formatter = NumberFormat.decimalPattern(_getLocaleForCurrency(_currentCurrencyCode))
        ..maximumFractionDigits = decimalDigits;
      return formatter.format(amount);
    } catch (e) {
      return amount.toStringAsFixed(decimalDigits);
    }
  }

  // Get locale based on currency
  String _getLocaleForCurrency(String currencyCode) {
    switch (currencyCode) {
      case 'USD':
        return 'en_US';
      case 'EUR':
        return 'de_DE'; // Germany uses Euro
      case 'GBP':
        return 'en_GB';
      case 'INR':
        return 'en_IN';
      case 'JPY':
        return 'ja_JP';
      case 'AUD':
        return 'en_AU';
      case 'CAD':
        return 'en_CA';
      case 'CHF':
        return 'de_CH';
      case 'CNY':
        return 'zh_CN';
      default:
        return 'en_US';
    }
  }

  // Get currency by code
  Currency? getCurrencyByCode(String code) {
    return Currency.getByCode(code);
  }

  // Check if currency is supported
  bool isCurrencySupported(String code) {
    return Currency.isSupported(code);
  }

  // Get all supported currencies
  List<Currency> get supportedCurrencies => Currency.supportedCurrencies;

  // Get popular currencies
  List<Currency> get popularCurrencies => Currency.popularCurrencies;
}