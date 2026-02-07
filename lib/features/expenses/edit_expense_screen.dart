import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../../../core/services/providers/auth_provider.dart';
import '../../../core/services/providers/expense_provider.dart';
import '../../../core/models/expense_model.dart';

class EditExpenseScreen extends StatefulWidget {
  final Expense? expense;
  final Map<String, dynamic>? expenseMap;

  const EditExpenseScreen({super.key, this.expense, this.expenseMap});

  @override
  State<EditExpenseScreen> createState() => _EditExpenseScreenState();
}

class _EditExpenseScreenState extends State<EditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _notesController = TextEditingController();
  late DateTime _selectedDate;
  late String _selectedCategory;
  late String _selectedPaymentMethod;
  String? _receiptImagePath;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeFields();
  }

  void _initializeFields() {
    if (widget.expense != null) {
      // Initialize with Expense object
      _amountController.text = widget.expense!.amount.toString();
      _descriptionController.text = widget.expense!.description;
      _notesController.text = widget.expense!.notes ?? '';
      _selectedDate = widget.expense!.date;
      _selectedCategory = _getCategoryName(widget.expense!.categoryId);
      _selectedPaymentMethod = _getPaymentMethodName(widget.expense!.paymentMethod ?? 'cash');
      _receiptImagePath = widget.expense!.receiptImageUrl;
    } else if (widget.expenseMap != null) {
      // Initialize with Map data
      _amountController.text = widget.expenseMap!['amount'].toString();
      _descriptionController.text = widget.expenseMap!['description'];
      _notesController.text = widget.expenseMap!['notes'] ?? '';
      _selectedDate = widget.expenseMap!['date'];
      _selectedCategory = _getCategoryName(widget.expenseMap!['categoryId']);
      _selectedPaymentMethod = _getPaymentMethodName(widget.expenseMap!['paymentMethod'] ?? 'cash');
      _receiptImagePath = widget.expenseMap!['receiptImageUrl'];
    } else {
      // Default values
      _selectedDate = DateTime.now();
      _selectedCategory = 'Food & Dining';
      _selectedPaymentMethod = 'Cash';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Expense'),
        centerTitle: true,
      ),
      body: Consumer<ExpenseProvider>(
        builder: (context, expenseProvider, child) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Amount input
                    TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Amount',
                        hintText: 'Enter amount',
                        prefixIcon: const Icon(Icons.attach_money),
                        border: const OutlineInputBorder(),
                        filled: true,
                        fillColor: Theme.of(context).cardTheme.color,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter an amount';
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
                        border: Border.all(color: Colors.grey),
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
                    
                    // Payment Method selector
                    const Text(
                      'Payment Method',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedPaymentMethod,
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(
                              value: 'Cash',
                              child: Row(
                                children: [
                                  Icon(Icons.money_outlined),
                                  SizedBox(width: 12),
                                  Text('Cash'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'Credit Card',
                              child: Row(
                                children: [
                                  Icon(Icons.credit_card_outlined),
                                  SizedBox(width: 12),
                                  Text('Credit Card'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'Debit Card',
                              child: Row(
                                children: [
                                  Icon(Icons.payment_outlined),
                                  SizedBox(width: 12),
                                  Text('Debit Card'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'Bank Transfer',
                              child: Row(
                                children: [
                                  Icon(Icons.account_balance_outlined),
                                  SizedBox(width: 12),
                                  Text('Bank Transfer'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'Mobile Wallet',
                              child: Row(
                                children: [
                                  Icon(Icons.wallet_outlined),
                                  SizedBox(width: 12),
                                  Text('Mobile Wallet'),
                                ],
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedPaymentMethod = value!;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Description
                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Description',
                        hintText: 'What was this expense for?',
                        prefixIcon: const Icon(Icons.edit_note),
                        border: const OutlineInputBorder(),
                        filled: true,
                        fillColor: Theme.of(context).cardTheme.color,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a description';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Date selector
                    ListTile(
                      leading: const Icon(Icons.calendar_today),
                      title: const Text('Date'),
                      subtitle: Text(
                        '\${_selectedDate.day}/\${_selectedDate.month}/\${_selectedDate.year}',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () async {
                        DateTime? pickedDate = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        
                        if (pickedDate != null) {
                          setState(() {
                            _selectedDate = pickedDate;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Receipt upload
                    const Text(
                      'Receipt (Optional)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () {
                        _pickReceiptImage();
                      },
                      child: Container(
                        height: 150,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: _receiptImagePath != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: _receiptImagePath!.startsWith('http')
                                    ? Image.network(
                                        _receiptImagePath!,
                                        fit: BoxFit.cover,
                                      )
                                    : Image.file(
                                        File(_receiptImagePath!),
                                        fit: BoxFit.cover,
                                      ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.image_outlined,
                                    size: 50,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 12),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      _pickReceiptImage();
                                    },
                                    icon: const Icon(Icons.add_a_photo_outlined),
                                    label: const Text('Take Photo'),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Notes
                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: 'Notes (Optional)',
                        hintText: 'Any additional notes...',
                        prefixIcon: const Icon(Icons.note_alt_outlined),
                        border: const OutlineInputBorder(),
                        filled: true,
                        fillColor: Theme.of(context).cardTheme.color,
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Save button
                    if (_isLoading)
                      const LinearProgressIndicator()
                    else
                      const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isLoading ? null : () => _updateExpense(context, expenseProvider),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(
                              'Update Expense',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _pickReceiptImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    
    if (pickedFile != null) {
      setState(() {
        _receiptImagePath = pickedFile.path;
      });
    }
  }

  void _updateExpense(BuildContext context, ExpenseProvider expenseProvider) async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        
        if (widget.expense != null) {
          // Update existing expense object
          final updatedExpense = widget.expense!.copyWith(
            amount: double.parse(_amountController.text),
            categoryId: _getCategoryId(_selectedCategory),
            description: _descriptionController.text,
            receiptImageUrl: _receiptImagePath,
            date: _selectedDate,
            notes: _notesController.text.isEmpty ? null : _notesController.text,
            paymentMethod: _getPaymentMethodCode(_selectedPaymentMethod),
          );
          
          await expenseProvider.updateExpense(updatedExpense);
        } else if (widget.expenseMap != null) {
          // Update from map data
          final expenseId = widget.expenseMap!['id'];
          final expense = Expense(
            id: expenseId,
            userId: authProvider.currentUserId!,
            amount: double.parse(_amountController.text),
            categoryId: _getCategoryId(_selectedCategory),
            description: _descriptionController.text,
            receiptImageUrl: _receiptImagePath,
            date: _selectedDate,
            notes: _notesController.text.isEmpty ? null : _notesController.text,
            paymentMethod: _getPaymentMethodCode(_selectedPaymentMethod),
          );
          
          await expenseProvider.updateExpense(expense);
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Expense updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating expense: \$e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _getCategoryId(String category) {
    switch (category.toLowerCase()) {
      case 'food & dining':
        return 'food_dining';
      case 'transportation':
        return 'transportation';
      case 'shopping':
        return 'shopping';
      case 'entertainment':
        return 'entertainment';
      case 'utilities':
        return 'utilities';
      case 'healthcare':
        return 'healthcare';
      case 'education':
        return 'education';
      case 'travel':
        return 'travel';
      default:
        return 'other';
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

  String _getPaymentMethodCode(String paymentMethod) {
    switch (paymentMethod.toLowerCase()) {
      case 'cash':
        return 'cash';
      case 'credit card':
        return 'credit_card';
      case 'debit card':
        return 'debit_card';
      case 'bank transfer':
        return 'bank_transfer';
      case 'mobile wallet':
        return 'mobile_wallet';
      default:
        return 'cash';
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

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}