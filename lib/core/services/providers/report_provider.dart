import 'package:flutter/material.dart';

import '../../models/expense_model.dart';
import '../../models/income_model.dart';
import '../database/expense_service.dart';
import '../database/income_service.dart';

class ReportProvider extends ChangeNotifier {
  final ExpenseService _expenseService = ExpenseService();
  final IncomeService _incomeService = IncomeService();
  
  List<Expense> _expenses = [];
  List<Income> _incomes = [];
  bool _isLoading = false;
  String _errorMessage = '';

  // Getters
  List<Expense> get expenses => _expenses;
  List<Income> get incomes => _incomes;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // Load all user data
  Future<void> loadUserData(String userId) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final expenses = await _expenseService.getUserExpenses(userId);
      final incomes = await _incomeService.getUserIncome(userId);
      
      _expenses = expenses;
      _incomes = incomes;
    } catch (e) {
      _errorMessage = 'Failed to load data: $e';
      print('Error loading user data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get data for specific month
  List<Expense> getExpensesForMonth(DateTime month) {
    return _expenses.where((expense) {
      return expense.date.year == month.year && 
             expense.date.month == month.month;
    }).toList();
  }

  List<Income> getIncomesForMonth(DateTime month) {
    return _incomes.where((income) {
      return income.date.year == month.year && 
             income.date.month == month.month;
    }).toList();
  }

  // Calculate totals
  double getTotalExpenses([DateTime? forMonth]) {
    List<Expense> expensesToCalculate = forMonth != null 
        ? getExpensesForMonth(forMonth) 
        : _expenses;
    
    return expensesToCalculate.fold(0, (sum, expense) => sum + expense.amount);
  }

  double getTotalIncome([DateTime? forMonth]) {
    List<Income> incomesToCalculate = forMonth != null 
        ? getIncomesForMonth(forMonth) 
        : _incomes;
    
    return incomesToCalculate.fold(0, (sum, income) => sum + income.amount);
  }

  double getNetBalance([DateTime? forMonth]) {
    return getTotalIncome(forMonth) - getTotalExpenses(forMonth);
  }

  // Category analysis
  Map<String, double> getExpensesByCategory([DateTime? forMonth]) {
    List<Expense> expensesToAnalyze = forMonth != null 
        ? getExpensesForMonth(forMonth) 
        : _expenses;
    
    Map<String, double> categoryTotals = {};
    
    for (var expense in expensesToAnalyze) {
      String category = expense.category;
      categoryTotals[category] = (categoryTotals[category] ?? 0) + expense.amount;
    }
    
    return categoryTotals;
  }

  // Get top spending category
  String getTopSpendingCategory([DateTime? forMonth]) {
    final categoryTotals = getExpensesByCategory(forMonth);
    if (categoryTotals.isEmpty) return 'No data';
    
    return categoryTotals.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }

  // Monthly trend data
  Map<String, double> getMonthlyExpenses(int monthsBack) {
    Map<String, double> monthlyData = {};
    DateTime now = DateTime.now();
    
    for (int i = monthsBack - 1; i >= 0; i--) {
      DateTime month = DateTime(now.year, now.month - i, 1);
      String monthKey = '${month.month}/${month.year}';
      monthlyData[monthKey] = getTotalExpenses(month);
    }
    
    return monthlyData;
  }

  Map<String, double> getMonthlyIncome(int monthsBack) {
    Map<String, double> monthlyData = {};
    DateTime now = DateTime.now();
    
    for (int i = monthsBack - 1; i >= 0; i--) {
      DateTime month = DateTime(now.year, now.month - i, 1);
      String monthKey = '${month.month}/${month.year}';
      monthlyData[monthKey] = getTotalIncome(month);
    }
    
    return monthlyData;
  }

  // Percentage calculations
  double getCategoryPercentage(String category, [DateTime? forMonth]) {
    final totalExpenses = getTotalExpenses(forMonth);
    if (totalExpenses == 0) return 0;
    
    final categoryTotal = getExpensesByCategory(forMonth)[category] ?? 0;
    return (categoryTotal / totalExpenses) * 100;
  }

  // Refresh data
  Future<void> refreshData(String userId) async {
    await loadUserData(userId);
  }

  // Clear data
  void clearData() {
    _expenses = [];
    _incomes = [];
    _errorMessage = '';
    notifyListeners();
  }
}