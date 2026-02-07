import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../core/services/providers/auth_provider.dart';
import '../../../core/services/providers/expense_provider.dart';
import '../../../core/models/expense_model.dart';

class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {

  final TextEditingController _searchController = TextEditingController();
  String _filterPeriod = 'This Month';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final expenseProvider = Provider.of<ExpenseProvider>(context, listen: false);
      expenseProvider.loadExpenses(authProvider.currentUserId!);
    });
  }

  Future<void> _onRefresh() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final expenseProvider = Provider.of<ExpenseProvider>(context, listen: false);
    await expenseProvider.loadExpenses(authProvider.currentUserId!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        centerTitle: true,
      ),
      body: Consumer<ExpenseProvider>(
        builder: (context, expenseProvider, child) {
          if (expenseProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          List<Expense> expenses = expenseProvider.expenses;

          // Apply search filter
          if (_searchQuery.isNotEmpty) {
            expenses = expenses.where((expense) {
              return expense.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                  expense.category.toLowerCase().contains(_searchQuery.toLowerCase());
            }).toList();
          }

          // Sort by date (latest first)
          expenses.sort((a, b) => b.date.compareTo(a.date));

          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Total Expenses - PRODUCTION READY IMPLEMENTATION
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Expenses',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _formatCurrency(expenseProvider.getTotalExpenses()),
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Search bar
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search expenses...',
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Theme.of(context).cardTheme.color,
                          ),
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value;
                            });
                          },
                        ),
                      ),
                      
                      // Filters
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _showPeriodFilterDialog,
                                icon: const Icon(Icons.calendar_today),
                                label: Text(_filterPeriod),
                              ),
                            ),
                            const SizedBox(width: 12),
                            OutlinedButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.filter_list),
                              label: const Text('Filter'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (expenses.isEmpty)
                  SliverFillRemaining(
                    child: _buildEmptyState(),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final expense = expenses[index];
                        return Dismissible(
                          key: Key(expense.id),
                          direction: DismissDirection.endToStart,
                          onDismissed: (direction) async {
                            try {
                              final authProvider = Provider.of<AuthProvider>(context, listen: false);
                              await expenseProvider.deleteExpense(expense.id, authProvider.currentUserId!);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Expense deleted successfully!'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error deleting expense: \$e'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          },
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            margin: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),
                          child: Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16),
                            child: ListTile(
                              leading: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  _getCategoryIcon(expense.categoryId),
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                              title: Text(
                                expense.description,
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                              subtitle: Text(
                                '${_getCategoryName(expense.categoryId)} • ${DateFormat('MMM dd').format(expense.date)}',
                              ),
                              trailing: SizedBox(
                                width: 100, // Fixed width for consistent layout
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      _formatCurrency(expense.amount),
                                      style: const TextStyle(
                                        color: Colors.red,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                      maxLines: 1, // Prevent vertical wrapping
                                      overflow: TextOverflow.ellipsis, // Handle overflow gracefully
                                    ),
                                    Text(
                                      _getPaymentMethodName(expense.paymentMethod ?? 'cash'),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                                      ),
                                      maxLines: 1, // Prevent wrapping
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  '/expense-detail',
                                  arguments: {'expense': expense.toJson()},
                                );
                              },
                            ),
                          ),
                        );
                      },
                      childCount: expenses.length,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/add-expense');
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 100,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 24),
            Text(
              'No expenses yet',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first expense to start tracking',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/add-expense');
              },
              child: const Text('Add Expense'),
            ),
          ],
        ),
      ),
    );
  }

  void _showPeriodFilterDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Select Period'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(
                title: const Text('Today'),
                value: 'Today',
                groupValue: _filterPeriod,
                onChanged: (value) {
                  setState(() {
                    _filterPeriod = value!;
                  });
                  Navigator.pop(context);
                },
              ),
              RadioListTile<String>(
                title: const Text('This Week'),
                value: 'This Week',
                groupValue: _filterPeriod,
                onChanged: (value) {
                  setState(() {
                    _filterPeriod = value!;
                  });
                  Navigator.pop(context);
                },
              ),
              RadioListTile<String>(
                title: const Text('This Month'),
                value: 'This Month',
                groupValue: _filterPeriod,
                onChanged: (value) {
                  setState(() {
                    _filterPeriod = value!;
                  });
                  Navigator.pop(context);
                },
              ),
              RadioListTile<String>(
                title: const Text('This Year'),
                value: 'This Year',
                groupValue: _filterPeriod,
                onChanged: (value) {
                  setState(() {
                    _filterPeriod = value!;
                  });
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  IconData _getCategoryIcon(String categoryId) {
    switch (categoryId.toLowerCase()) {
      case 'food_dining':
        return Icons.restaurant_outlined;
      case 'transportation':
        return Icons.directions_car_outlined;
      case 'shopping':
        return Icons.shopping_bag_outlined;
      case 'entertainment':
        return Icons.movie_outlined;
      case 'utilities':
        return Icons.electrical_services_outlined;
      case 'healthcare':
        return Icons.local_hospital_outlined;
      case 'education':
        return Icons.school_outlined;
      case 'travel':
        return Icons.flight_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  String _getCategoryName(String categoryId) {
    switch (categoryId.toLowerCase()) {
      case 'food_dining':
        return 'Food & Dining';
      case 'transportation':
        return 'Transportation';
      case 'shopping':
        return 'Shopping';
      case 'entertainment':
        return 'Entertainment';
      case 'utilities':
        return 'Utilities';
      case 'healthcare':
        return 'Healthcare';
      case 'education':
        return 'Education';
      case 'travel':
        return 'Travel';
      default:
        return 'Other';
    }
  }

  String _getPaymentMethodName(String paymentMethodCode) {
    switch (paymentMethodCode.toLowerCase()) {
      case 'cash':
        return 'Cash';
      case 'credit_card':
        return 'Credit Card';
      case 'debit_card':
        return 'Debit Card';
      case 'bank_transfer':
        return 'Bank Transfer';
      case 'mobile_wallet':
        return 'Mobile Wallet';
      default:
        return 'Cash';
    }
  }

  String _formatCurrency(double? amount) {
    if (amount == null) return '\$0.00';
    final isNegative = amount < 0;
    final absoluteAmount = isNegative ? amount.abs() : amount;
    final currencyFormatter = NumberFormat.currency(locale: 'en_US', symbol: '\$');
    final formatted = currencyFormatter.format(absoluteAmount);
    return isNegative ? '-$formatted' : formatted;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}