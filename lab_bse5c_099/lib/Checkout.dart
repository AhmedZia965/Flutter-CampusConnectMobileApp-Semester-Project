
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:cloud_firestore/cloud_firestore.dart';

import 'dataservices.dart';
import 'Models/Orders.dart';
import 'HomeScreen.dart';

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

  final DataServices dataServices = DataServices();

  String selectedPaymentMethod = 'Cash on Delivery';

  bool isPlacingOrder = false;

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

  // ==================== PLACE ORDER ====================

  Future<void> placeOrder() async {
    if (widget.cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your cart is empty.'),
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final currentUser = auth.FirebaseAuth.instance.currentUser;

    if (currentUser == null || currentUser.isAnonymous) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login before placing an order.'),
        ),
      );
      return;
    }

    setState(() {
      isPlacingOrder = true;
    });

    try {
      // GET CUSTOMER DETAILS

      final customer = await dataServices.getUser(currentUser.uid);

      if (customer == null) {
        throw Exception('Customer profile not found.');
      }

      // CONVERT CART ITEMS INTO ORDER ITEMS

      final List<OrderItem> orderItems = [];

      for (var entry in groupedItems.entries) {
        final item = entry.value.first;

        orderItems.add(
          OrderItem(
            productName: entry.key,
            price: item['price'] ?? '0',
            quantity: entry.value.length,
          ),
        );
      }

      // CREATE ORDER OBJECT

      final order = Orders(
        userId: currentUser.uid,
        customerName: customer.name,
        roomNumber: roomController.text.trim(),
        items: orderItems,
        totalAmount: totalPrice,
        orderDate: Timestamp.now(),
        status: 'Pending',
        paymentMethod: selectedPaymentMethod,
      );

      // SAVE ORDER TO FIRESTORE

      await dataServices.createOrder(order);

      if (!mounted) return;

      // SHOW SUCCESS ONLY AFTER FIRESTORE SAVE

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle,
                  color: accentColor,
                  size: 65,
                ),
                const SizedBox(height: 15),
                const Text(
                  'Order Placed Successfully!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your order has been saved. You can track it in My Orders.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: secondaryColor,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Payment: $selectedPaymentMethod',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: accentColor,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    child: const Text('Continue'),
                  ),
                ),
              ],
            ),
          );
        },
      );

      if (!mounted) return;

      // NAVIGATE TO HOME SCREEN AFTER SUCCESS

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
        (route) => false,
      );

    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to place order: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isPlacingOrder = false;
        });
      }
    }
  }

  // ==================== PAYMENT OPTION ====================

  Widget paymentOption({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final bool isSelected = selectedPaymentMethod == title;

    return InkWell(
      onTap: isPlacingOrder
          ? null
          : () {
              setState(() {
                selectedPaymentMethod = title;
              });
            },
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? accentColor : secondaryColor,
              size: 25,
            ),

            const SizedBox(width: 13),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: secondaryColor,
                    ),
                  ),
                ],
              ),
            ),

            Radio<String>(
              value: title,
              groupValue: selectedPaymentMethod,
              activeColor: accentColor,
              onChanged: isPlacingOrder
                  ? null
                  : (value) {
                      if (value == null) return;

                      setState(() {
                        selectedPaymentMethod = value;
                      });
                    },
            ),
          ],
        ),
      ),
    );
  }

  // ==================== BUILD ====================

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
                        enabled: !isPlacingOrder,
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

                const SizedBox(height: 28),

                // PAYMENT METHOD

                const Row(
                  children: [
                    Icon(
                      Icons.payment_outlined,
                      color: accentColor,
                      size: 22,
                    ),
                    SizedBox(width: 9),
                    Text(
                      'Payment Method',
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
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFE4E4E7),
                    ),
                  ),
                  child: Column(
                    children: [
                      paymentOption(
                        title: 'Cash on Delivery',
                        subtitle: 'Pay when your order arrives',
                        icon: Icons.delivery_dining_outlined,
                      ),

                      const Divider(height: 1),

                      paymentOption(
                        title: 'JazzCash / Easypaisa',
                        subtitle: 'Pay using a mobile wallet',
                        icon: Icons.phone_android_outlined,
                      ),

                      const Divider(height: 1),

                      paymentOption(
                        title: 'Bank Transfer',
                        subtitle: 'Pay through a bank transfer',
                        icon: Icons.account_balance_outlined,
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
                    onPressed: isPlacingOrder ? null : placeOrder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isPlacingOrder
                        ? const SizedBox(
                            height: 23,
                            width: 23,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Row(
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
