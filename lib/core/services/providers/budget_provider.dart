import 'package:flutter/material.dart';
import '../../models/budget_model.dart';
import '../database/budget_service.dart';

class BudgetProvider extends ChangeNotifier {
  final BudgetService _budgetService = BudgetService();
  List<Budget> _budgets = [];
  bool _isLoading = false;

  List<Budget> get budgets => _budgets;
  bool get isLoading => _isLoading;
  
  double get totalBudgetAmount {
    return _budgets.fold(0.0, (sum, budget) => sum + budget.amount);
  }
  
  double get totalSpentAmount {
    return _budgets.fold(0.0, (sum, budget) => sum + budget.spentAmount);
  }
  
  double get remainingAmount {
    return totalBudgetAmount - totalSpentAmount;
  }

  Future<void> fetchUserBudgets({String? userId}) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final actualUserId = userId ?? "current_user_id"; // Will be replaced by actual user ID from AuthProvider
      _budgets = await _budgetService.getUserBudgets(actualUserId);
    } catch (e) {
      print('Error loading budgets: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createBudget(Budget budget) async {
    try {
      Budget createdBudget = await _budgetService.addBudget(budget);
      _budgets.add(createdBudget);
      notifyListeners();
      return true;
    } catch (e) {
      print('Error creating budget: $e');
      return false;
    }
  }

  Future<bool> updateBudget(Budget budget) async {
    try {
      await _budgetService.updateBudget(budget);
      int index = _budgets.indexWhere((b) => b.id == budget.id);
      if (index != -1) {
        _budgets[index] = budget;
        notifyListeners();
      }
      return true;
    } catch (e) {
      print('Error updating budget: $e');
      return false;
    }
  }

  Future<bool> deleteBudget(String budgetId) async {
    try {
      await _budgetService.deleteBudget(budgetId);
      _budgets.removeWhere((b) => b.id == budgetId);
      notifyListeners();
      return true;
    } catch (e) {
      print('Error deleting budget: $e');
      return false;
    }
  }

  Budget? getBudgetById(String budgetId) {
    return _budgets.firstWhere((budget) => budget.id == budgetId, orElse: () => Budget.empty());
  }

  List<Budget> getActiveBudgets() {
    final now = DateTime.now();
    return _budgets.where((budget) => 
      now.isAfter(budget.startDate) && now.isBefore(budget.endDate.add(const Duration(days: 1)))
    ).toList();
  }

  List<Budget> getExpiredBudgets() {
    final now = DateTime.now();
    return _budgets.where((budget) => now.isAfter(budget.endDate.add(const Duration(days: 1)))).toList();
  }

  List<Budget> getUpcomingBudgets() {
    final now = DateTime.now();
    return _budgets.where((budget) => now.isBefore(budget.startDate)).toList();
  }

  Budget? getBudgetByCategory(String category) {
    return _budgets.firstWhere((budget) => budget.category == category, orElse: () => Budget.empty());
  }

  double getSpentAmountForCategory(String category) {
    final budgetsForCategory = _budgets.where((budget) => budget.category == category).toList();
    return budgetsForCategory.fold(0.0, (sum, budget) => sum + budget.spentAmount);
  }

  double getRemainingAmountForCategory(String category) {
    final budgetsForCategory = _budgets.where((budget) => budget.category == category).toList();
    final totalBudget = budgetsForCategory.fold(0.0, (sum, budget) => sum + budget.amount);
    final totalSpent = budgetsForCategory.fold(0.0, (sum, budget) => sum + budget.spentAmount);
    return totalBudget - totalSpent;
  }

  bool isBudgetExceededForCategory(String category) {
    final budgetsForCategory = _budgets.where((budget) => budget.category == category).toList();
    for (final budget in budgetsForCategory) {
      if (budget.spentAmount > budget.amount) {
        return true;
      }
    }
    return false;
  }

  // Method to update budget spent amount when expenses are added/removed
  Future<void> updateBudgetSpentAmount(String budgetId, double newSpentAmount) async {
    try {
      await _budgetService.updateBudgetSpentAmount(budgetId, newSpentAmount);
      int index = _budgets.indexWhere((b) => b.id == budgetId);
      if (index != -1) {
        _budgets[index] = _budgets[index].copyWith(spentAmount: newSpentAmount);
        notifyListeners();
      }
    } catch (e) {
      print('Error updating budget spent amount: $e');
    }
  }
}