import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadImage(File image, String path) async {
    try {
      Reference ref = _storage.ref().child(path);
      UploadTask uploadTask = ref.putFile(image);
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  Future<String> uploadReceiptImage(XFile image, String userId) async {
    String fileName = 'receipts/${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    File imageFile = File(image.path);
    return await uploadImage(imageFile, fileName);
  }

  Future<String> uploadProfileImage(XFile image, String userId) async {
    String fileName = 'profiles/${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    File imageFile = File(image.path);
    return await uploadImage(imageFile, fileName);
  }

  Future<void> deleteImage(String imagePath) async {
    try {
      Reference ref = _storage.ref().child(imagePath);
      await ref.delete();
    } catch (e) {
      throw Exception('Failed to delete image: $e');
    }
  }
}