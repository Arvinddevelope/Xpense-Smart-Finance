import 'package:flutter/material.dart';
import '../../models/income_model.dart';
import '../database/income_service.dart';

class IncomeProvider extends ChangeNotifier {
  final IncomeService _incomeService = IncomeService();
  List<Income> _income = [];
  bool _isLoading = false;

  List<Income> get income => _income;
  bool get isLoading => _isLoading;

  Future<void> loadIncome(String userId) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _income = await _incomeService.getUserIncome(userId);
    } catch (e) {
      print('Error loading income: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addIncome(Income income) async {
    try {
      Income addedIncome = await _incomeService.addIncome(income);
      _income.insert(0, addedIncome);
      notifyListeners();
      return true;
    } catch (e) {
      print('Error adding income: $e');
      return false;
    }
  }

  Future<bool> updateIncome(Income income) async {
    try {
      await _incomeService.updateIncome(income);
      int index = _income.indexWhere((i) => i.id == income.id);
      if (index != -1) {
        _income[index] = income;
        notifyListeners();
      }
      return true;
    } catch (e) {
      print('Error updating income: $e');
      return false;
    }
  }

  Future<bool> deleteIncome(String incomeId, String userId) async {
    try {
      await _incomeService.deleteIncome(incomeId, userId);
      _income.removeWhere((i) => i.id == incomeId);
      notifyListeners();
      return true;
    } catch (e) {
      print('Error deleting income: $e');
      return false;
    }
  }

  double getTotalIncome() {
    return _income.fold(0, (sum, inc) => sum + inc.amount);
  }

  List<Income> getIncomeByCategory(String category) {
    return _income.where((inc) => inc.category == category).toList();
  }

  List<Income> getIncomeByDateRange(DateTime startDate, DateTime endDate) {
    return _income.where((inc) => 
      inc.date.isAfter(startDate.subtract(Duration(days: 1))) && 
      inc.date.isBefore(endDate.add(Duration(days: 1)))
    ).toList();
  }
}