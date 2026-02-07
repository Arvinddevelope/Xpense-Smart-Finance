import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../../core/services/providers/auth_provider.dart';
import '../../../core/services/providers/report_provider.dart';
import '../../../widgets/charts/expense_pie_chart.dart';

class MonthlyReportScreen extends StatefulWidget {
  const MonthlyReportScreen({super.key});

  @override
  State<MonthlyReportScreen> createState() => _MonthlyReportScreenState();
}

class _MonthlyReportScreenState extends State<MonthlyReportScreen> {
  DateTime _selectedMonth = DateTime.now();
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMonthlyData();
    });
  }

  void _loadMonthlyData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final reportProvider = Provider.of<ReportProvider>(context, listen: false);
    reportProvider.loadUserData(authProvider.currentUserId!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monthly Report'),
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

          final monthlyExpenses = reportProvider.getExpensesForMonth(_selectedMonth);
          final monthlyIncomes = reportProvider.getIncomesForMonth(_selectedMonth);
          final totalExpenses = reportProvider.getTotalExpenses(_selectedMonth);
          final totalIncome = reportProvider.getTotalIncome(_selectedMonth);
          final netSavings = reportProvider.getNetBalance(_selectedMonth);
          
          return RefreshIndicator(
            onRefresh: () => _refreshData(reportProvider),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with month selector
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Monthly Financial Report',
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
                  _buildSummaryCards(totalIncome, totalExpenses, netSavings),
                  const SizedBox(height: 24),
                  
                  // Monthly trend chart
                  _buildMonthlyTrendChart(reportProvider),
                  const SizedBox(height: 24),
                  
                  // Category breakdown
                  _buildCategoryBreakdown(reportProvider),
                  const SizedBox(height: 24),
                  
                  // Daily breakdown
                  if (monthlyExpenses.isNotEmpty || monthlyIncomes.isNotEmpty)
                    _buildDailyBreakdown(monthlyExpenses, monthlyIncomes)
                  else
                    _buildEmptyState(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCards(double totalIncome, double totalExpenses, double netSavings) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                'Total Income',
                '₹${totalIncome.toStringAsFixed(2)}',
                Colors.green,
                Icons.trending_up,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildSummaryCard(
                'Total Expenses',
                '₹${totalExpenses.toStringAsFixed(2)}',
                Colors.red,
                Icons.trending_down,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildSummaryCard(
          'Net Savings',
          '₹${netSavings.toStringAsFixed(2)}',
          netSavings >= 0 ? Colors.blue : Colors.orange,
          netSavings >= 0 ? Icons.savings : Icons.warning,
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String title, String amount, Color color, IconData icon) {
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
              amount,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyTrendChart(ReportProvider reportProvider) {
    final monthlyExpenses = reportProvider.getMonthlyExpenses(6);
    final monthlyIncomes = reportProvider.getMonthlyIncome(6);
    
    if (monthlyExpenses.isEmpty && monthlyIncomes.isEmpty) {
      return _buildChartPlaceholder('No data available for trend analysis');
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
              '6-Month Trend',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  barGroups: _generateBarGroups(monthlyExpenses, monthlyIncomes),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final months = monthlyExpenses.keys.toList();
                          if (value.toInt() < months.length) {
                            return Text(
                              months[value.toInt()].split('/')[0],
                              style: const TextStyle(fontSize: 12),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(show: true),
                  barTouchData: BarTouchData(enabled: true),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<BarChartGroupData> _generateBarGroups(Map<String, double> expenses, Map<String, double> incomes) {
    List<BarChartGroupData> groups = [];
    final months = expenses.keys.toList();
    
    for (int i = 0; i < months.length; i++) {
      groups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: expenses[months[i]] ?? 0,
              color: Colors.red,
              width: 12,
              borderRadius: BorderRadius.zero,
            ),
            BarChartRodData(
              toY: (incomes[months[i]] ?? 0) * -1, // Negative for visual separation
              color: Colors.green,
              width: 12,
              borderRadius: BorderRadius.zero,
            ),
          ],
        ),
      );
    }
    
    return groups;
  }

  Widget _buildCategoryBreakdown(ReportProvider reportProvider) {
    final categoryTotals = reportProvider.getExpensesByCategory(_selectedMonth);
    
    if (categoryTotals.isEmpty) {
      return _buildChartPlaceholder('No expense data for this month');
    }
    
    final totalExpenses = reportProvider.getTotalExpenses(_selectedMonth);
    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    final pieSections = sortedCategories.take(5).map((entry) {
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
              'Spending by Category',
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
            const SizedBox(height: 16),
            ...sortedCategories.map((entry) {
              final percentage = (entry.value / totalExpenses) * 100;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _getCategoryColor(entry.key),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(entry.key),
                    ),
                    Text(
                      '₹${entry.value.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '(${percentage.toStringAsFixed(1)}%)',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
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

  Widget _buildDailyBreakdown(List<dynamic> expenses, List<dynamic> incomes) {
    final allTransactions = <dynamic>[
      ...expenses.map((e) => {'type': 'expense', 'data': e}),
      ...incomes.map((i) => {'type': 'income', 'data': i}),
    ]..sort((a, b) => (b['data'] as dynamic).date.compareTo((a['data'] as dynamic).date));
    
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
              'Daily Transactions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...allTransactions.take(10).map((transaction) {
              final isExpense = transaction['type'] == 'expense';
              final data = transaction['data'] as dynamic;
              final amount = isExpense ? data.amount : data.amount;
              final title = isExpense ? data.description : data.title;
              final date = DateFormat('MMM dd').format(data.date);
              final icon = isExpense 
                  ? Icons.arrow_upward_outlined 
                  : Icons.arrow_downward_outlined;
              final color = isExpense ? Colors.red : Colors.green;
              
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(icon, color: color, size: 16),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            date,
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${isExpense ? '-' : '+'}₹${amount.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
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
              Icons.bar_chart_outlined,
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

  Widget _buildEmptyState() {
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
              Icons.analytics_outlined,
              size: 60,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            const Text(
              'No transactions this month',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add expenses or income to see your monthly report',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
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
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
      Colors.cyan,
    ];
    
    return colors[category.hashCode % colors.length];
  }

  Future<void> _refreshData(ReportProvider reportProvider) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await reportProvider.refreshData(authProvider.currentUserId!);
  }
}