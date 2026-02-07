import 'package:flutter/material.dart';

class UserSettings {
  final String userId;
  final String currency;
  final String language;
  final bool notificationsEnabled;
  final bool appLockEnabled;
  final bool expenseAlerts;
  final bool budgetAlerts;
  final bool monthlySummary;
  final ThemeMode themeMode;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserSettings({
    required this.userId,
    this.currency = 'INR',
    this.language = 'en',
    this.notificationsEnabled = true,
    this.appLockEnabled = false,
    this.expenseAlerts = true,
    this.budgetAlerts = true,
    this.monthlySummary = true,
    this.themeMode = ThemeMode.system,
    required this.createdAt,
    required this.updatedAt,
  });

  // Factory methods
  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      userId: json['userId'] as String? ?? '',
      currency: json['currency'] as String? ?? 'INR',
      language: json['language'] as String? ?? 'en',
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      appLockEnabled: json['appLockEnabled'] as bool? ?? false,
      expenseAlerts: json['expenseAlerts'] as bool? ?? true,
      budgetAlerts: json['budgetAlerts'] as bool? ?? true,
      monthlySummary: json['monthlySummary'] as bool? ?? true,
      themeMode: _themeModeFromString(json['themeMode'] as String? ?? 'system'),
      createdAt: DateTime.parse(json['createdAt'] as String? ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] as String? ?? DateTime.now().toIso8601String()),
    );
  }

  // Default settings
  factory UserSettings.defaultSettings({required String userId}) {
    return UserSettings(
      userId: userId,
      currency: 'INR',
      language: 'en',
      notificationsEnabled: true,
      appLockEnabled: false,
      expenseAlerts: true,
      budgetAlerts: true,
      monthlySummary: true,
      themeMode: ThemeMode.system,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'currency': currency,
      'language': language,
      'notificationsEnabled': notificationsEnabled,
      'appLockEnabled': appLockEnabled,
      'expenseAlerts': expenseAlerts,
      'budgetAlerts': budgetAlerts,
      'monthlySummary': monthlySummary,
      'themeMode': _themeModeToString(themeMode),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Copy with method
  UserSettings copyWith({
    String? userId,
    String? currency,
    String? language,
    bool? notificationsEnabled,
    bool? appLockEnabled,
    bool? expenseAlerts,
    bool? budgetAlerts,
    bool? monthlySummary,
    ThemeMode? themeMode,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserSettings(
      userId: userId ?? this.userId,
      currency: currency ?? this.currency,
      language: language ?? this.language,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      expenseAlerts: expenseAlerts ?? this.expenseAlerts,
      budgetAlerts: budgetAlerts ?? this.budgetAlerts,
      monthlySummary: monthlySummary ?? this.monthlySummary,
      themeMode: themeMode ?? this.themeMode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper methods for theme mode conversion
  static ThemeMode _themeModeFromString(String mode) {
    switch (mode.toLowerCase()) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserSettings &&
          runtimeType == other.runtimeType &&
          userId == other.userId;

  @override
  int get hashCode => userId.hashCode;

  @override
  String toString() {
    return 'UserSettings{userId: $userId, currency: $currency, language: $language}';
  }
}