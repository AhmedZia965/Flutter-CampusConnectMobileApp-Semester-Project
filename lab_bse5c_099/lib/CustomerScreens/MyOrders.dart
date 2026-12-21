
import 'package:flutter/material.dart';

import '../Theme/AppTheme.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;

import '../FirestoreCrud/OrderServices.dart';
import '../FirestoreCrud/UserServices.dart';
import '../Models/Orders.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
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
  Color get cardColor => context.palette.card;
  Color get textColor => context.palette.text;
  Color get secondaryTextColor => context.palette.secondaryText;
  Color get borderColor => context.palette.border;

  final OrderServices orderServices = OrderServices();

  late Future<List<Orders>> ordersFuture;

  @override
  void initState() {
    super.initState();
    LastScreen.save('customer_orders');
    loadOrders();
  }

  void loadOrders() {
    final currentUser = auth.FirebaseAuth.instance.currentUser;

    if (currentUser == null || currentUser.isAnonymous) {
      ordersFuture = Future.value([]);
    } else {
      ordersFuture = orderServices.getCustomerOrders(currentUser.uid);
    }
  }

  Future<void> refreshOrders() async {
    setState(() {
      loadOrders();
    });

    try {
      await ordersFuture;
    } catch (error, stackTrace) {
      debugPrint('Orders refresh failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;

    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/$year  $hour:$minute';
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return accentTextColor;
      case 'accepted':
        return infoColor;
      case 'preparing':
        return warningColor;
      case 'ready':
        return tealColor;
      case 'cancelled':
        return dangerColor;
      default:
        return warningColor;
    }
  }

  Widget emptyOrders() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 45,
      ),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: Column(
        children: [
          Container(
            height: 100,
            width: 100,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.10),
              shape: BoxShape.circle,
              border: Border.all(color: accentColor.withOpacity(0.35)),
            ),
            child: Icon(
              Icons.receipt_long_outlined,
              size: 48,
              color: accentTextColor,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'No Orders Yet',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Your orders will appear here once you make your first campus purchase.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: secondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget orderCard(Orders order) {
    final statusColor = getStatusColor(order.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ORDER HEADER

          Row(
            children: [
              Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: accentColor.withOpacity(0.35)),
                ),
                child: Icon(
                  Icons.receipt_long_outlined,
                  color: accentTextColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ID: ${order.id ?? 'N/A'}',
                      style: TextStyle(
                        fontSize: 10,
                        color: secondaryTextColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor.withOpacity(0.45)),
                ),
                child: Text(
                  order.status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          Divider(color: borderColor),
          const SizedBox(height: 12),

          // ORDER DATE AND ROOM

          detailRow(
            Icons.calendar_today_outlined,
            'Order Date',
            formatDate(order.orderDate.toDate()),
          ),

          const SizedBox(height: 12),

          detailRow(
            Icons.meeting_room_outlined,
            'Room Number',
            order.roomNumber,
          ),

          const SizedBox(height: 12),

          detailRow(
            Icons.person_outline,
            'Customer',
            order.customerName,
          ),

          const SizedBox(height: 12),

          detailRow(
            Icons.payment_outlined,
            'Payment Method',
            order.paymentMethod,
          ),

          const SizedBox(height: 17),
          Divider(color: borderColor),
          const SizedBox(height: 12),

          // ORDER ITEMS

          Text(
            'Order Items',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),

          const SizedBox(height: 12),

          ...order.items.map((item) {
            final price = item.price.replaceAll(
              RegExp(r'[^0-9]'),
              '',
            );

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item.productName} × ${item.quantity}',
                      style: TextStyle(
                        fontSize: 13,
                        color: textColor,
                      ),
                    ),
                  ),
                  Text(
                    'Rs. ${(int.tryParse(price) ?? 0) * item.quantity}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 8),
          Divider(color: borderColor),
          const SizedBox(height: 12),

          // TOTAL

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Amount',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              Text(
                'Rs. ${order.totalAmount}',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: accentTextColor,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // READ ONLY NOTICE

          Row(
            children: [
              Icon(
                Icons.lock_outline,
                size: 14,
                color: secondaryTextColor,
              ),
              SizedBox(width: 6),
              Text(
                'Order details cannot be edited by customers.',
                style: TextStyle(
                  fontSize: 11,
                  color: secondaryTextColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget detailRow(
    IconData icon,
    String title,
    String value,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 17,
          color: secondaryTextColor,
        ),
        const SizedBox(width: 9),
        Text(
          '$title:',
          style: TextStyle(
            fontSize: 12,
            color: secondaryTextColor,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        foregroundColor: primaryColor,
        elevation: 0,
        iconTheme: IconThemeData(
          color: primaryColor,
        ),
        actionsIconTheme: IconThemeData(color: primaryColor),
        title: Text(
          'My Orders',
          style: TextStyle(
            color: primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: accentTextColor,
          onRefresh: refreshOrders,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Your Orders',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Keep track of your campus purchases.',
                style: TextStyle(
                  fontSize: 14,
                  color: secondaryTextColor,
                ),
              ),
              const SizedBox(height: 25),

              FutureBuilder<List<Orders>>(
                future: ordersFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return Padding(
                      padding: EdgeInsets.only(top: 80),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: accentTextColor,
                        ),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Container(
                      padding: const EdgeInsets.all(25),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: dangerColor,
                            size: 45,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Unable to load orders.',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                loadOrders();
                              });
                            },
                            child: const Text('Try Again'),
                          ),
                        ],
                      ),
                    );
                  }

                  final List<Orders> orders = snapshot.data ?? <Orders>[];

                  if (orders.isEmpty) {
                    return emptyOrders();
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${orders.length} Order${orders.length == 1 ? '' : 's'}',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 15),
                      ...orders.map(orderCard),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
