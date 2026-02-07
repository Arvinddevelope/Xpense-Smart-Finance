import 'package:flutter/material.dart';

import '../features/auth/login_screen.dart';
import '../features/auth/signup_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/expenses/expense_list_screen.dart';
import '../features/expenses/add_expense_screen.dart';
import '../features/income/income_list_screen.dart';
import '../features/income/add_income_screen.dart';
import '../features/budget/budget_screen.dart';
import '../features/budget/add_budget_screen.dart';
import '../features/reports/category_report_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/theme_settings_screen.dart';
import '../features/settings/currency_settings_screen.dart';
import '../features/profile/profile_screen.dart';

class AppRoutes {
  static const String login = '/login';
  static const String signup = '/signup';
  static const String dashboard = '/dashboard';
  static const String expenseList = '/expense-list';
  static const String addExpense = '/add-expense';
  static const String incomeList = '/income-list';
  static const String addIncome = '/add-income';
  static const String budget = '/budget';
  static const String addBudget = '/add-budget';
  static const String reports = '/reports';
  static const String settings = '/settings';
  static const String themeSettings = '/theme-settings';
  static const String currencySettings = '/currency-settings';
  static const String profile = '/profile';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case '/signup':
        return MaterialPageRoute(builder: (_) => const SignupScreen());
      case '/dashboard':
        return MaterialPageRoute(builder: (_) => const DashboardScreen());
      case '/expense-list':
        return MaterialPageRoute(builder: (_) => const ExpenseListScreen());
      case '/add-expense':
        return MaterialPageRoute(builder: (_) => const AddExpenseScreen());
      case '/income-list':
        return MaterialPageRoute(builder: (_) => const IncomeListScreen());
      case '/add-income':
        return MaterialPageRoute(builder: (_) => const AddIncomeScreen());
      case '/budget':
        return MaterialPageRoute(builder: (_) => const BudgetScreen());
      case '/add-budget':
        return MaterialPageRoute(builder: (_) => const AddBudgetScreen());
      case '/reports':
        return MaterialPageRoute(builder: (_) => const CategoryReportScreen());
      case '/settings':
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case '/theme-settings':
        return MaterialPageRoute(builder: (_) => const ThemeSettingsScreen());
      case '/currency-settings':
        return MaterialPageRoute(builder: (_) => const CurrencySettingsScreen());
      case '/profile':
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}