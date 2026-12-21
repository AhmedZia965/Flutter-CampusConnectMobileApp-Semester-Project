import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

    final data = document.data();
    if (document.exists && data is Map<String, dynamic>) {
      return User.fromMap(document.id, data);
    }

    return null;
  }

  // CHECK ADMIN
  /// Same check as AdminLoginScreen: an 'admins/{uid}' document whose
  /// role is 'admin'. Used to restore an admin session on app start.
  Future<bool> isAdmin(String uid) async {
    DocumentSnapshot document = await FirebaseFirestore.instance
        .collection('admins')
        .doc(uid)
        .get();

    if (!document.exists) {
      return false;
    }

    final data = document.data();
    return data is Map<String, dynamic> && data['role'] == 'admin';
  }

  // UPDATE USER
  Future<void> updateUser(User user) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .update(user.toMap());
  }
}

/// Remembers the last key screen the signed-in user was on, so a
/// refresh/restart can restore it (see SplashScreen). Role safety is
/// enforced at restore time: a saved admin screen is only restored
/// for a verified admin, a saved customer screen only for a customer.
class LastScreen {
  static const String _key = 'lastScreen';

  /// Lets the role home screens (Admin Dashboard / customer Home)
  /// record themselves again when the user navigates back to them,
  /// so a stale sub-screen is not restored after refresh.
  static final RouteObserver<PageRoute<dynamic>> routeObserver =
      RouteObserver<PageRoute<dynamic>>();

  // These never throw: remembering the last screen is a nicety, and
  // callers fire save() without awaiting it.
  static Future<void> save(String screen) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, screen);
    } catch (error, stackTrace) {
      debugPrint('LastScreen save failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  static Future<String?> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_key);
    } catch (error, stackTrace) {
      debugPrint('LastScreen read failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return null;
    }
  }

  static Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (error, stackTrace) {
      debugPrint('LastScreen clear failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}
