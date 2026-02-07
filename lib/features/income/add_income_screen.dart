import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/services/providers/auth_provider.dart';
import '../../../core/services/providers/income_provider.dart';
import '../../../core/models/income_model.dart';

class AddIncomeScreen extends StatefulWidget {
  const AddIncomeScreen({super.key});

  @override
  State<AddIncomeScreen> createState() => _AddIncomeScreenState();
}

class _AddIncomeScreenState extends State<AddIncomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String _selectedCategory = 'salary';
  String _selectedPaymentMode = 'cash';
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Income'),
        centerTitle: true,
      ),
      body: Consumer<IncomeProvider>(
        builder: (context, incomeProvider, child) {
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
                    
                    // Title input
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: 'Income Title',
                        hintText: 'e.g., Salary, Freelance, Business',
                        prefixIcon: const Icon(Icons.title),
                        border: const OutlineInputBorder(),
                        filled: true,
                        fillColor: Theme.of(context).cardTheme.color,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter an income title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Category selector
                    const Text(
                      'Income Category',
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
                              value: 'salary',
                              child: Row(
                                children: [
                                  Icon(Icons.work_outline),
                                  SizedBox(width: 12),
                                  Text('Salary'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'freelance',
                              child: Row(
                                children: [
                                  Icon(Icons.design_services_outlined),
                                  SizedBox(width: 12),
                                  Text('Freelance'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'business',
                              child: Row(
                                children: [
                                  Icon(Icons.business_outlined),
                                  SizedBox(width: 12),
                                  Text('Business'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'investment',
                              child: Row(
                                children: [
                                  Icon(Icons.trending_up_outlined),
                                  SizedBox(width: 12),
                                  Text('Investment'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'interest',
                              child: Row(
                                children: [
                                  Icon(Icons.monetization_on_outlined),
                                  SizedBox(width: 12),
                                  Text('Interest'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'other',
                              child: Row(
                                children: [
                                  Icon(Icons.more_horiz),
                                  SizedBox(width: 12),
                                  Text('Other'),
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
                    
                    // Payment Mode selector
                    const Text(
                      'Payment Mode',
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
                          value: _selectedPaymentMode,
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(
                              value: 'cash',
                              child: Row(
                                children: [
                                  Icon(Icons.money_outlined),
                                  SizedBox(width: 12),
                                  Text('Cash'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'upi',
                              child: Row(
                                children: [
                                  Icon(Icons.qr_code_outlined),
                                  SizedBox(width: 12),
                                  Text('UPI'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'bank',
                              child: Row(
                                children: [
                                  Icon(Icons.account_balance_outlined),
                                  SizedBox(width: 12),
                                  Text('Bank'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'card',
                              child: Row(
                                children: [
                                  Icon(Icons.credit_card_outlined),
                                  SizedBox(width: 12),
                                  Text('Card'),
                                ],
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedPaymentMode = value!;
                            });
                          },
                        ),
                      ),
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
                          lastDate: DateTime.now().add(const Duration(days: 1)),
                        );
                        
                        if (pickedDate != null) {
                          setState(() {
                            _selectedDate = pickedDate;
                          });
                        }
                      },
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
                      onPressed: _isLoading ? null : () => _saveIncome(context, incomeProvider),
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
                              'Save Income',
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

  void _saveIncome(BuildContext context, IncomeProvider incomeProvider) async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final income = Income(
          id: '', // Will be auto-generated by Firestore
          userId: authProvider.currentUserId!,
          amount: double.parse(_amountController.text),
          title: _titleController.text,
          category: _selectedCategory,
          paymentMode: _selectedPaymentMode,
          date: _selectedDate,
          notes: _notesController.text.isEmpty ? null : _notesController.text,
        );

        await incomeProvider.addIncome(income);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Income saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving income: \$e'),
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

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}