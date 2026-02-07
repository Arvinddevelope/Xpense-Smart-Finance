import 'package:flutter/material.dart';
import '../../models/expense_model.dart';
import '../database/expense_service.dart';

class ExpenseProvider extends ChangeNotifier {
  final ExpenseService _expenseService = ExpenseService();
  List<Expense> _expenses = [];
  bool _isLoading = false;

  List<Expense> get expenses => _expenses;
  bool get isLoading => _isLoading;

  Future<void> loadExpenses(String userId) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _expenses = await _expenseService.getUserExpenses(userId);
    } catch (e) {
      print('Error loading expenses: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addExpense(Expense expense) async {
    try {
      Expense addedExpense = await _expenseService.addExpense(expense);
      _expenses.insert(0, addedExpense);
      notifyListeners();
      return true;
    } catch (e) {
      print('Error adding expense: $e');
      return false;
    }
  }

  Future<bool> updateExpense(Expense expense) async {
    try {
      await _expenseService.updateExpense(expense);
      int index = _expenses.indexWhere((e) => e.id == expense.id);
      if (index != -1) {
        _expenses[index] = expense;
        notifyListeners();
      }
      return true;
    } catch (e) {
      print('Error updating expense: $e');
      return false;
    }
  }

  Future<bool> deleteExpense(String expenseId, String userId) async {
    try {
      await _expenseService.deleteExpense(expenseId, userId);
      _expenses.removeWhere((e) => e.id == expenseId);
      notifyListeners();
      return true;
    } catch (e) {
      print('Error deleting expense: $e');
      return false;
    }
  }

  double getTotalExpenses() {
    return _expenses.fold(0, (sum, expense) => sum + expense.amount);
  }

  List<Expense> getExpensesByCategory(String categoryId) {
    return _expenses.where((expense) => expense.categoryId == categoryId).toList();
  }

  List<Expense> getExpensesByDateRange(DateTime startDate, DateTime endDate) {
    return _expenses.where((expense) => 
      expense.date.isAfter(startDate.subtract(Duration(days: 1))) && 
      expense.date.isBefore(endDate.add(Duration(days: 1)))
    ).toList();
  }
}