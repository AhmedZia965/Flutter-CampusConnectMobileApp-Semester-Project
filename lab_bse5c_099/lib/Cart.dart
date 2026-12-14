
import 'package:flutter/material.dart';
import 'Checkout.dart';

class CartScreen extends StatefulWidget {
  final List<Map<String, String>> cartItems;

  const CartScreen({
    super.key,
    required this.cartItems,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  static const Color primaryColor = Color(0xFF18181B);
  static const Color accentColor = Color(0xFF059669);
  static const Color backgroundColor = Color(0xFFF4F4F5);
  static const Color textColor = Color(0xFF27272A);
  static const Color secondaryColor = Color(0xFF71717A);
  static const Color cardColor = Color(0xFFFFFFFF);

  int getPrice(String? price) {
    if (price == null) return 0;

    String numericPrice = price.replaceAll(RegExp(r'[^0-9]'), '');

    return int.tryParse(numericPrice) ?? 0;
  }

  List<Map<String, String>> get uniqueItems {
    Map<String, Map<String, String>> items = {};

    for (var item in widget.cartItems) {
      String name = item['name'] ?? '';
      items[name] = item;
    }

    return items.values.toList();
  }

  int getQuantity(String name) {
    return widget.cartItems
        .where((item) => item['name'] == name)
        .length;
  }

  int get totalPrice {
    int total = 0;

    for (var item in widget.cartItems) {
      total += getPrice(item['price']);
    }

    return total;
  }

  void decreaseQuantity(String name) {
    setState(() {
      int index = widget.cartItems.indexWhere(
        (item) => item['name'] == name,
      );

      if (index != -1) {
        widget.cartItems.removeAt(index);
      }
    });
  }

  void removeProduct(String name) {
    setState(() {
      widget.cartItems.removeWhere(
        (item) => item['name'] == name,
      );
    });
  }

  void increaseQuantity(Map<String, String> product) {
    setState(() {
      widget.cartItems.add(Map<String, String>.from(product));
    });
  }

  // Display Firebase Storage URLs or local asset images.
  Widget buildProductImage(String image) {
    if (image.isEmpty) {
      return const Icon(
        Icons.fastfood,
        size: 35,
        color: secondaryColor,
      );
    }

    if (image.startsWith('http')) {
      return Image.network(
        image,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            Icons.image_not_supported_outlined,
            size: 35,
            color: secondaryColor,
          );
        },
      );
    }

    return Image.asset(
      image,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(
          Icons.image_not_supported_outlined,
          size: 35,
          color: secondaryColor,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        title: const Text(
          'My Cart',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),

      body: widget.cartItems.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 80,
                    color: secondaryColor,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'Your cart is empty',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: uniqueItems.length,
                    itemBuilder: (context, index) {
                      Map<String, String> product =
                          uniqueItems[index];

                      String name = product['name'] ?? '';
                      String price = product['price'] ?? '';
                      String image = product['image'] ?? '';

                      int quantity = getQuantity(name);

                      return Card(
                        color: cardColor,
                        elevation: 1,
                        shadowColor: Colors.black12,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(
                            color: Color(0xFFE4E4E7),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Container(
                                width: 75,
                                height: 75,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: backgroundColor,
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: buildProductImage(image),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
                                      ),
                                    ),

                                    const SizedBox(height: 5),

                                    Text(
                                      price,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: accentColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),

                                    const SizedBox(height: 8),

                                    Row(
                                      children: [
                                        IconButton(
                                          onPressed: () {
                                            decreaseQuantity(name);
                                          },
                                          icon: const Icon(
                                            Icons.remove_circle_outline,
                                            color: accentColor,
                                          ),
                                        ),

                                        Text(
                                          '$quantity',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: textColor,
                                          ),
                                        ),

                                        IconButton(
                                          onPressed: () {
                                            increaseQuantity(product);
                                          },
                                          icon: const Icon(
                                            Icons.add_circle_outline,
                                            color: accentColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              IconButton(
                                onPressed: () {
                                  removeProduct(name);
                                },
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardColor,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 5,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),

                          Text(
                            '$totalPrice',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: accentColor,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accentColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              vertical: 15,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CheckoutScreen(
                                  cartItems: widget.cartItems,
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            'Proceed to Checkout',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
