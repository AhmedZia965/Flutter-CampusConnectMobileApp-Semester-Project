
import 'package:cloud_firestore/cloud_firestore.dart';

class DataServices {
  // CREATE USER
  Future<void> createUser({
    required String uid,
    required String name,
    required String email,
    required String phone,
    required String dob,
    required String semester,
  }) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .set({
      'name': name,
      'email': email,
      'phone': phone,
      'dob': dob,
      'semester': semester,
    });
  }

  // READ USER
  Future<Map<String, dynamic>?> getUser(String uid) async {
    DocumentSnapshot document = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    if (document.exists) {
      return document.data() as Map<String, dynamic>;
    }

    return null;
  }
}
