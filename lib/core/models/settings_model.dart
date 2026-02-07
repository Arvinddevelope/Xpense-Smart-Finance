import 'package:cloud_firestore/cloud_firestore.dart';

class UserSettings {
  final String userId;
  final String themeMode; // light, dark, system
  final bool notificationsEnabled;
  final bool expenseAlerts;
  final bool budgetAlerts;
  final bool monthlySummary;
  final bool appLockEnabled;
  final String language; // en, hi
  final String currency; // USD, INR, etc.
  final DateTime updatedAt;

  UserSettings({
    required this.userId,
    this.themeMode = 'system',
    this.notificationsEnabled = true,
    this.expenseAlerts = true,
    this.budgetAlerts = true,
    this.monthlySummary = true,
    this.appLockEnabled = false,
    this.language = 'en',
    this.currency = 'USD',
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  // Create from Firestore map
  factory UserSettings.fromMap(Map<String, dynamic> data, String userId) {
    return UserSettings(
      userId: userId,
      themeMode: data['themeMode'] ?? 'system',
      notificationsEnabled: data['notificationsEnabled'] ?? true,
      expenseAlerts: data['expenseAlerts'] ?? true,
      budgetAlerts: data['budgetAlerts'] ?? true,
      monthlySummary: data['monthlySummary'] ?? true,
      appLockEnabled: data['appLockEnabled'] ?? false,
      language: data['language'] ?? 'en',
      currency: data['currency'] ?? 'USD',
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  // Convert to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'themeMode': themeMode,
      'notificationsEnabled': notificationsEnabled,
      'expenseAlerts': expenseAlerts,
      'budgetAlerts': budgetAlerts,
      'monthlySummary': monthlySummary,
      'appLockEnabled': appLockEnabled,
      'language': language,
      'currency': currency,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Copy with method for updates
  UserSettings copyWith({
    String? themeMode,
    bool? notificationsEnabled,
    bool? expenseAlerts,
    bool? budgetAlerts,
    bool? monthlySummary,
    bool? appLockEnabled,
    String? language,
    String? currency,
    DateTime? updatedAt,
  }) {
    return UserSettings(
      userId: userId,
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      expenseAlerts: expenseAlerts ?? this.expenseAlerts,
      budgetAlerts: budgetAlerts ?? this.budgetAlerts,
      monthlySummary: monthlySummary ?? this.monthlySummary,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      language: language ?? this.language,
      currency: currency ?? this.currency,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'UserSettings(userId: $userId, themeMode: $themeMode, notificationsEnabled: $notificationsEnabled, language: $language)';
  }
}