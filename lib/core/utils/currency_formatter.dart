import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/providers/currency_provider.dart';

class CurrencyFormatter {
  // Static method to format currency using the global provider
  static String format(BuildContext context, double amount, {int decimalDigits = 2}) {
    final currencyProvider = Provider.of<CurrencyProvider>(context, listen: false);
    return currencyProvider.formatAmount(amount, decimalDigits: decimalDigits);
  }

  // Static method to format without symbol
  static String formatWithoutSymbol(BuildContext context, double amount, {int decimalDigits = 2}) {
    final currencyProvider = Provider.of<CurrencyProvider>(context, listen: false);
    return currencyProvider.formatAmountWithoutSymbol(amount, decimalDigits: decimalDigits);
  }

  // Get current currency symbol
  static String getCurrencySymbol(BuildContext context) {
    final currencyProvider = Provider.of<CurrencyProvider>(context, listen: false);
    return currencyProvider.currencySymbol;
  }

  // Get current currency code
  static String getCurrencyCode(BuildContext context) {
    final currencyProvider = Provider.of<CurrencyProvider>(context, listen: false);
    return currencyProvider.currentCurrencyCode;
  }
}