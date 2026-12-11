class Product {
  final String id;
  final String name;
  final String price;
  final String image;
  final String category;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.category,
  });

  // Convert Product object into a Map for Firestore.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'image': image,
      'category': category,
    };
  }

  // Convert Firestore data into a Product object.
  factory Product.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return Product(
      id: id,
      name: map['name'] ?? '',
      price: map['price'] ?? '',
      image: map['image'] ?? '',
      category: map['category'] ?? '',
    );
  }
}