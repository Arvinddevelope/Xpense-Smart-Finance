import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/user_model.dart' as UserModel;
import '../firebase_service_manager.dart';

class AuthService {
  // Lazy initialization through FirebaseServiceManager
  FirebaseAuth get _auth => FirebaseServiceManager.auth;
  FirebaseFirestore get _firestore => FirebaseServiceManager.firestore;

  UserModel.User? getCurrentUser() {
    try {
      final firebaseUser = _auth.currentUser;
      return firebaseUser != null ? UserModel.User.fromJson({
        'id': firebaseUser.uid,
        'email': firebaseUser.email,
        'name': firebaseUser.displayName ?? 'User',
        'createdAt': Timestamp.now(),
      }) : null;
    } catch (e) {
      print('AuthService: Error getting current user: $e');
      return null;
    }
  }

  Stream<UserModel.User?> get user {
    try {
      return _auth.authStateChanges().map((firebaseUser) {
        if (firebaseUser != null) {
          return UserModel.User.fromJson({
            'id': firebaseUser.uid,
            'email': firebaseUser.email,
            'name': firebaseUser.displayName ?? 'User',
            'createdAt': Timestamp.now(),
          });
        }
        return null;
      });
    } catch (e) {
      print('AuthService: Error in auth state changes: $e');
      return Stream.value(null);
    }
  }

  Future<UserModel.User> signInWithEmailAndPassword(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      final userDoc = await _firestore.collection('users').doc(result.user!.uid).get();
      
      if (!userDoc.exists) {
        throw Exception('User data not found');
      }
      
      final userData = userDoc.data()!;
      return UserModel.User.fromJson({
        'id': result.user!.uid,
        'email': result.user!.email!,
        'name': userData['name'],
        'profilePictureUrl': userData['profilePictureUrl'],
        'createdAt': userData['createdAt'],
        'currency': userData['currency'] ?? 'USD',
      });
    } catch (e) {
      throw Exception(_handleAuthError(e));
    }
  }

  Future<UserModel.User> signUpWithEmailAndPassword(String email, String password, String name) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Create user document in Firestore
      await _firestore.collection('users').doc(result.user!.uid).set({
        'id': result.user!.uid,
        'email': email,
        'name': name,
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
        'currency': 'USD',
      });
      
      return UserModel.User.fromJson({
        'id': result.user!.uid,
        'email': result.user!.email!,
        'name': name,
        'createdAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception(_handleAuthError(e));
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print('AuthService: Error signing out: $e');
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw Exception(_handlePasswordResetError(e));
    }
  }
  
  String _handleAuthError(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'Email is already in use';
        case 'invalid-email':
          return 'Invalid email format';
        case 'weak-password':
          return 'Password is too weak';
        case 'user-not-found':
          return 'No user found with this email';
        case 'wrong-password':
          return 'Incorrect password';
        case 'too-many-requests':
          return 'Too many requests. Please try again later.';
        default:
          return 'An error occurred. Please try again.';
      }
    }
    return 'An error occurred. Please try again.';
  }
  
  String _handlePasswordResetError(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Invalid email format';
        case 'user-not-found':
          return 'No user found with this email';
        default:
          return 'Failed to send reset email. Please try again.';
      }
    }
    return 'Failed to send reset email. Please try again.';
  }
}