
import 'package:flutter/material.dart';

import '../dataservices.dart';
import '../Models/Orders.dart';

class ViewOrders extends StatefulWidget {
  const ViewOrders({super.key});

  @override
  State<ViewOrders> createState() => _ViewOrdersState();
}

class _ViewOrdersState extends State<ViewOrders> {
  static const Color primaryColor = Color(0xFF18181B);
  static const Color accentColor = Color(0xFF059669);
  static const Color backgroundColor = Color(0xFFF4F4F5);
  static const Color cardColor = Colors.white;
  static const Color secondaryTextColor = Color(0xFF71717A);
  static const Color borderColor = Color(0xFFE4E4E7);

  final DataServices dataServices = DataServices();

  List<Orders> orders = [];

  bool isLoading = true;
  String? errorMessage;

  String selectedFilter = 'All';
  String? updatingOrderId;

  final List<String> statuses = [
    'Pending',
    'Completed',
    'Cancelled',
  ];

  @override
  void initState() {
    super.initState();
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
          await dataServices.getAllOrders();

      if (!mounted) return;

      setState(() {
        orders = fetchedOrders;
        isLoading = false;
      });
    } catch (e) {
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
    setState(() {
      updatingOrderId = orderId;
    });

    try {
      await dataServices.updateOrderStatus(
        orderId,
        newStatus,
      );

      if (!mounted) return;

      setState(() {
        final index = orders.indexWhere(
          (order) => order.id == orderId,
        );

        if (index != -1) {
          final oldOrder = orders[index];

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
          content: Text('Order status updated to $newStatus'),
          backgroundColor: accentColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        updatingOrderId = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update order status.'),
          backgroundColor: Colors.red,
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
        return Colors.orange;
      case 'Completed':
        return Colors.green;
      case 'Cancelled':
        return Colors.red;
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
            style: const TextStyle(
              color: secondaryTextColor,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            count.toString(),
            style: const TextStyle(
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
    Color color = getStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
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
                      style: const TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      formatDate(order.orderDate.toDate()),
                      style: const TextStyle(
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

          const Divider(color: borderColor),

          const SizedBox(height: 12),

          // CUSTOMER INFORMATION
          Row(
            children: [
              const Icon(
                Icons.person_outline,
                color: accentColor,
                size: 20,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  order.customerName,
                  style: const TextStyle(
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
              const Icon(
                Icons.meeting_room_outlined,
                color: accentColor,
                size: 20,
              ),
              const SizedBox(width: 9),
              Text(
                'Room: ${order.roomNumber}',
                style: const TextStyle(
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
              const Icon(
                Icons.payment_outlined,
                color: accentColor,
                size: 20,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Payment: ${order.paymentMethod}',
                  style: const TextStyle(
                    color: secondaryTextColor,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 17),

          // ORDER ITEMS
          const Text(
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
                    ),
                    child: const Icon(
                      Icons.fastfood_outlined,
                      color: accentColor,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.productName,
                      style: const TextStyle(
                        color: primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Text(
                    'x${item.quantity}',
                    style: const TextStyle(
                      color: secondaryTextColor,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Rs. ${item.price}',
                    style: const TextStyle(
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

          const Divider(color: borderColor),

          const SizedBox(height: 10),

          // TOTAL AMOUNT
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Amount',
                style: TextStyle(
                  color: secondaryTextColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                'Rs. ${order.totalAmount}',
                style: const TextStyle(
                  color: accentColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 17),

          // UPDATE STATUS
          const Text(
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
                  style: const TextStyle(
                    color: primaryColor,
                    fontSize: 13,
                  ),
                ),
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: accentColor,
                ),
                items: statuses.map((status) {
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
                          style: const TextStyle(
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
                    : (newStatus) {
                        if (newStatus != null &&
                            newStatus != order.status &&
                            order.id != null) {
                          updateStatus(
                            order.id!,
                            newStatus,
                          );
                        }
                      },
              ),
            ),
          ),

          if (updatingOrderId == order.id) ...[
            const SizedBox(height: 10),
            const Row(
              children: [
                SizedBox(
                  height: 15,
                  width: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: accentColor,
                  ),
                ),
                SizedBox(width: 9),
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
        backgroundColor: primaryColor,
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
            ? const Center(
                child: CircularProgressIndicator(
                  color: accentColor,
                ),
              )
            : errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 48,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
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
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: loadOrders,
                    color: accentColor,
                    child: ListView(
                      padding: const EdgeInsets.all(18),
                      children: [
                        // PAGE HEADING
                        const Text(
                          'Orders Dashboard',
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        const Text(
                          'Monitor customer orders and manage their status.',
                          style: TextStyle(
                            color: secondaryTextColor,
                            fontSize: 12,
                          ),
                        ),

                        const SizedBox(height: 22),

                        // ORDER COUNTERS
                        const Text(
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
                                Colors.orange,
                              ),
                              const SizedBox(width: 8),
                              counterCard(
                                'Completed',
                                completedOrders,
                                Icons.task_alt,
                                Colors.green,
                              ),
                              const SizedBox(width: 8),
                              counterCard(
                                'Cancelled',
                                cancelledOrders,
                                Icons.cancel_outlined,
                                Colors.red,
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
                            const Text(
                              'Customer Orders',
                              style: TextStyle(
                                color: primaryColor,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${filteredOrders.length} Orders',
                              style: const TextStyle(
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
                                        ? Colors.white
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
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 14),
                                const Text(
                                  'No Orders Found',
                                  style: TextStyle(
                                    color: primaryColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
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
