import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../Models/StockAlert.dart';

/// Firestore CRUD for back-in-stock alert requests ('stockAlerts'
/// collection). Alerts are shown inside the app; no push notification
/// service is used.
class StockAlertServices {
  CollectionReference<Map<String, dynamic>> get _alerts =>
      FirebaseFirestore.instance.collection('stockAlerts');

  // CREATE ALERT (one active request per customer per product).
  // Returns false when the customer already has an active request.
  Future<bool> requestAlert(StockAlert alert) async {
    final existing = await _alerts
        .where('userId', isEqualTo: alert.userId)
        .get();

    final alreadyRequested = existing.docs.any((doc) {
      final data = doc.data();
      return data['productId'] == alert.productId &&
          (data['status'] == 'waiting' || data['status'] == 'notified');
    });

    if (alreadyRequested) {
      return false;
    }

    await _alerts.add({
      ...alert.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    return true;
  }

  // READ CUSTOMER ALERTS (live, newest first).
  Stream<List<StockAlert>> watchUserAlerts(String userId) {
    return _alerts
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final alerts = snapshot.docs
          .map((doc) => StockAlert.fromMap(doc.data(), id: doc.id))
          .toList();

      alerts.sort((a, b) {
        final aTime = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final bTime = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return bTime.compareTo(aTime);
      });

      return alerts;
    }).handleError((Object error, StackTrace stackTrace) {
      debugPrint('Stock alert stream failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      throw error;
    });
  }

  // DELETE ALERT (customer cancels a request or dismisses a notification).
  Future<void> deleteAlert(String alertId) async {
    await _alerts.doc(alertId).delete();
  }

  // UPDATE: product restocked, so every waiting request for it is notified.
  Future<void> markProductRestocked(String productId) async {
    final snapshot =
        await _alerts.where('productId', isEqualTo: productId).get();

    final waiting = snapshot.docs
        .where((doc) => doc.data()['status'] == 'waiting')
        .toList();

    if (waiting.isEmpty) return;

    final batch = FirebaseFirestore.instance.batch();

    for (final doc in waiting) {
      batch.update(doc.reference, {
        'status': 'notified',
        'notifiedAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }
}
