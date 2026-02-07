import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/expense_model.dart';

class ExpenseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _getUserExpenseCollection(String userId) =>
      _firestore.collection('users').doc(userId).collection('expenses');

  Future<List<Expense>> getUserExpenses(String userId) async {
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot = await _getUserExpenseCollection(userId)
          .orderBy('date', descending: true)
          .get();
          
      return snapshot.docs.map((doc) {
        // Add the document ID to the data
        Map<String, dynamic> data = doc.data();
        data['id'] = doc.id;
        return Expense.fromJson(data);
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch expenses: $e');
    }
  }

  Future<Expense> addExpense(Expense expense) async {
    try {
      DocumentReference docRef = await _getUserExpenseCollection(expense.userId).add(expense.toJson());
      return expense.copyWith(id: docRef.id);
    } catch (e) {
      throw Exception('Failed to add expense: $e');
    }
  }

  Future<void> updateExpense(Expense expense) async {
    try {
      await _getUserExpenseCollection(expense.userId).doc(expense.id).update(expense.toJson());
    } catch (e) {
      throw Exception('Failed to update expense: $e');
    }
  }

  Future<void> deleteExpense(String expenseId, String userId) async {
    try {
      await _getUserExpenseCollection(userId).doc(expenseId).delete();
    } catch (e) {
      throw Exception('Failed to delete expense: $e');
    }
  }
}