
import 'package:flutter/material.dart';

class CheckoutScreen extends StatefulWidget {
  final List<Map<String, String>> cartItems;

  const CheckoutScreen({
    super.key,
    required this.cartItems,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const Color primaryColor = Color(0xFF18181B);
  static const Color accentColor = Color(0xFF059669);
  static const Color backgroundColor = Color(0xFFF4F4F5);
  static const Color textColor = Color(0xFF27272A);
  static const Color secondaryColor = Color(0xFF71717A);
  static const Color cardColor = Color(0xFFFFFFFF);

  final TextEditingController roomController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  int getPrice(String price) {
    return int.tryParse(
          price.replaceAll(RegExp(r'[^0-9]'), ''),
        ) ??
        0;
  }

  Map<String, List<Map<String, String>>> get groupedItems {
    Map<String, List<Map<String, String>>> grouped = {};

    for (var item in widget.cartItems) {
      String name = item['name'] ?? '';

      if (!grouped.containsKey(name)) {
        grouped[name] = [];
      }

      grouped[name]!.add(item);
    }

    return grouped;
  }

  int get totalPrice {
    int total = 0;

    for (var item in widget.cartItems) {
      total += getPrice(item['price'] ?? '0');
    }

    return total;
  }

  @override
  void dispose() {
    roomController.dispose();
    super.dispose();
  }

  void placeOrder() {
    if (widget.cartItems.isEmpty) {
      return;
    }

    if (_formKey.currentState!.validate()) {
      // All fields are valid.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Checkout',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        centerTitle: true,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Form(
            key: _formKey,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // CHECKOUT INTRODUCTION

                const Text(
                  'Complete Your Order',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Review your items and provide delivery details.',
                  style: TextStyle(
                    fontSize: 13,
                    color: secondaryColor,
                  ),
                ),

                const SizedBox(height: 28),

                // CURRENT CART ITEMS

                Row(
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      color: accentColor,
                      size: 22,
                    ),
                    const SizedBox(width: 9),
                    const Text(
                      'Order Items',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${widget.cartItems.length} items',
                      style: const TextStyle(
                        color: secondaryColor,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                if (widget.cartItems.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          size: 45,
                          color: secondaryColor,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Your cart is empty',
                          style: TextStyle(
                            fontSize: 16,
                            color: secondaryColor,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...groupedItems.entries.map((entry) {
                    final item = entry.value.first;
                    final quantity = entry.value.length;
                    final price = getPrice(item['price'] ?? '0');
                    final itemTotal = price * quantity;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 11),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFE4E4E7),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFD1FAE5),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Icon(
                              Icons.shopping_bag_outlined,
                              color: accentColor,
                              size: 25,
                            ),
                          ),

                          const SizedBox(width: 13),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['name'] ?? '',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: textColor,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  'Rs. $price × $quantity',
                                  style: const TextStyle(
                                    color: secondaryColor,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 8),

                          Text(
                            'Rs. $itemTotal',
                            style: const TextStyle(
                              color: accentColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                const SizedBox(height: 22),

                // ORDER SUMMARY

                const Row(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      color: accentColor,
                      size: 22,
                    ),
                    SizedBox(width: 9),
                    Text(
                      'Order Summary',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFE4E4E7),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Subtotal',
                            style: TextStyle(
                              color: secondaryColor,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            'Rs. $totalPrice',
                            style: const TextStyle(
                              color: textColor,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),

                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 15),
                        child: Divider(
                          color: Color(0xFFE4E4E7),
                          height: 1,
                        ),
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Amount',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),

                          Text(
                            'Rs. $totalPrice',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: accentColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // DELIVERY INFORMATION

                const Row(
                  children: [
                    Icon(
                      Icons.local_shipping_outlined,
                      color: accentColor,
                      size: 22,
                    ),
                    SizedBox(width: 9),
                    Text(
                      'Delivery Information',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                Container(
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFE4E4E7),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Room Number',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: textColor,
                        ),
                      ),

                      const SizedBox(height: 9),

                      TextFormField(
                        controller: roomController,
                        decoration: InputDecoration(
                          hintText: 'e.g. C321, S201, K120',
                          hintStyle: const TextStyle(
                            color: secondaryColor,
                            fontSize: 13,
                          ),
                          prefixIcon: const Icon(
                            Icons.meeting_room_outlined,
                            color: accentColor,
                          ),
                          filled: true,
                          fillColor: backgroundColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11),
                            borderSide: const BorderSide(
                              color: Color(0xFFE4E4E7),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11),
                            borderSide: const BorderSide(
                              color: accentColor,
                              width: 1.5,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your room number';
                          }

                          if (!RegExp(r'^[CcSsAaZzKk]\d{3}$')
                              .hasMatch(value.trim())) {
                            return 'Enter a valid room number (e.g. C321, S201, K120)';
                          }

                          return null;
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // PLACE ORDER BUTTON

                SizedBox(
                  width: double.infinity,
                  height: 54,

                  child: ElevatedButton(
                    onPressed: placeOrder,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),

                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_outline),
                        SizedBox(width: 9),
                        Text(
                          'Place Order',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                const Center(
                  child: Text(
                    'Thank you for choosing CampusConnect!',
                    style: TextStyle(
                      fontSize: 12,
                      color: secondaryColor,
                    ),
                  ),
                ),

                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
