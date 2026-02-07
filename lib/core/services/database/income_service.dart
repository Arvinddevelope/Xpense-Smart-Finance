import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/income_model.dart';

class IncomeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _getUserIncomeCollection(String userId) =>
      _firestore.collection('users').doc(userId).collection('incomes');

  Future<List<Income>> getUserIncome(String userId) async {
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot = await _getUserIncomeCollection(userId)
          .orderBy('date', descending: true)
          .get();
          
      return snapshot.docs.map((doc) {
        // Add the document ID to the data
        Map<String, dynamic> data = doc.data();
        data['id'] = doc.id;
        return Income.fromJson(data);
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch income: $e');
    }
  }

  Future<Income> addIncome(Income income) async {
    try {
      DocumentReference docRef = await _getUserIncomeCollection(income.userId).add(income.toJson());
      return income.copyWith(id: docRef.id);
    } catch (e) {
      throw Exception('Failed to add income: $e');
    }
  }

  Future<void> updateIncome(Income income) async {
    try {
      await _getUserIncomeCollection(income.userId).doc(income.id).update(income.toJson());
    } catch (e) {
      throw Exception('Failed to update income: $e');
    }
  }

  Future<void> deleteIncome(String incomeId, String userId) async {
    try {
      await _getUserIncomeCollection(userId).doc(incomeId).delete();
    } catch (e) {
      throw Exception('Failed to delete income: $e');
    }
  }
}