
import 'package:flutter/material.dart';

import '../Theme/AppTheme.dart';
import '../Theme/ThemeController.dart';
import 'Checkout.dart';
import '../FirestoreCrud/UserServices.dart';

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

  @override
  void initState() {
    super.initState();
    LastScreen.save('customer_cart');
  }
  Color get primaryColor => context.palette.primary;
  Color get accentColor => context.palette.accent;
  Color get onAccentColor => context.palette.onAccent;
  Color get accentTextColor => context.palette.accentText;
  Color get dangerColor => context.palette.danger;
  Color get dangerFillColor => context.palette.dangerFill;
  Color get warningColor => context.palette.warning;
  Color get infoColor => context.palette.info;
  Color get tealColor => context.palette.teal;
  Color get backgroundColor => context.palette.background;
  Color get textColor => context.palette.text;
  Color get secondaryColor => context.palette.secondaryText;
  Color get cardColor => context.palette.card;
  Color get borderColor => context.palette.border;
  Color get appBarColor => context.palette.appBar;

  int getPrice(String? price) {
    if (price == null) return 0;

    String numericPrice = price.replaceAll(RegExp(r'[^0-9]'), '');

    return int.tryParse(numericPrice) ?? 0;
  }

  String itemKey(Map<String, String> item) {
    final id = item['id'] ?? '';
    return id.isNotEmpty ? id : (item['name'] ?? '');
  }

  List<Map<String, String>> get uniqueItems {
    Map<String, Map<String, String>> items = {};

    for (var item in widget.cartItems) {
      items[itemKey(item)] = item;
    }

    return items.values.toList();
  }

  int getQuantity(String key) {
    return widget.cartItems
        .where((item) => itemKey(item) == key)
        .length;
  }

  int? getStock(Map<String, String> product) {
    return int.tryParse(product['stock'] ?? '');
  }

  int get totalPrice {
    int total = 0;

    for (var item in widget.cartItems) {
      total += getPrice(item['price']);
    }

    return total;
  }

  void decreaseQuantity(String key) {
    setState(() {
      int index = widget.cartItems.indexWhere(
        (item) => itemKey(item) == key,
      );

      if (index != -1) {
        widget.cartItems.removeAt(index);
      }
    });
  }

  void removeProduct(String key) {
    setState(() {
      widget.cartItems.removeWhere(
        (item) => itemKey(item) == key,
      );
    });
  }

  void increaseQuantity(Map<String, String> product) {
    final stock = getStock(product);
    final quantity = getQuantity(itemKey(product));

    if (stock != null && quantity >= stock) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            stock <= 0
                ? '${product['name']} is out of stock.'
                : 'Only $stock of ${product['name']} in stock.',
          ),
        ),
      );
      return;
    }

    setState(() {
      widget.cartItems.add(Map<String, String>.from(product));
    });
  }

  // Display Firebase Storage URLs or local asset images.
  Widget buildProductImage(String image) {
    if (image.isEmpty) {
      return Icon(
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
          return Icon(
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
        return Icon(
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
        backgroundColor: appBarColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        actions: const [ThemeToggleButton()],
      ),

      body: widget.cartItems.isEmpty
          ? Center(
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
                      String key = itemKey(product);
                      int? stock = getStock(product);

                      int quantity = getQuantity(key);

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
                          side: BorderSide(
                            color: borderColor,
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
                                  border: Border.all(color: borderColor),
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
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
                                      ),
                                    ),

                                    const SizedBox(height: 5),

                                    Text(
                                      price,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: accentTextColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),

                                    if (stock != null) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        stock <= 0
                                            ? 'Out of Stock'
                                            : '$stock in stock',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: stock <= 0
                                              ? dangerColor
                                              : accentColor,
                                        ),
                                      ),
                                    ],

                                    const SizedBox(height: 8),

                                    Row(
                                      children: [
                                        IconButton(
                                          onPressed: () {
                                            decreaseQuantity(key);
                                          },
                                          icon: Icon(
                                            Icons.remove_circle_outline,
                                            color: accentTextColor,
                                          ),
                                        ),

                                        Text(
                                          '$quantity',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: textColor,
                                          ),
                                        ),

                                        IconButton(
                                          onPressed:
                                              stock != null &&
                                                      quantity >= stock
                                                  ? null
                                                  : () {
                                                      increaseQuantity(
                                                        product,
                                                      );
                                                    },
                                          icon: Icon(
                                            Icons.add_circle_outline,
                                            color: stock != null &&
                                                    quantity >= stock
                                                ? secondaryColor
                                                : accentTextColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              IconButton(
                                onPressed: () {
                                  removeProduct(key);
                                },
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: dangerColor,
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
                    border: Border(
                      top: BorderSide(color: borderColor),
                    ),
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
                          Text(
                            'Total:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),

                          Text(
                            '$totalPrice',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: accentTextColor,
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
                            foregroundColor: onAccentColor,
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
