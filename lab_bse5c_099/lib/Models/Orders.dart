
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
    return Orders(
      id: id,
      userId: map['userId'] ?? '',
      customerName: map['customerName'] ?? '',
      roomNumber: map['roomNumber'] ?? '',
      items: (map['items'] as List<dynamic>? ?? [])
          .map(
            (item) => OrderItem.fromMap(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
      totalAmount: (map['totalAmount'] as num?)?.toInt() ?? 0,
      orderDate: map['orderDate'] is Timestamp
          ? map['orderDate'] as Timestamp
          : Timestamp.now(),
      status: map['status'] ?? 'Pending',
      paymentMethod: map['paymentMethod'] ?? 'Cash on Delivery',
    );
  }
}

class OrderItem {
  final String productName;
  final String price;
  final int quantity;

  OrderItem({
    required this.productName,
    required this.price,
    required this.quantity,
  });

  // Convert OrderItem into a Map for Firestore.
  Map<String, dynamic> toMap() {
    return {
      'productName': productName,
      'price': price,
      'quantity': quantity,
    };
  }

  // Convert Firestore Map into an OrderItem.
  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productName: map['productName'] ?? '',
      price: map['price'] ?? '0',
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
    );
  }
}
