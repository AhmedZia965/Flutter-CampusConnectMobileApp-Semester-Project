import 'package:cloud_firestore/cloud_firestore.dart';

/// A customer's request to be told when an out-of-stock product is
/// available again.
class StockAlert {
  final String? id;
  final String userId;
  final String userEmail;
  final String productId;
  final String productName;

  /// 'waiting' while the product is still out of stock, then 'notified'
  /// once the admin restocks it.
  final String status;

  final Timestamp? createdAt;
  final Timestamp? notifiedAt;

  StockAlert({
    this.id,
    required this.userId,
    required this.userEmail,
    required this.productId,
    required this.productName,
    this.status = 'waiting',
    this.createdAt,
    this.notifiedAt,
  });

  bool get isWaiting => status == 'waiting';

  bool get isNotified => status == 'notified';

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userEmail': userEmail,
      'productId': productId,
      'productName': productName,
      'status': status,
    };
  }

  factory StockAlert.fromMap(
    Map<String, dynamic> map, {
    String? id,
  }) {
    return StockAlert(
      id: id,
      userId: map['userId']?.toString() ?? '',
      userEmail: map['userEmail']?.toString() ?? '',
      productId: map['productId']?.toString() ?? '',
      productName: map['productName']?.toString() ?? '',
      status: map['status']?.toString() ?? 'waiting',
      createdAt: map['createdAt'] is Timestamp
          ? map['createdAt'] as Timestamp
          : null,
      notifiedAt: map['notifiedAt'] is Timestamp
          ? map['notifiedAt'] as Timestamp
          : null,
    );
  }
}
