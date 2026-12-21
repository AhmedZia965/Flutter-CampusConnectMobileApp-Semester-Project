
import 'package:flutter/material.dart';

import '../Theme/AppTheme.dart';

import '../FirestoreCrud/OrderServices.dart';
import '../FirestoreCrud/UserServices.dart';
import '../Models/Orders.dart';
import '../Validators/AppValidators.dart';

class ViewOrders extends StatefulWidget {
  const ViewOrders({super.key});

  @override
  State<ViewOrders> createState() => _ViewOrdersState();
}

class _ViewOrdersState extends State<ViewOrders> {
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
  Color get secondaryTextColor => context.palette.secondaryText;
  Color get borderColor => context.palette.border;
  Color get appBarColor => context.palette.appBar;

  final OrderServices orderServices = OrderServices();

  List<Orders> orders = [];

  bool isLoading = true;
  String? errorMessage;

  String selectedFilter = 'All';
  String? updatingOrderId;

  static const List<String> statuses = <String>[
    'Pending',
    'Completed',
    'Cancelled',
  ];

  @override
  void initState() {
    super.initState();
    LastScreen.save('admin_orders');
    loadOrders();
  }

  // LOAD ALL ORDERS
  Future<void> loadOrders() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      List<Orders> fetchedOrders =
          await orderServices.getAllOrders();

      if (!mounted) return;

      setState(() {
        orders = fetchedOrders;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Caught error in ViewOrders.dart: $e');
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Unable to load orders. Please try again.';
      });

      debugPrint('Load orders error: $e');
    }
  }

  // UPDATE ORDER STATUS
  Future<void> updateStatus(
    String orderId,
    String newStatus,
  ) async {
    // DropdownButton is not a form field, so validate the selection
    // explicitly before any Firestore update.
    final String? statusError = AppValidators.orderStatus(newStatus);
    if (statusError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            statusError,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: dangerFillColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (updatingOrderId == orderId) return;

    setState(() {
      updatingOrderId = orderId;
    });

    try {
      await orderServices.updateOrderStatus(
        orderId,
        newStatus,
      );

      if (!mounted) return;

      setState(() {
        final int index = orders.indexWhere(
          (order) => order.id == orderId,
        );

        if (index != -1) {
          final Orders oldOrder = orders[index];

          orders[index] = Orders(
            id: oldOrder.id,
            userId: oldOrder.userId,
            customerName: oldOrder.customerName,
            roomNumber: oldOrder.roomNumber,
            items: oldOrder.items,
            totalAmount: oldOrder.totalAmount,
            orderDate: oldOrder.orderDate,
            status: newStatus,
            paymentMethod: oldOrder.paymentMethod,
          );
        }

        updatingOrderId = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order status updated to $newStatus', style: TextStyle(color: onAccentColor)),
          backgroundColor: accentColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      debugPrint('Caught error in ViewOrders.dart: $e');
      if (!mounted) return;

      setState(() {
        updatingOrderId = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to update order status.'),
          backgroundColor: dangerFillColor,
          behavior: SnackBarBehavior.floating,
        ),
      );

      debugPrint('Update order error: $e');
    }
  }

  // ORDER COUNTERS
  int get totalOrders => orders.length;

  int get pendingOrders =>
      orders.where((order) => order.status == 'Pending').length;

  int get completedOrders =>
      orders.where((order) => order.status == 'Completed').length;

  int get cancelledOrders =>
      orders.where((order) => order.status == 'Cancelled').length;

  // FILTER ORDERS
  List<Orders> get filteredOrders {
    if (selectedFilter == 'All') {
      return orders;
    }

    return orders
        .where((order) => order.status == selectedFilter)
        .toList();
  }

  // STATUS COLORS
  Color getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return warningColor;
      case 'Completed':
        return accentTextColor;
      case 'Cancelled':
        return dangerColor;
      default:
        return secondaryTextColor;
    }
  }

  // FORMAT DATE
  String formatDate(DateTime date) {
    DateTime localDate = date.toLocal();

    String day = localDate.day.toString().padLeft(2, '0');
    String month = localDate.month.toString().padLeft(2, '0');
    String year = localDate.year.toString();

    int hour = localDate.hour;
    String period = hour >= 12 ? 'PM' : 'AM';

    int displayHour = hour % 12;
    if (displayHour == 0) displayHour = 12;

    String minute =
        localDate.minute.toString().padLeft(2, '0');

    return '$day/$month/$year • $displayHour:$minute $period';
  }

  // COMPACT COUNTER
  Widget counterCard(
    String title,
    int count,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: color,
            size: 17,
          ),
          const SizedBox(width: 7),
          Text(
            '$title: ',
            style: TextStyle(
              color: secondaryTextColor,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            count.toString(),
            style: TextStyle(
              color: primaryColor,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // STATUS BADGE
  Widget statusBadge(String status) {
    final Color color = getStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.45)),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ORDER CARD
  Widget orderCard(Orders order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ORDER HEADER
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #${order.id ?? 'Unknown'}',
                      style: TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      formatDate(order.orderDate.toDate()),
                      style: TextStyle(
                        color: secondaryTextColor,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              statusBadge(order.status),
            ],
          ),

          const SizedBox(height: 17),

          Divider(color: borderColor),

          const SizedBox(height: 12),

          // CUSTOMER INFORMATION
          Row(
            children: [
              Icon(
                Icons.person_outline,
                color: accentTextColor,
                size: 20,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  order.customerName,
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 11),

          Row(
            children: [
              Icon(
                Icons.meeting_room_outlined,
                color: accentTextColor,
                size: 20,
              ),
              const SizedBox(width: 9),
              Text(
                'Room: ${order.roomNumber}',
                style: TextStyle(
                  color: secondaryTextColor,
                  fontSize: 13,
                ),
              ),
            ],
          ),

          const SizedBox(height: 11),

          // PAYMENT METHOD
          Row(
            children: [
              Icon(
                Icons.payment_outlined,
                color: accentTextColor,
                size: 20,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Payment: ${order.paymentMethod}',
                  style: TextStyle(
                    color: secondaryTextColor,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 17),

          // ORDER ITEMS
          Text(
            'Order Items',
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 10),

          ...order.items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                children: [
                  Container(
                    height: 30,
                    width: 30,
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: borderColor),
                    ),
                    child: Icon(
                      Icons.fastfood_outlined,
                      color: accentTextColor,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.productName,
                      style: TextStyle(
                        color: primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Text(
                    'x${item.quantity}',
                    style: TextStyle(
                      color: secondaryTextColor,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Rs. ${item.price}',
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 10),

          Divider(color: borderColor),

          const SizedBox(height: 10),

          // TOTAL AMOUNT
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Amount',
                style: TextStyle(
                  color: secondaryTextColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                'Rs. ${order.totalAmount}',
                style: TextStyle(
                  color: accentTextColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 17),

          // UPDATE STATUS
          Text(
            'Update Order Status',
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: statuses.contains(order.status)
                    ? order.status
                    : null,
                hint: Text(
                  order.status,
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 13,
                  ),
                ),
                isExpanded: true,
                dropdownColor: cardColor,
                style: TextStyle(color: primaryColor, fontSize: 13),
                iconDisabledColor: secondaryTextColor,
                icon: Icon(
                  Icons.keyboard_arrow_down,
                  color: accentTextColor,
                ),
                items: statuses.map((String status) {
                  return DropdownMenuItem<String>(
                    value: status,
                    child: Row(
                      children: [
                        Container(
                          height: 8,
                          width: 8,
                          decoration: BoxDecoration(
                            color: getStatusColor(status),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          status,
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: updatingOrderId == order.id
                    ? null
                    : (String? newStatus) {
                        if (newStatus == null || order.id == null) {
                          return;
                        }
                        final String? statusError =
                            AppValidators.orderStatus(newStatus);
                        if (statusError != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                statusError,
                                style: const TextStyle(
                                  color: Colors.white,
                                ),
                              ),
                              backgroundColor: dangerFillColor,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          return;
                        }
                        final orderId = order.id;
                        if (orderId != null &&
                            newStatus != order.status) {
                          updateStatus(orderId, newStatus);
                        }
                      },
              ),
            ),
          ),

          if (updatingOrderId == order.id) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                SizedBox(
                  height: 15,
                  width: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: accentTextColor,
                  ),
                ),
                const SizedBox(width: 9),
                Text(
                  'Updating status...',
                  style: TextStyle(
                    color: secondaryTextColor,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
        title: const Text(
          'Manage Orders',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        actions: [
          IconButton(
            onPressed: isLoading ? null : loadOrders,
            icon: const Icon(
              Icons.refresh,
              color: Colors.white,
            ),
            tooltip: 'Refresh Orders',
          ),
          const SizedBox(width: 5),
        ],
      ),

      body: SafeArea(
        child: isLoading
            ? Center(
                child: CircularProgressIndicator(
                  color: accentTextColor,
                ),
              )
            : errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: dangerColor,
                            size: 48,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            errorMessage!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: secondaryTextColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: loadOrders,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Try Again'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accentColor,
                              foregroundColor: onAccentColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: loadOrders,
                    color: accentTextColor,
                    child: ListView(
                      padding: const EdgeInsets.all(18),
                      children: [
                        // PAGE HEADING
                        Text(
                          'Orders Dashboard',
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          'Monitor customer orders and manage their status.',
                          style: TextStyle(
                            color: secondaryTextColor,
                            fontSize: 12,
                          ),
                        ),

                        const SizedBox(height: 22),

                        // ORDER COUNTERS
                        Text(
                          'Order Overview',
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              counterCard(
                                'Total',
                                totalOrders,
                                Icons.receipt_long,
                                primaryColor,
                              ),
                              const SizedBox(width: 8),
                              counterCard(
                                'Pending',
                                pendingOrders,
                                Icons.pending_actions,
                                warningColor,
                              ),
                              const SizedBox(width: 8),
                              counterCard(
                                'Completed',
                                completedOrders,
                                Icons.task_alt,
                                accentTextColor,
                              ),
                              const SizedBox(width: 8),
                              counterCard(
                                'Cancelled',
                                cancelledOrders,
                                Icons.cancel_outlined,
                                dangerColor,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 25),

                        // ORDER FILTERS
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Customer Orders',
                              style: TextStyle(
                                color: primaryColor,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${filteredOrders.length} Orders',
                              style: TextStyle(
                                color: secondaryTextColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              'All',
                              ...statuses,
                            ].map((filter) {
                              bool isSelected =
                                  selectedFilter == filter;

                              return Padding(
                                padding: const EdgeInsets.only(
                                  right: 8,
                                ),
                                child: ChoiceChip(
                                  label: Text(filter),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    setState(() {
                                      selectedFilter = filter;
                                    });
                                  },
                                  selectedColor: accentColor,
                                  backgroundColor: cardColor,
                                  labelStyle: TextStyle(
                                    color: isSelected
                                        ? onAccentColor
                                        : secondaryTextColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  side: BorderSide(
                                    color: isSelected
                                        ? accentColor
                                        : borderColor,
                                  ),
                                  showCheckmark: false,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(20),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(height: 17),

                        // ORDERS LIST
                        if (filteredOrders.isEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 45,
                              horizontal: 20,
                            ),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius:
                                  BorderRadius.circular(16),
                              border: Border.all(
                                color: borderColor,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.receipt_long_outlined,
                                  size: 50,
                                  color: secondaryTextColor,
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'No Orders Found',
                                  style: TextStyle(
                                    color: primaryColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'There are no orders in this category yet.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: secondaryTextColor,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ...filteredOrders.map(
                            (order) => orderCard(order),
                          ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
      ),
    );
  }
}
