import 'package:cloud_firestore/cloud_firestore.dart';

/// A campus news announcement uploaded by the admin and shown to
/// customers on the Campus News screen.
class CampusNews {
  final String? id;
  final String title;
  final String body;

  /// Optional image link. Empty when the announcement has no image.
  final String imageUrl;

  /// Admin account that uploaded the announcement.
  final String createdBy;
  final String createdByEmail;

  /// Server upload time. Null briefly while Firestore confirms the
  /// server timestamp for a just-uploaded announcement.
  final Timestamp? createdAt;

  CampusNews({
    this.id,
    required this.title,
    required this.body,
    this.imageUrl = '',
    required this.createdBy,
    this.createdByEmail = '',
    this.createdAt,
  });

  bool get hasImage => imageUrl.trim().isNotEmpty;

  /// Upload date and time shown to customers, e.g.
  /// "21 Dec 2026, 12:30 AM".
  String get formattedUploadTime {
    final timestamp = createdAt;
    if (timestamp == null) return 'Just now';

    final date = timestamp.toDate();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    var hour = date.hour % 12;
    if (hour == 0) hour = 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour < 12 ? 'AM' : 'PM';

    return '${date.day} ${months[date.month - 1]} ${date.year}, '
        '$hour:$minute $period';
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'body': body,
      'imageUrl': imageUrl,
      'createdBy': createdBy,
      'createdByEmail': createdByEmail,
    };
  }

  factory CampusNews.fromMap(
    Map<String, dynamic> map, {
    String? id,
  }) {
    return CampusNews(
      id: id,
      title: map['title']?.toString() ?? '',
      body: map['body']?.toString() ?? '',
      imageUrl: map['imageUrl']?.toString() ?? '',
      createdBy: map['createdBy']?.toString() ?? '',
      createdByEmail: map['createdByEmail']?.toString() ?? '',
      createdAt: map['createdAt'] is Timestamp
          ? map['createdAt'] as Timestamp
          : null,
    );
  }
}
