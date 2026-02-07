import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/app_theme.dart';
import 'core/app_routes.dart';
import 'core/services/providers/auth_provider.dart';
import 'core/services/providers/user_provider.dart';
import 'core/services/providers/expense_provider.dart';
import 'core/services/providers/income_provider.dart';
import 'core/services/providers/budget_provider.dart';
import 'core/services/providers/category_provider.dart';
import 'core/services/providers/dashboard_provider.dart';
import 'core/services/providers/report_provider.dart';
import 'core/services/providers/settings_provider.dart' as settings_provider_lib;
import 'core/services/providers/currency_provider.dart';
import 'core/config/firebase_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseConfig.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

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
        ChangeNotifierProvider(create: (_) => ReportProvider()),
        ChangeNotifierProvider(create: (_) => settings_provider_lib.SettingsProvider()),
        ChangeNotifierProvider(create: (_) => CurrencyProvider()),
      ],
      child: Consumer<settings_provider_lib.SettingsProvider>(
        builder: (context, settingsProvider, child) {
          return MaterialApp(
            title: 'Xpense',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settingsProvider.themeMode,
            initialRoute: '/login',
            onGenerateRoute: AppRoutes.generateRoute,
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}