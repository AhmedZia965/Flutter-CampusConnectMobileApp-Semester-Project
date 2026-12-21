import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../Models/CampusNews.dart';

/// Firestore CRUD for admin-uploaded campus news ('campusNews'
/// collection). Customers read the live list on the Campus News
/// screen; only the admin creates or deletes announcements.
class CampusNewsServices {
  CollectionReference<Map<String, dynamic>> get _news =>
      FirebaseFirestore.instance.collection('campusNews');

  // CREATE NEWS (admin upload). The upload time is the server
  // timestamp so customers see when it was actually posted.
  Future<void> addNews(CampusNews news) async {
    await _news.add({
      ...news.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // READ NEWS (live, newest first).
  Stream<List<CampusNews>> watchNews() {
    return _news
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      final List<CampusNews> news = snapshot.docs
          .map((doc) => CampusNews.fromMap(doc.data(), id: doc.id))
          .toList();

      return news;
    }).handleError((Object error, StackTrace stackTrace) {
      debugPrint('Campus news stream failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      throw error;
    });
  }

  // DELETE NEWS (admin removes an announcement).
  Future<void> deleteNews(String newsId) async {
    await _news.doc(newsId).delete();
  }
}
