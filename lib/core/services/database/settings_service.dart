import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/user_settings_model.dart';

class SettingsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get user settings
  Future<UserSettings> getUserSettings(String userId) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('settings')
          .doc('preferences')
          .get();

      if (doc.exists) {
        return UserSettings.fromJson(doc.data() as Map<String, dynamic>);
      } else {
        // Create default settings if none exist
        final defaultSettings = UserSettings.defaultSettings(userId: userId);
        await createUserSettings(defaultSettings);
        return defaultSettings;
      }
    } catch (e) {
      // Return default settings if there's an error
      return UserSettings.defaultSettings(userId: userId);
    }
  }

  // Create user settings
  Future<void> createUserSettings(UserSettings settings) async {
    try {
      await _firestore
          .collection('users')
          .doc(settings.userId)
          .collection('settings')
          .doc('preferences')
          .set(settings.toJson());
    } catch (e) {
      throw Exception('Failed to create user settings: $e');
    }
  }

  // Update user settings
  Future<void> updateUserSettings(UserSettings settings) async {
    try {
      final updatedSettings = settings.copyWith(updatedAt: DateTime.now());
      await _firestore
          .collection('users')
          .doc(settings.userId)
          .collection('settings')
          .doc('preferences')
          .update(updatedSettings.toJson());
    } catch (e) {
      throw Exception('Failed to update user settings: $e');
    }
  }

  // Update specific setting
  Future<void> updateSetting(String userId, String field, dynamic value) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('settings')
          .doc('preferences')
          .update({
        field: value,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update setting: $e');
    }
  }

  // Delete user settings
  Future<void> deleteUserSettings(String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('settings')
          .doc('preferences')
          .delete();
    } catch (e) {
      throw Exception('Failed to delete user settings: $e');
    }
  }
}