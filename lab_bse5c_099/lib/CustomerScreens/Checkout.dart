
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'
    show FilteringTextInputFormatter;

import '../Theme/AppTheme.dart';
import '../Theme/ThemeController.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:cloud_firestore/cloud_firestore.dart';

import '../FirestoreCrud/UserServices.dart';
import '../FirestoreCrud/OrderServices.dart';
import '../Models/Orders.dart';
import 'HomeScreen.dart';
import '../Validators/AppValidators.dart';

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
  Color get lightAccentColor => context.palette.lightAccent;
  Color get appBarColor => context.palette.appBar;

  final TextEditingController roomController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final UserServices userServices = UserServices();
  final OrderServices orderServices = OrderServices();

  // The only payment methods the radio group can select; placeOrder
  // re-checks membership so an order can never carry anything else.
  static const List<String> paymentMethods = [
    'Cash on Delivery',
    'JazzCash / Easypaisa',
    'Bank Transfer',
  ];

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
      String id = item['id'] ?? '';
      String key = id.isNotEmpty ? id : (item['name'] ?? '');

      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }

      grouped[key]!.add(item);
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
    if (isPlacingOrder) {
      return;
    }

    if (widget.cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your cart is empty.'),
        ),
      );
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (!paymentMethods.contains(selectedPaymentMethod)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a payment method.'),
        ),
      );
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

    var orderPlaced = false;
    try {
      // GET CUSTOMER DETAILS

      final customer = await userServices.getUser(currentUser.uid);

      if (customer == null) {
        throw Exception('Customer profile not found.');
      }

      // CONVERT CART ITEMS INTO ORDER ITEMS

      final List<OrderItem> orderItems = [];

      for (var entry in groupedItems.entries) {
        final item = entry.value.first;

        orderItems.add(
          OrderItem(
            productId: item['id'] ?? '',
            productName: item['name'] ?? '',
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

      if (orderItems.any(
        (item) =>
            item.productId.isEmpty ||
            item.productName.trim().isEmpty ||
            getPrice(item.price) <= 0,
      )) {
        throw Exception('Cart contains an invalid item.');
      }

      // SAVE ORDER TO FIRESTORE

      await orderServices.createOrderWithStock(order);
      orderPlaced = true;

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
                Icon(
                  Icons.check_circle,
                  color: accentTextColor,
                  size: 65,
                ),
                const SizedBox(height: 15),
                Text(
                  'Order Placed Successfully!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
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
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: accentTextColor,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: onAccentColor,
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

    } on InsufficientStockException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
          backgroundColor: dangerFillColor,
        ),
      );
    } on FirebaseException catch (error) {
      if (!mounted) return;

      // The transaction is all-or-nothing, so on failure no order was
      // saved, no stock changed and the cart is still intact.
      final message = error.code == 'permission-denied'
          ? 'Order could not be placed because of database permissions. '
              'Your cart is saved. Please try again later or contact '
              'the admin.'
          : 'Order could not be placed. Your cart is saved. '
              'Please check your connection and try again.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: dangerFillColor,
        ),
      );
    } catch (error) {
      debugPrint('Caught error in Checkout.dart: $error');
      if (!mounted) return;

      if (orderPlaced) {
        // Order already committed; never tell the user to retry.
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const HomeScreen(),
          ),
          (route) => false,
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Failed to place order. Your cart is saved. '
            'Please try again.',
          ),
          backgroundColor: dangerFillColor,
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
              color: isPlacingOrder
                  ? secondaryColor
                  : isSelected
                      ? accentTextColor
                      : secondaryColor,
              size: 25,
            ),

            const SizedBox(width: 13),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isPlacingOrder
                          ? secondaryColor
                          : textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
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
              activeColor: accentTextColor,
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
        backgroundColor: appBarColor,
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
        actions: const [ThemeToggleButton()],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // CHECKOUT INTRODUCTION

                Text(
                  'Complete Your Order',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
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
                    Icon(
                      Icons.shopping_bag_outlined,
                      color: accentTextColor,
                      size: 22,
                    ),
                    const SizedBox(width: 9),
                    Text(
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
                      style: TextStyle(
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
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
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
                          color: borderColor,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              color: lightAccentColor,
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(color: borderColor),
                            ),
                            child: Icon(
                              Icons.shopping_bag_outlined,
                              color: accentTextColor,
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
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: textColor,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  'Rs. $price × $quantity',
                                  style: TextStyle(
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
                            style: TextStyle(
                              color: accentTextColor,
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

                Row(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      color: accentTextColor,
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
                      color: borderColor,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Subtotal',
                            style: TextStyle(
                              color: secondaryColor,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            'Rs. $totalPrice',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),

                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 15),
                        child: Divider(
                          color: borderColor,
                          height: 1,
                        ),
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Amount',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),

                          Text(
                            'Rs. $totalPrice',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: accentTextColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // DELIVERY INFORMATION

                Row(
                  children: [
                    Icon(
                      Icons.local_shipping_outlined,
                      color: accentTextColor,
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
                      color: borderColor,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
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
                        textCapitalization:
                            TextCapitalization.characters,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[a-zA-Z0-9]'),
                          ),
                        ],
                        maxLength: 4,
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: 'e.g. C321, S201, K120',
                          hintStyle: TextStyle(
                            color: secondaryColor,
                            fontSize: 13,
                          ),
                          prefixIcon: Icon(
                            Icons.meeting_room_outlined,
                            color: accentTextColor,
                          ),
                          filled: true,
                          fillColor: backgroundColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11),
                            borderSide: BorderSide(
                              color: borderColor,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11),
                            borderSide: BorderSide(
                              color: accentTextColor,
                              width: 1.5,
                            ),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11),
                            borderSide: BorderSide(
                              color: borderColor,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11),
                            borderSide: BorderSide(
                              color: dangerColor,
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11),
                            borderSide: BorderSide(
                              color: dangerColor,
                              width: 1.5,
                            ),
                          ),
                        ),
                        validator: AppValidators.roomNumber,
                        onFieldSubmitted: (String value) {
                          if (!isPlacingOrder) {
                            placeOrder();
                          }
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // PAYMENT METHOD

                Row(
                  children: [
                    Icon(
                      Icons.payment_outlined,
                      color: accentTextColor,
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
                      color: borderColor,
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
                      foregroundColor: onAccentColor,
                      disabledBackgroundColor: accentColor,
                      disabledForegroundColor: onAccentColor,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isPlacingOrder
                        ? SizedBox(
                            height: 23,
                            width: 23,
                            child: CircularProgressIndicator(
                              color: onAccentColor,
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

                Center(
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
