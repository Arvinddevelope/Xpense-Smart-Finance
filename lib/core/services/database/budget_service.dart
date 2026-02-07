import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/budget_model.dart';

class BudgetService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('budgets');

  Future<List<Budget>> getUserBudgets(String userId) async {
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot = await _collection
          .where('userId', isEqualTo: userId)
          .orderBy('startDate', descending: true)
          .get();
          
      return snapshot.docs.map((doc) => Budget.fromJson(doc.data())).toList();
    } catch (e) {
      throw Exception('Failed to fetch budgets: $e');
    }
  }

  Future<Budget> addBudget(Budget budget) async {
    try {
      DocumentReference docRef = await _collection.add(budget.toJson());
      return budget.copyWith(id: docRef.id);
    } catch (e) {
      throw Exception('Failed to add budget: $e');
    }
  }

  Future<void> updateBudget(Budget budget) async {
    try {
      await _collection.doc(budget.id).update(budget.toJson());
    } catch (e) {
      throw Exception('Failed to update budget: $e');
    }
  }

  Future<void> deleteBudget(String budgetId) async {
    try {
      await _collection.doc(budgetId).delete();
    } catch (e) {
      throw Exception('Failed to delete budget: $e');
    }
  }

  Future<void> updateBudgetSpentAmount(String budgetId, double spentAmount) async {
    try {
      await _collection.doc(budgetId).update({
        'spentAmount': spentAmount,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update budget spent amount: $e');
    }
  }
}