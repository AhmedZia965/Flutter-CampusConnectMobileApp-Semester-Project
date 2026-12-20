import 'package:cloud_firestore/cloud_firestore.dart';

import '../Models/User.dart';

/// Firestore CRUD for customer user profiles ('users' collection).
class UserServices {
  // CREATE USER
  Future<void> createUser(User user) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({
      ...user.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // READ USER
  Future<User?> getUser(String uid) async {
    DocumentSnapshot document = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    if (document.exists) {
      return User.fromMap(
        document.id,
        document.data() as Map<String, dynamic>,
      );
    }

    return null;
  }

  // UPDATE USER
  Future<void> updateUser(User user) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .update(user.toMap());
  }
}
