import 'package:cloud_firestore/cloud_firestore.dart';

import '../Models/Orders.dart';

/// Thrown when an order asks for more of a product than is in stock.
/// The order is not saved and no stock is changed.
class InsufficientStockException implements Exception {
  final String productName;
  final int availableStock;

  InsufficientStockException(this.productName, this.availableStock);

  @override
  String toString() {
    if (availableStock <= 0) {
      return '$productName is out of stock.';
    }
    return 'Only $availableStock of $productName left in stock.';
  }
}

/// Firestore CRUD for orders ('orders' collection).
class OrderServices {
  // CREATE ORDER
  Future<String> createOrder(Orders order) async {
    DocumentReference document = FirebaseFirestore.instance
        .collection('orders')
        .doc();

    await document.set({
      ...order.toMap(),
      'orderDate': FieldValue.serverTimestamp(),
    });

    return document.id;
  }

  // CREATE ORDER AND REDUCE STOCK
  // Stock is checked and reduced in the same Firestore transaction as the
  // order is saved, so two customers cannot buy the last item twice.
  // Products whose stock was never set by the admin stay unlimited.
  Future<String> createOrderWithStock(Orders order) async {
    final firestore = FirebaseFirestore.instance;
    final orderReference = firestore.collection('orders').doc();

    await firestore.runTransaction((transaction) async {
      // Read every product first; a transaction cannot write before reads.
      final productSnapshots =
          <String, DocumentSnapshot<Map<String, dynamic>>>{};

      for (final item in order.items) {
        if (item.productId.isEmpty) continue;

        productSnapshots[item.productId] = await transaction.get(
          firestore.collection('products').doc(item.productId),
        );
      }

      for (final item in order.items) {
        if (item.productId.isEmpty) continue;

        final snapshot = productSnapshots[item.productId];
        if (snapshot == null || !snapshot.exists) continue;

        final rawStock = snapshot.data()?['stock'];
        final stock = rawStock is num
            ? rawStock.toInt()
            : int.tryParse(rawStock?.toString() ?? '');
        if (stock == null) continue;

        if (item.quantity > stock) {
          throw InsufficientStockException(item.productName, stock);
        }

        transaction.update(snapshot.reference, {
          'stock': stock - item.quantity,
        });
      }

      transaction.set(orderReference, {
        ...order.toMap(),
        'orderDate': FieldValue.serverTimestamp(),
      });
    });

    return orderReference.id;
  }

  // READ CUSTOMER ORDERS
  Future<List<Orders>> getCustomerOrders(String userId) async {
    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return Orders.fromMap(
        data is Map<String, dynamic> ? data : <String, dynamic>{},
        id: doc.id,
      );
    }).toList();
  }

  // READ ALL ORDERS (ADMIN)
  Future<List<Orders>> getAllOrders() async {
    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection('orders')
        .orderBy('orderDate', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return Orders.fromMap(
        data is Map<String, dynamic> ? data : <String, dynamic>{},
        id: doc.id,
      );
    }).toList();
  }

  // UPDATE ORDER STATUS (ADMIN)
  Future<void> updateOrderStatus(
    String orderId,
    String status,
  ) async {
    await FirebaseFirestore.instance
        .collection('orders')
        .doc(orderId)
        .update({
      'status': status,
    });
  }
}
