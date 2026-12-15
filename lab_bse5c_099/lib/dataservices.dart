
import 'package:cloud_firestore/cloud_firestore.dart';

import 'Models/Product.dart';
import 'Models/User.dart';
import 'Models/Orders.dart';

class DataServices {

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

  // CREATE PRODUCT
  Future<void> addProduct(Product product) async {
    await FirebaseFirestore.instance
        .collection('products')
        .doc(product.id)
        .set(product.toMap());
  }

  // READ ALL PRODUCTS
  Future<List<Product>> getProducts() async {
    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection('products')
        .get();

    return snapshot.docs.map((doc) {
      return Product.fromMap(
        doc.id,
        doc.data() as Map<String, dynamic>,
      );
    }).toList();
  }

  // UPDATE PRODUCT
  Future<void> updateProduct(Product product) async {
    await FirebaseFirestore.instance
        .collection('products')
        .doc(product.id)
        .update(product.toMap());
  }

  // DELETE PRODUCT
  Future<void> deleteProduct(String id) async {
    await FirebaseFirestore.instance
        .collection('products')
        .doc(id)
        .delete();
  }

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

  // READ CUSTOMER ORDERS
  Future<List<Orders>> getCustomerOrders(String userId) async {
    print('Searching orders for UID: $userId');

    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .get();

    print('Orders found: ${snapshot.docs.length}');

    return snapshot.docs.map((doc) {
      print('Order ID: ${doc.id}');
      print('Order Data: ${doc.data()}');

      return Orders.fromMap(
        doc.data() as Map<String, dynamic>,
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
      return Orders.fromMap(
        doc.data() as Map<String, dynamic>,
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
