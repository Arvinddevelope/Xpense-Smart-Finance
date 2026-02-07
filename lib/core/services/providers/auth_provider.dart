import 'package:flutter/material.dart';
import '../auth/auth_service.dart';
import '../../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  User? _currentUser;

  User? get currentUser => _currentUser;
  String? get currentUserId => _currentUser?.id;

  AuthProvider() {
    _authService.user.listen(_onAuthStateChanged);
  }

  void _onAuthStateChanged(User? user) {
    _currentUser = user;
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    try {
      final user = await _authService.signInWithEmailAndPassword(email, password);
      _currentUser = user;
      notifyListeners();
      return true;
    } catch (e) {
      print('Sign in error: \$e');
      rethrow;
    }
  }

  Future<bool> signUp(String email, String password, String name) async {
    try {
      final user = await _authService.signUpWithEmailAndPassword(email, password, name);
      _currentUser = user;
      notifyListeners();
      return true;
    } catch (e) {
      print('Sign up error: \$e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> resetPassword(String email) async {
    await _authService.sendPasswordResetEmail(email);
  }
}