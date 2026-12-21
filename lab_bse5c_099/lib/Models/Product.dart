class Product {
  final String id;
  final String name;
  final String price;
  final String image;
  final String category;

  /// Available stock quantity set by the admin.
  ///
  /// Null means stock has not been set for this product yet (products that
  /// existed before inventory management). Those products stay available
  /// until the admin sets a quantity, so nothing suddenly goes out of stock.
  final int? stock;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.category,
    this.stock,
  });

  bool get isOutOfStock => stock != null && stock! <= 0;

  bool get isLowStock => stock != null && stock! > 0 && stock! <= 5;

  // Convert Product object into a Map for Firestore.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'image': image,
      'category': category,
      if (stock != null) 'stock': stock,
    };
  }

  // Convert Firestore data into a Product object.
  factory Product.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    // Malformed/legacy field types must never crash a product list.
    final rawStock = map['stock'];
    return Product(
      id: id,
      name: map['name']?.toString() ?? '',
      price: map['price']?.toString() ?? '',
      image: map['image']?.toString() ?? '',
      category: map['category']?.toString() ?? '',
      stock: rawStock is num
          ? rawStock.toInt()
          : int.tryParse(rawStock?.toString() ?? ''),
    );
  }
}
