import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../core/services/providers/auth_provider.dart';
import '../../../core/services/providers/income_provider.dart';
import '../../../core/models/income_model.dart';

class IncomeListScreen extends StatefulWidget {
  const IncomeListScreen({super.key});

  @override
  State<IncomeListScreen> createState() => _IncomeListScreenState();
}

class _IncomeListScreenState extends State<IncomeListScreen> {

  final TextEditingController _searchController = TextEditingController();
  String _filterPeriod = 'This Month';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final incomeProvider = Provider.of<IncomeProvider>(context, listen: false);
      incomeProvider.loadIncome(authProvider.currentUserId!);
    });
  }

  Future<void> _onRefresh() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final incomeProvider = Provider.of<IncomeProvider>(context, listen: false);
    await incomeProvider.loadIncome(authProvider.currentUserId!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Income'),
        centerTitle: true,
      ),
      body: Consumer<IncomeProvider>(
        builder: (context, incomeProvider, child) {
          if (incomeProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          List<Income> incomes = incomeProvider.income;

          // Apply search filter
          if (_searchQuery.isNotEmpty) {
            incomes = incomes.where((income) {
              return income.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                  income.category.toLowerCase().contains(_searchQuery.toLowerCase());
            }).toList();
          }

          // Sort by date (latest first)
          incomes.sort((a, b) => b.date.compareTo(a.date));

          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Total Income
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Income',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '₹\${incomeProvider.getTotalIncome().toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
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
                            hintText: 'Search income...',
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
                if (incomes.isEmpty)
                  SliverFillRemaining(
                    child: _buildEmptyState(),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final income = incomes[index];
                        return Dismissible(
                          key: Key(income.id),
                          direction: DismissDirection.endToStart,
                          onDismissed: (direction) async {
                            try {
                              final authProvider = Provider.of<AuthProvider>(context, listen: false);
                              await incomeProvider.deleteIncome(income.id, authProvider.currentUserId!);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Income deleted successfully!'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error deleting income: \$e'),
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
                                  color: Colors.green.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  _getSourceIcon(income.category),
                                  color: Colors.green,
                                ),
                              ),
                              title: Text(
                                income.title,
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                              subtitle: Text(
                                '${_getCategoryName(income.category)} • ${DateFormat('dd MMM yyyy').format(income.date)}',
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '+₹\${income.amount.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    _getPaymentModeName(income.paymentMode),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  '/income-detail',
                                  arguments: income.toJson(),
                                );
                              },
                            ),
                          ),
                        );
                      },
                      childCount: incomes.length,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/add-income');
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
              Icons.savings_outlined,
              size: 100,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 24),
            Text(
              'No income yet',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first income to start tracking',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/add-income');
              },
              child: const Text('Add Income'),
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

  IconData _getSourceIcon(String category) {
    switch (category.toLowerCase()) {
      case 'salary':
        return Icons.work_outline;
      case 'freelance':
        return Icons.design_services_outlined;
      case 'business':
        return Icons.business_outlined;
      case 'investment':
        return Icons.trending_up_outlined;
      case 'interest':
        return Icons.monetization_on_outlined;
      default:
        return Icons.attach_money_outlined;
    }
  }

  String _getCategoryName(String category) {
    switch (category.toLowerCase()) {
      case 'salary':
        return 'Salary';
      case 'freelance':
        return 'Freelance';
      case 'business':
        return 'Business';
      case 'investment':
        return 'Investment';
      case 'interest':
        return 'Interest';
      default:
        return 'Other';
    }
  }

  String _getPaymentModeName(String paymentMode) {
    switch (paymentMode.toLowerCase()) {
      case 'cash':
        return 'Cash';
      case 'upi':
        return 'UPI';
      case 'bank':
        return 'Bank';
      case 'card':
        return 'Card';
      default:
        return 'Other';
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}