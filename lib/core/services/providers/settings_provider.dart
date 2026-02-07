import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/user_settings_model.dart';
import '../../services/database/settings_service.dart';
import 'currency_provider.dart';

class SettingsProvider with ChangeNotifier {
  final SettingsService _settingsService = SettingsService();
  
  bool _isLoading = false;
  String _errorMessage = '';
  UserSettings? _currentSettings;

  // Getters
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  UserSettings? get currentSettings => _currentSettings;
  
  // Convenience getters
  String get currency => _currentSettings?.currency ?? 'INR';
  String get language => _currentSettings?.language ?? 'en';
  bool get notificationsEnabled => _currentSettings?.notificationsEnabled ?? true;
  bool get appLockEnabled => _currentSettings?.appLockEnabled ?? false;
  
  // Notification specific getters
  bool get expenseAlerts => _currentSettings?.expenseAlerts ?? true;
  bool get budgetAlerts => _currentSettings?.budgetAlerts ?? true;
  bool get monthlySummary => _currentSettings?.monthlySummary ?? true;
  
  // Theme mode getter
  ThemeMode get themeMode => _currentSettings?.themeMode ?? ThemeMode.system;

  // Load user settings
  Future<void> loadUserSettings() async {
    if (_isLoading) return;
    
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final userId = _getCurrentUserId();
      if (userId == null) {
        _errorMessage = 'User not authenticated';
        return;
      }

      _currentSettings = await _settingsService.getUserSettings(userId);
      
      // Update global currency provider
      CurrencyProvider().updateCurrency(_currentSettings?.currency ?? 'INR');
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('SettingsProvider error: $e');
      
      // Set default settings if load fails
      _currentSettings = UserSettings.defaultSettings(
        userId: _getCurrentUserId() ?? 'unknown'
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Refresh settings
  Future<void> refreshSettings() async {
    await loadUserSettings();
  }

  // Update currency
  Future<bool> updateCurrency(String currencyCode) async {
    try {
      final userId = _getCurrentUserId();
      if (userId == null) return false;

      final updatedSettings = _currentSettings?.copyWith(currency: currencyCode) 
          ?? UserSettings.defaultSettings(userId: userId).copyWith(currency: currencyCode);
      
      await _settingsService.updateUserSettings(updatedSettings);
      _currentSettings = updatedSettings;
      
      // Update global currency provider
      CurrencyProvider().updateCurrency(currencyCode);
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating currency: $e');
      return false;
    }
  }

  // Update language
  Future<bool> updateLanguage(String languageCode) async {
    try {
      final userId = _getCurrentUserId();
      if (userId == null) return false;

      final updatedSettings = _currentSettings?.copyWith(language: languageCode)
          ?? UserSettings.defaultSettings(userId: userId).copyWith(language: languageCode);
      
      await _settingsService.updateUserSettings(updatedSettings);
      _currentSettings = updatedSettings;
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating language: $e');
      return false;
    }
  }

  // Update app lock setting
  Future<bool> updateAppLockEnabled(bool enabled) async {
    try {
      final userId = _getCurrentUserId();
      if (userId == null) return false;

      final updatedSettings = _currentSettings?.copyWith(appLockEnabled: enabled)
          ?? UserSettings.defaultSettings(userId: userId).copyWith(appLockEnabled: enabled);
      
      await _settingsService.updateUserSettings(updatedSettings);
      _currentSettings = updatedSettings;
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating app lock: $e');
      return false;
    }
  }

  // Update notifications setting
  Future<bool> updateNotificationsEnabled(bool enabled) async {
    try {
      final userId = _getCurrentUserId();
      if (userId == null) return false;

      final updatedSettings = _currentSettings?.copyWith(notificationsEnabled: enabled)
          ?? UserSettings.defaultSettings(userId: userId).copyWith(notificationsEnabled: enabled);
      
      await _settingsService.updateUserSettings(updatedSettings);
      _currentSettings = updatedSettings;
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating notifications: $e');
      return false;
    }
  }

  // Update expense alerts
  Future<bool> updateExpenseAlerts(bool enabled) async {
    try {
      final userId = _getCurrentUserId();
      if (userId == null) return false;

      final updatedSettings = _currentSettings?.copyWith(expenseAlerts: enabled)
          ?? UserSettings.defaultSettings(userId: userId).copyWith(expenseAlerts: enabled);
      
      await _settingsService.updateUserSettings(updatedSettings);
      _currentSettings = updatedSettings;
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating expense alerts: $e');
      return false;
    }
  }

  // Update budget alerts
  Future<bool> updateBudgetAlerts(bool enabled) async {
    try {
      final userId = _getCurrentUserId();
      if (userId == null) return false;

      final updatedSettings = _currentSettings?.copyWith(budgetAlerts: enabled)
          ?? UserSettings.defaultSettings(userId: userId).copyWith(budgetAlerts: enabled);
      
      await _settingsService.updateUserSettings(updatedSettings);
      _currentSettings = updatedSettings;
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating budget alerts: $e');
      return false;
    }
  }

  // Update monthly summary
  Future<bool> updateMonthlySummary(bool enabled) async {
    try {
      final userId = _getCurrentUserId();
      if (userId == null) return false;

      final updatedSettings = _currentSettings?.copyWith(monthlySummary: enabled)
          ?? UserSettings.defaultSettings(userId: userId).copyWith(monthlySummary: enabled);
      
      await _settingsService.updateUserSettings(updatedSettings);
      _currentSettings = updatedSettings;
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating monthly summary: $e');
      return false;
    }
  }

  // Theme mode update method
  Future<bool> updateThemeMode(ThemeMode themeMode) async {
    if (_currentSettings == null) return false;
    
    try {
      _isLoading = true;
      notifyListeners();
      
      final updatedSettings = _currentSettings!.copyWith(
        themeMode: themeMode,
        updatedAt: DateTime.now(),
      );
      
      await _settingsService.updateUserSettings(updatedSettings);
      _currentSettings = updatedSettings;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Helper method to get current user ID
  String? _getCurrentUserId() {
    return FirebaseAuth.instance.currentUser?.uid;
  }

  // Clear data (for logout)
  void clearData() {
    _currentSettings = null;
    _errorMessage = '';
    notifyListeners();
  }
}