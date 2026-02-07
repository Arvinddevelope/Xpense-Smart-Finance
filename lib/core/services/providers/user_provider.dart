import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/user_model.dart';
import '../database/firestore_service.dart';
import '../../constants.dart';

class UserProvider extends ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  Future<void> loadCurrentUser(String userId) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      DocumentSnapshot<Map<String, dynamic>> userDoc = await FirestoreService
          .doc('${AppConstants.usersCollection}/$userId')
          .get();
      
      if (userDoc.exists) {
        _currentUser = User.fromJson(userDoc.data()!);
      }
    } catch (e) {
      print('Error loading user: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateUser(User user) async {
    try {
      await FirestoreService
          .doc('${AppConstants.usersCollection}/${user.id}')
          .update(user.toJson());
      
      _currentUser = user;
      notifyListeners();
      return true;
    } catch (e) {
      print('Error updating user: $e');
      return false;
    }
  }

  Future<bool> updateUserName(String newName) async {
    if (_currentUser != null) {
      User updatedUser = _currentUser!.copyWith(name: newName, updatedAt: DateTime.now());
      return await updateUser(updatedUser);
    }
    return false;
  }

  Future<bool> updateUserPhone(String newPhone) async {
    if (_currentUser != null) {
      User updatedUser = _currentUser!.copyWith(phone: newPhone, updatedAt: DateTime.now());
      return await updateUser(updatedUser);
    }
    return false;
  }

  Future<bool> updateUserProfileImage(String newImageUrl) async {
    if (_currentUser != null) {
      User updatedUser = _currentUser!.copyWith(profilePictureUrl: newImageUrl, updatedAt: DateTime.now());
      return await updateUser(updatedUser);
    }
    return false;
  }

  Future<bool> updateUserCurrency(String newCurrency) async {
    if (_currentUser != null) {
      User updatedUser = _currentUser!.copyWith(currency: newCurrency, updatedAt: DateTime.now());
      return await updateUser(updatedUser);
    }
    return false;
  }
}