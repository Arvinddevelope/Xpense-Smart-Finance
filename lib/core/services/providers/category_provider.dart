import 'package:flutter/material.dart';
import '../../models/category_model.dart';
import '../database/category_service.dart';

class CategoryProvider extends ChangeNotifier {
  final CategoryService _categoryService = CategoryService();
  List<Category> _categories = [];
  bool _isLoading = false;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;

  Future<void> loadCategories() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _categories = await _categoryService.getAllCategories();
    } catch (e) {
      print('Error loading categories: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCategoriesByType(String type) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _categories = await _categoryService.getCategoriesByType(type);
    } catch (e) {
      print('Error loading categories by type: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addCategory(Category category) async {
    try {
      Category addedCategory = await _categoryService.addCategory(category);
      _categories.add(addedCategory);
      notifyListeners();
      return true;
    } catch (e) {
      print('Error adding category: $e');
      return false;
    }
  }

  Future<bool> updateCategory(Category category) async {
    try {
      await _categoryService.updateCategory(category);
      int index = _categories.indexWhere((c) => c.id == category.id);
      if (index != -1) {
        _categories[index] = category;
        notifyListeners();
      }
      return true;
    } catch (e) {
      print('Error updating category: $e');
      return false;
    }
  }

  Future<bool> deleteCategory(String categoryId) async {
    try {
      await _categoryService.deleteCategory(categoryId);
      _categories.removeWhere((c) => c.id == categoryId);
      notifyListeners();
      return true;
    } catch (e) {
      print('Error deleting category: $e');
      return false;
    }
  }

  List<Category> getExpenseCategories() {
    return _categories.where((category) => category.type == 'expense').toList();
  }

  List<Category> getIncomeCategories() {
    return _categories.where((category) => category.type == 'income').toList();
  }

  Category? getCategoryById(String id) {
    try {
      return _categories.firstWhere((category) => category.id == id);
    } catch (e) {
      return null;
    }
  }
}