import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/category_model.dart';

class CategoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('categories');

  Future<List<Category>> getAllCategories() async {
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot = await _collection.get();
      return snapshot.docs.map((doc) => Category.fromJson(doc.data())).toList();
    } catch (e) {
      throw Exception('Failed to fetch categories: $e');
    }
  }

  Future<List<Category>> getCategoriesByType(String type) async {
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot = await _collection
          .where('type', isEqualTo: type)
          .get();
      return snapshot.docs.map((doc) => Category.fromJson(doc.data())).toList();
    } catch (e) {
      throw Exception('Failed to fetch categories by type: $e');
    }
  }

  Future<Category> addCategory(Category category) async {
    try {
      DocumentReference docRef = await _collection.add(category.toJson());
      return category.copyWith(id: docRef.id);
    } catch (e) {
      throw Exception('Failed to add category: $e');
    }
  }

  Future<void> updateCategory(Category category) async {
    try {
      await _collection.doc(category.id).update(category.toJson());
    } catch (e) {
      throw Exception('Failed to update category: $e');
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    try {
      await _collection.doc(categoryId).delete();
    } catch (e) {
      throw Exception('Failed to delete category: $e');
    }
  }
}