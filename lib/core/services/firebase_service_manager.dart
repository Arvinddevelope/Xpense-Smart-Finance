import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseServiceManager {
  static bool _initialized = false;
  static bool _initializing = false;
  static bool _firebaseAvailable = true;
  
  // Actual Firebase options from your configuration
  static const _firebaseOptions = FirebaseOptions(
    apiKey: "AIzaSyAEBRg9PFvyeNKY4xC11tLuOiQibMo5AOQ",
    authDomain: "daily-reward-bank.firebaseapp.com",
    projectId: "daily-reward-bank",
    storageBucket: "daily-reward-bank.firebasestorage.app",
    messagingSenderId: "248743375062",
    appId: "1:248743375062:android:2a0a8fa69061cec7ef9977",
  );
  
  static Future<void> initialize() async {
    if (_initialized) return;
    if (_initializing) {
      // Wait for existing initialization to complete
      while (_initializing) {
        await Future.delayed(Duration(milliseconds: 10));
      }
      return;
    }
    
    _initializing = true;
    
    try {
      // Try to initialize Firebase with the actual configuration
      await Firebase.initializeApp(options: _firebaseOptions);
      print('Firebase Service Manager: Firebase initialized successfully with actual config');
      _initialized = true;
    } on FirebaseException catch (e) {
      print('Firebase Service Manager: FirebaseException caught: $e');
      if (e.code == 'no-app' || 
          e.message?.contains('FirebaseOptions cannot be null') == true ||
          e.message?.contains('No Firebase App') == true) {
        print('Firebase Service Manager: Firebase not configured properly. Running in offline mode.');
        _firebaseAvailable = false;
        _initialized = true;
      } else {
        print('Firebase Service Manager: Other Firebase error: $e');
        _firebaseAvailable = false;
        _initialized = true;
      }
    } catch (e) {
      print('Firebase Service Manager: General initialization error: $e');
      print('Running in offline mode');
      _firebaseAvailable = false;
      _initialized = true;
    } finally {
      _initializing = false;
    }
  }
  
  static bool get isInitialized => _initialized;
  static bool get isFirebaseAvailable => _firebaseAvailable && _initialized;
  
  static FirebaseAuth get auth {
    if (!_initialized) {
      throw Exception('Firebase not initialized. Call FirebaseServiceManager.initialize() first.');
    }
    if (!_firebaseAvailable) {
      throw Exception('Firebase not available. App is running in offline mode.');
    }
    return FirebaseAuth.instance;
  }
  
  static FirebaseFirestore get firestore {
    if (!_initialized) {
      throw Exception('Firebase not initialized. Call FirebaseServiceManager.initialize() first.');
    }
    if (!_firebaseAvailable) {
      throw Exception('Firebase not available. App is running in offline mode.');
    }
    return FirebaseFirestore.instance;
  }
}