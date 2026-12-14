
import 'package:cloud_firestore/cloud_firestore.dart';
import 'Models/Product.dart';

class DataServices {

  // CREATE USER
  Future<void> createUser({
    required String uid,
    required String name,
    required String email,
    required String phone,
    required String dob,
    required String semester,
  }) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .set({
      'name': name,
      'email': email,
      'phone': phone,
      'dob': dob,
      'semester': semester,
    });
  }

  // READ USER
  Future<Map<String, dynamic>?> getUser(String uid) async {
    DocumentSnapshot document = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    if (document.exists) {
      return document.data() as Map<String, dynamic>;
    }

    return null;
  }

  // UPDATE USER
  Future<void> updateUser(
    String uid,
    Map<String, dynamic> updatedData,
  ) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .update(updatedData);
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
}
