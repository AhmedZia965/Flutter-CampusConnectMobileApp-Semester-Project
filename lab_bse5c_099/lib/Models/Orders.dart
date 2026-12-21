
import 'package:cloud_firestore/cloud_firestore.dart';

class Orders {
  final String? id;
  final String userId;
  final String customerName;
  final String roomNumber;
  final List<OrderItem> items;
  final int totalAmount;
  final Timestamp orderDate;
  final String status;
  final String paymentMethod;

  Orders({
    this.id,
    required this.userId,
    required this.customerName,
    required this.roomNumber,
    required this.items,
    required this.totalAmount,
    required this.orderDate,
    this.status = 'Pending',
    this.paymentMethod = 'Cash on Delivery',
  });

  // Convert Orders object into a Map for Firestore.
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'customerName': customerName,
      'roomNumber': roomNumber,
      'items': items.map((item) => item.toMap()).toList(),
      'totalAmount': totalAmount,
      'orderDate': orderDate,
      'status': status,
      'paymentMethod': paymentMethod,
    };
  }

  // Convert Firestore document into an Orders object.
  factory Orders.fromMap(
    Map<String, dynamic> map, {
    String? id,
  }) {
    // Bad/legacy documents degrade to safe defaults instead of
    // crashing the whole orders list.
    final rawItems = map['items'];
    final rawTotal = map['totalAmount'];
    return Orders(
      id: id,
      userId: map['userId']?.toString() ?? '',
      customerName: map['customerName']?.toString() ?? '',
      roomNumber: map['roomNumber']?.toString() ?? '',
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => OrderItem.fromMap(
                  item.map(
                    (key, value) =>
                        MapEntry(key.toString(), value),
                  ),
                ),
              )
              .toList()
          : <OrderItem>[],
      totalAmount: rawTotal is num
          ? rawTotal.toInt()
          : int.tryParse(rawTotal?.toString() ?? '') ?? 0,
      orderDate: map['orderDate'] is Timestamp
          ? map['orderDate'] as Timestamp
          : Timestamp.now(),
      status: map['status']?.toString() ?? 'Pending',
      paymentMethod:
          map['paymentMethod']?.toString() ?? 'Cash on Delivery',
    );
  }
}

class OrderItem {
  /// Firestore product document id. Empty for orders placed before
  /// inventory management was added.
  final String productId;
  final String productName;
  final String price;
  final int quantity;

  OrderItem({
    this.productId = '',
    required this.productName,
    required this.price,
    required this.quantity,
  });

  // Convert OrderItem into a Map for Firestore.
  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'price': price,
      'quantity': quantity,
    };
  }

  // Convert Firestore Map into an OrderItem.
  factory OrderItem.fromMap(Map<String, dynamic> map) {
    final rawQuantity = map['quantity'];
    return OrderItem(
      productId: map['productId']?.toString() ?? '',
      productName: map['productName']?.toString() ?? '',
      price: map['price']?.toString() ?? '0',
      quantity: rawQuantity is num
          ? rawQuantity.toInt()
          : int.tryParse(rawQuantity?.toString() ?? '') ?? 0,
    );
  }
}
