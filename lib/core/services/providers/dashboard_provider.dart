import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import '../../models/expense_model.dart';
import '../../models/income_model.dart';
import '../../models/budget_model.dart';

class DashboardProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;

  // Data lists
  List<Expense> _expenses = [];
  List<Income> _incomes = [];
  List<Budget> _budgets = [];

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  List<Expense> get expenses => _expenses;
  List<Income> get incomes => _incomes;
  List<Budget> get budgets => _budgets;

  // Calculated values
  double get totalIncome => _incomes.fold(0.0, (sum, income) => sum + income.amount);
  
  double get totalExpenses => _expenses.fold(0.0, (sum, expense) => sum + expense.amount);
  
  double get totalBalance => totalIncome - totalExpenses;
  
  double get totalBudget {
    final now = DateTime.now();
    return _budgets
        .where((budget) => 
            budget.startDate.isBefore(now) && 
            budget.endDate.isAfter(now))
        .fold(0.0, (sum, budget) => sum + budget.amount);
  }
  
  double get remainingBudget {
    final now = DateTime.now();
    final activeBudgets = _budgets
        .where((budget) => 
            budget.startDate.isBefore(now) && 
            budget.endDate.isAfter(now))
        .toList();
    
    final totalBudgetAmount = activeBudgets.fold(0.0, (sum, budget) => sum + budget.amount);
    final totalSpent = activeBudgets.fold(0.0, (sum, budget) => sum + budget.spentAmount);
    
    return totalBudgetAmount - totalSpent;
  }
  
  double get todayExpenses {
    final today = DateTime.now();
    return _expenses
        .where((expense) => 
            expense.date.day == today.day &&
            expense.date.month == today.month &&
            expense.date.year == today.year)
        .fold(0.0, (sum, expense) => sum + expense.amount);
  }
  
  double get monthlyExpenses {
    final currentMonth = DateFormat('yyyy-MM').format(DateTime.now());
    return _expenses
        .where((expense) => DateFormat('yyyy-MM').format(expense.date) == currentMonth)
        .fold(0.0, (sum, expense) => sum + expense.amount);
  }
  
  double get monthlyIncome {
    final currentMonth = DateFormat('yyyy-MM').format(DateTime.now());
    return _incomes
        .where((income) => DateFormat('yyyy-MM').format(income.date) == currentMonth)
        .fold(0.0, (sum, income) => sum + income.amount);
  }
  
  List<Expense> get recentExpenses {
    final sortedExpenses = List<Expense>.from(_expenses);
    sortedExpenses.sort((a, b) => b.date.compareTo(a.date));
    return sortedExpenses;
  }

  // Main data loading method
  Future<void> loadDashboardData(String userId) async {
    if (_isLoading) return;
    
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.wait([
        _loadExpenses(userId),
        _loadIncomes(userId),
        _loadBudgets(userId),
      ]);
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('DashboardProvider error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load expenses from Firestore
  Future<void> _loadExpenses(String userId) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('expenses')
          .orderBy('date', descending: true)
          .get();

      _expenses = snapshot.docs
          .map((doc) => Expense.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      debugPrint('Error loading expenses: $e');
      _expenses = [];
    }
  }

  // Load incomes from Firestore
  Future<void> _loadIncomes(String userId) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('incomes')
          .orderBy('date', descending: true)
          .get();

      _incomes = snapshot.docs
          .map((doc) => Income.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      debugPrint('Error loading incomes: $e');
      _incomes = [];
    }
  }

  // Load budgets from Firestore
  Future<void> _loadBudgets(String userId) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('budgets')
          .get();

      _budgets = snapshot.docs
          .map((doc) => Budget.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      debugPrint('Error loading budgets: $e');
      _budgets = [];
    }
  }

  // Refresh specific data
  Future<void> refreshExpenses(String userId) async {
    await _loadExpenses(userId);
    notifyListeners();
  }

  Future<void> refreshIncomes(String userId) async {
    await _loadIncomes(userId);
    notifyListeners();
  }

  Future<void> refreshBudgets(String userId) async {
    await _loadBudgets(userId);
    notifyListeners();
  }

  // Clear data (for logout)
  void clearData() {
    _expenses = [];
    _incomes = [];
    _budgets = [];
    _errorMessage = null;
    notifyListeners();
  }
}