import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  static final FirebaseFirestore _instance = FirebaseFirestore.instance;
  
  static FirebaseFirestore get instance => _instance;
  
  static CollectionReference<Map<String, dynamic>> collection(String path) {
    return _instance.collection(path);
  }
  
  static DocumentReference<Map<String, dynamic>> doc(String path) {
    return _instance.doc(path);
  }
}