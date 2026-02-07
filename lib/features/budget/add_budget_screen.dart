import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/services/providers/budget_provider.dart';
import '../../core/services/providers/auth_provider.dart';
import '../../core/models/budget_model.dart';

class AddBudgetScreen extends StatefulWidget {
  const AddBudgetScreen({super.key});

  @override
  State<AddBudgetScreen> createState() => _AddBudgetScreenState();
}

class _AddBudgetScreenState extends State<AddBudgetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 30));
  String _selectedCategory = 'Food & Dining';
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Budget'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Title input
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Budget Title',
                    hintText: 'e.g., Monthly Groceries',
                    prefixIcon: Icon(Icons.title),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a budget title';
                    }
                    if (value.trim().length < 2) {
                      return 'Title must be at least 2 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Amount input
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Budget Amount',
                    hintText: '0.00',
                    prefixIcon: Icon(Icons.attach_money),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a budget amount';
                    }
                    if (double.tryParse(value) == null || double.parse(value) <= 0) {
                      return 'Please enter a valid amount';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Category selector
                const Text(
                  'Category',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Theme.of(context).dividerColor),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedCategory,
                      isExpanded: true,
                      items: const [
                        DropdownMenuItem(
                          value: 'Food & Dining',
                          child: Row(
                            children: [
                              Icon(Icons.restaurant_outlined),
                              SizedBox(width: 12),
                              Text('Food & Dining'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'Transportation',
                          child: Row(
                            children: [
                              Icon(Icons.directions_car_outlined),
                              SizedBox(width: 12),
                              Text('Transportation'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'Shopping',
                          child: Row(
                            children: [
                              Icon(Icons.shopping_bag_outlined),
                              SizedBox(width: 12),
                              Text('Shopping'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'Entertainment',
                          child: Row(
                            children: [
                              Icon(Icons.movie_outlined),
                              SizedBox(width: 12),
                              Text('Entertainment'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'Utilities',
                          child: Row(
                            children: [
                              Icon(Icons.electrical_services_outlined),
                              SizedBox(width: 12),
                              Text('Utilities'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'Healthcare',
                          child: Row(
                            children: [
                              Icon(Icons.local_hospital_outlined),
                              SizedBox(width: 12),
                              Text('Healthcare'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'Education',
                          child: Row(
                            children: [
                              Icon(Icons.school_outlined),
                              SizedBox(width: 12),
                              Text('Education'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'Travel',
                          child: Row(
                            children: [
                              Icon(Icons.flight_outlined),
                              SizedBox(width: 12),
                              Text('Travel'),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedCategory = value!;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Start date selector
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Start Date'),
                  subtitle: Text(
                    DateFormat('MMM dd, yyyy').format(_startDate),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () async {
                    DateTime? pickedDate = await showDatePicker(
                      context: context,
                      initialDate: _startDate,
                      firstDate: DateTime.now(),
                      lastDate: _endDate.subtract(const Duration(days: 1)),
                    );
                    
                    if (pickedDate != null) {
                      setState(() {
                        _startDate = pickedDate;
                        // Ensure end date is after start date
                        if (_endDate.isBefore(_startDate)) {
                          _endDate = _startDate.add(const Duration(days: 30));
                        }
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                
                // End date selector
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('End Date'),
                  subtitle: Text(
                    DateFormat('MMM dd, yyyy').format(_endDate),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () async {
                    DateTime? pickedDate = await showDatePicker(
                      context: context,
                      initialDate: _endDate,
                      firstDate: _startDate.add(const Duration(days: 1)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    
                    if (pickedDate != null) {
                      setState(() {
                        _endDate = pickedDate;
                      });
                    }
                  },
                ),
                const SizedBox(height: 24),
                
                // Save button
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _isLoading ? null : _saveBudget,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Theme.of(context).colorScheme.onPrimary,
                        ),
                        child: const Text(
                          'Create Budget',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _convertCategoryToId(String category) {
    switch (category) {
      case 'Food & Dining':
        return 'food_dining';
      case 'Transportation':
        return 'transportation';
      case 'Shopping':
        return 'shopping';
      case 'Entertainment':
        return 'entertainment';
      case 'Utilities':
        return 'utilities';
      case 'Healthcare':
        return 'healthcare';
      case 'Education':
        return 'education';
      case 'Travel':
        return 'travel';
      default:
        return 'other';
    }
  }

  void _saveBudget() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });
      
      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final userId = authProvider.currentUserId ?? '';
        
        final categoryId = _convertCategoryToId(_selectedCategory);
        
        final budget = Budget(
          id: '',
          userId: userId,
          categoryId: categoryId,
          title: _titleController.text.trim(),
          amount: double.parse(_amountController.text),
          startDate: _startDate,
          endDate: _endDate,
          spentAmount: 0.0,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        final budgetProvider = Provider.of<BudgetProvider>(context, listen: false);
        final success = await budgetProvider.createBudget(budget);
        
        if (success) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Budget created successfully!'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pop(context);
          }
        } else {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Failed to create budget. Please try again.'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }
}