import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'app_routes.dart';
import 'services/providers/auth_provider.dart';
import 'services/providers/user_provider.dart';
import 'services/providers/expense_provider.dart';
import 'services/providers/income_provider.dart';
import 'services/providers/budget_provider.dart';
import 'services/providers/category_provider.dart';
import 'services/providers/dashboard_provider.dart';
import 'services/providers/settings_provider.dart' as settings_provider_lib;
import 'services/providers/currency_provider.dart';

class XpenseApp extends StatelessWidget {
  const XpenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
        ChangeNotifierProvider(create: (_) => IncomeProvider()),
        ChangeNotifierProvider(create: (_) => BudgetProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => settings_provider_lib.SettingsProvider()),
        ChangeNotifierProvider(create: (_) => CurrencyProvider()),
      ],
      child: Consumer<settings_provider_lib.SettingsProvider>(
        builder: (context, settingsProvider, child) {
          return MaterialApp(
            title: 'Xpense',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: _getThemeMode(settingsProvider),
            onGenerateRoute: AppRoutes.generateRoute,
            initialRoute: '/login', // Changed from '/splash' since splash screen was removed
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }

  ThemeMode _getThemeMode(settings_provider_lib.SettingsProvider settingsProvider) {
    // Since we removed themeMode from SettingsProvider, we'll use system default
    // You can add themeMode back to SettingsProvider if needed
    return ThemeMode.system;
  }
}