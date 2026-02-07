import '../services/firebase_service_manager.dart';

class FirebaseConfig {
  static Future<void> initializeApp() async {
    await FirebaseServiceManager.initialize();
  }
}