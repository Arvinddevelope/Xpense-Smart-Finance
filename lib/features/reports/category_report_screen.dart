import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../../core/services/providers/auth_provider.dart';
import '../../../core/services/providers/report_provider.dart';
import '../../../widgets/charts/expense_pie_chart.dart';

class CategoryReportScreen extends StatefulWidget {
  const CategoryReportScreen({super.key});

  @override
  State<CategoryReportScreen> createState() => _CategoryReportScreenState();
}

class _CategoryReportScreenState extends State<CategoryReportScreen> {
  DateTime _selectedMonth = DateTime.now();
  String _sortBy = 'amount'; // amount or percentage
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCategoryData();
    });
  }

  void _loadCategoryData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final reportProvider = Provider.of<ReportProvider>(context, listen: false);
    reportProvider.loadUserData(authProvider.currentUserId!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Category Report'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _selectMonth,
            icon: const Icon(Icons.calendar_month),
          ),
        ],
      ),
      body: Consumer<ReportProvider>(
        builder: (context, reportProvider, child) {
          if (reportProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final categoryTotals = reportProvider.getExpensesByCategory(_selectedMonth);
          final totalExpenses = reportProvider.getTotalExpenses(_selectedMonth);
          final topCategory = reportProvider.getTopSpendingCategory(_selectedMonth);
          
          // Sort categories
          final sortedCategories = categoryTotals.entries.toList();
          if (_sortBy == 'amount') {
            sortedCategories.sort((a, b) => b.value.compareTo(a.value));
          } else {
            sortedCategories.sort((a, b) => 
              (reportProvider.getCategoryPercentage(b.key, _selectedMonth))
              .compareTo(reportProvider.getCategoryPercentage(a.key, _selectedMonth)));
          }
          
          return RefreshIndicator(
            onRefresh: () => _refreshData(reportProvider),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Category-wise Report',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('MMMM yyyy').format(_selectedMonth),
                            style: TextStyle(
                              fontSize: 16,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: _selectMonth,
                        icon: const Icon(Icons.calendar_today_outlined),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Summary cards
                  _buildSummaryCards(totalExpenses, topCategory),
                  const SizedBox(height: 24),
                  
                  // Sort options
                  _buildSortOptions(),
                  const SizedBox(height: 16),
                  
                  // Category distribution chart
                  _buildCategoryChart(reportProvider, sortedCategories),
                  const SizedBox(height: 24),
                  
                  // Detailed category list
                  _buildCategoryList(reportProvider, sortedCategories, totalExpenses),
                  
                  // Insights
                  if (sortedCategories.isNotEmpty)
                    _buildInsights(reportProvider, sortedCategories),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCards(double totalExpenses, String topCategory) {
    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            'Total Expenses',
            '₹${totalExpenses.toStringAsFixed(2)}',
            Colors.red,
            Icons.trending_down,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildSummaryCard(
            'Top Category',
            topCategory,
            Colors.blue,
            Icons.category,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String title, String value, Color color, IconData icon) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSortOptions() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const Text(
              'Sort by:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 16),
            ChoiceChip(
              label: const Text('Amount'),
              selected: _sortBy == 'amount',
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _sortBy = 'amount';
                  });
                }
              },
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('Percentage'),
              selected: _sortBy == 'percentage',
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _sortBy = 'percentage';
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChart(ReportProvider reportProvider, List<MapEntry<String, double>> sortedCategories) {
    if (sortedCategories.isEmpty) {
      return _buildChartPlaceholder('No expense data available');
    }
    
    final totalExpenses = reportProvider.getTotalExpenses(_selectedMonth);
    
    final pieSections = sortedCategories.take(6).map((entry) {
      final percentage = (entry.value / totalExpenses) * 100;
      return PieChartSectionData(
        value: entry.value,
        title: '${entry.key}\n${percentage.toStringAsFixed(1)}%',
        color: _getCategoryColor(entry.key),
        radius: 20,
      );
    }).toList();
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Expense Distribution',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: ExpensePieChart(sections: pieSections),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryList(ReportProvider reportProvider, List<MapEntry<String, double>> sortedCategories, double totalExpenses) {
    if (sortedCategories.isEmpty) {
      return const SizedBox.shrink();
    }
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Category Breakdown',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...sortedCategories.asMap().entries.map((entry) {
              final index = entry.key;
              final categoryEntry = entry.value;
              final percentage = (categoryEntry.value / totalExpenses) * 100;
              
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: _getCategoryColor(categoryEntry.key),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            categoryEntry.key,
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          LinearProgressIndicator(
                            value: percentage / 100,
                            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _getCategoryColor(categoryEntry.key),
                            ),
                            minHeight: 6,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '₹${categoryEntry.value.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '${percentage.toStringAsFixed(1)}%',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildInsights(ReportProvider reportProvider, List<MapEntry<String, double>> sortedCategories) {
    final totalExpenses = reportProvider.getTotalExpenses(_selectedMonth);
    
    final topCategory = sortedCategories.first;
    final topPercentage = (topCategory.value / totalExpenses) * 100;
    
    String insight = '';
    if (topPercentage > 40) {
      insight = 'Your spending is heavily concentrated in ${topCategory.key}. Consider diversifying your expenses.';
    } else if (topPercentage > 25) {
      insight = '${topCategory.key} is your biggest expense category. Keep track of these expenditures.';
    } else {
      insight = 'Your spending is well distributed across categories. Good financial balance!';
    }
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb_outlined,
                  color: Colors.amber,
                  size: 24,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Financial Insight',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              insight,
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartPlaceholder(String message) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: [
            Icon(
              Icons.pie_chart_outline,
              size: 60,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectMonth() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme,
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null && picked != _selectedMonth) {
      setState(() {
        _selectedMonth = DateTime(picked.year, picked.month, 1);
      });
    }
  }

  Color _getCategoryColor(String category) {
    final categoryColors = {
      'Food & Dining': Colors.red,
      'Transportation': Colors.blue,
      'Shopping': Colors.orange,
      'Entertainment': Colors.purple,
      'Utilities': Colors.grey,
      'Healthcare': Colors.teal,
      'Education': Colors.indigo,
      'Travel': Colors.cyan,
      'Business': Colors.green,
      'Investment': Colors.amber,
      'Salary': Colors.green,
      'Freelance': Colors.deepPurple,
    };
    
    return categoryColors[category] ?? 
           Colors.primaries[category.hashCode % Colors.primaries.length];
  }

  Future<void> _refreshData(ReportProvider reportProvider) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await reportProvider.refreshData(authProvider.currentUserId!);
  }
}