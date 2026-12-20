import 'package:cloud_firestore/cloud_firestore.dart';

import '../Models/Product.dart';
import 'StockAlertServices.dart';

/// Firestore CRUD for products ('products' collection), including the
/// admin-managed stock quantity.
class ProductServices {
  final StockAlertServices _stockAlertServices = StockAlertServices();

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

  // READ ALL PRODUCTS (LIVE)
  // Used by the admin stock screen so quantities stay up to date when
  // orders reduce stock.
  Stream<List<Product>> watchProducts() {
    return FirebaseFirestore.instance
        .collection('products')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Product.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  // READ ONE PRODUCT
  Future<Product?> getProduct(String id) async {
    DocumentSnapshot document = await FirebaseFirestore.instance
        .collection('products')
        .doc(id)
        .get();

    if (document.exists) {
      return Product.fromMap(
        document.id,
        document.data() as Map<String, dynamic>,
      );
    }

    return null;
  }

  // UPDATE PRODUCT
  // When stock goes from 0 back above 0, customers waiting for this
  // product get their back-in-stock alert.
  Future<void> updateProduct(Product product) async {
    final reference = FirebaseFirestore.instance
        .collection('products')
        .doc(product.id);

    final before = await reference.get();
    final previousStock = before.exists
        ? ((before.data() as Map<String, dynamic>)['stock'] as num?)
            ?.toInt()
        : null;

    await reference.update(product.toMap());

    final restocked = previousStock != null &&
        previousStock <= 0 &&
        product.stock != null &&
        product.stock! > 0;

    if (restocked) {
      await _stockAlertServices.markProductRestocked(product.id);
    }
  }

  // UPDATE STOCK QUANTITY ONLY (ADMIN STOCK SCREEN)
  // Only the stock field is written, so product details are untouched.
  // When stock goes from 0 back above 0, customers waiting for this
  // product get their back-in-stock alert.
  Future<void> updateStock(String productId, int quantity) async {
    if (quantity < 0) {
      throw ArgumentError('Stock quantity cannot be negative.');
    }

    final reference = FirebaseFirestore.instance
        .collection('products')
        .doc(productId);

    final before = await reference.get();
    final previousStock = before.exists
        ? ((before.data() as Map<String, dynamic>)['stock'] as num?)
            ?.toInt()
        : null;

    await reference.update({'stock': quantity});

    final restocked =
        previousStock != null && previousStock <= 0 && quantity > 0;

    if (restocked) {
      await _stockAlertServices.markProductRestocked(productId);
    }
  }

  // DELETE PRODUCT
  Future<void> deleteProduct(String id) async {
    await FirebaseFirestore.instance
        .collection('products')
        .doc(id)
        .delete();
  }
}
