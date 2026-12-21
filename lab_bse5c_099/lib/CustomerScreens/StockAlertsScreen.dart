import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;

import '../Theme/AppTheme.dart';
import '../FirestoreCrud/ProductServices.dart';
import '../FirestoreCrud/StockAlertServices.dart';
import '../FirestoreCrud/UserServices.dart';
import '../Models/StockAlert.dart';

/// Customer's back-in-stock alerts: products they are waiting for and
/// products that have come back in stock.
class StockAlertsScreen extends StatefulWidget {
  /// The home screen cart, so a restocked product can be added from here.
  final List<Map<String, String>>? cartItems;
  final VoidCallback? onCartChanged;

  const StockAlertsScreen({
    super.key,
    this.cartItems,
    this.onCartChanged,
  });

  @override
  State<StockAlertsScreen> createState() => _StockAlertsScreenState();
}

class _StockAlertsScreenState extends State<StockAlertsScreen> {

  @override
  void initState() {
    super.initState();
    LastScreen.save('customer_stock_alerts');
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
  Color get lightAccentColor => context.palette.lightAccent;
  Color get appBarColor => context.palette.appBar;

  final StockAlertServices stockAlertServices = StockAlertServices();
  final ProductServices productServices = ProductServices();

  Future<void> removeAlert(StockAlert alert, String message) async {
    if (alert.id == null) return;

    try {
      await stockAlertServices.deleteAlert(alert.id ?? '');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (error) {
      debugPrint('Caught error in StockAlertsScreen.dart: $error');
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to update alert: $error'),
          backgroundColor: dangerFillColor,
        ),
      );
    }
  }

  Future<void> addToCart(StockAlert alert) async {
    try {
      final product = await productServices.getProduct(alert.productId);

      if (!mounted) return;

      if (product == null || product.isOutOfStock) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${alert.productName} is out of stock again.'),
          ),
        );
        return;
      }

      final cartItems = widget.cartItems;
      if (cartItems == null) return;

      final inCart = cartItems
          .where((item) => item['id'] == product.id)
          .length;

      if (product.stock != null && inCart >= product.stock!) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Only ${product.stock} of ${product.name} in stock.',
            ),
          ),
        );
        return;
      }

      cartItems.add({
        'id': product.id,
        'name': product.name,
        'price': product.price,
        'image': product.image,
        'category': product.category,
        'stock': product.stock?.toString() ?? '',
      });
      widget.onCartChanged?.call();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${product.name} added to cart.')),
      );
    } catch (error) {
      debugPrint('Caught error in StockAlertsScreen.dart: $error');
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to add to cart: $error'),
          backgroundColor: dangerFillColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = auth.FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Stock Alerts',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: user == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Please login to see your stock alerts.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: secondaryColor, fontSize: 16),
                ),
              ),
            )
          : StreamBuilder<List<StockAlert>>(
              stream: stockAlertServices.watchUserAlerts(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(color: accentColor),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Unable to load stock alerts.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: secondaryColor),
                      ),
                    ),
                  );
                }

                final List<StockAlert> alerts =
                    snapshot.data ?? <StockAlert>[];

                if (alerts.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.notifications_none_outlined,
                            size: 70,
                            color: secondaryColor,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'No stock alerts yet',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap Notify Me on an out-of-stock product '
                            'and it will appear here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: secondaryColor,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: alerts.length,
                  itemBuilder: (context, index) {
                    final alert = alerts[index];
                    final notified = alert.isNotified;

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
                        side: BorderSide(color: borderColor),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(9),
                                  decoration: BoxDecoration(
                                    color: lightAccentColor,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: borderColor),
                                  ),
                                  child: Icon(
                                    notified
                                        ? Icons.notifications_active_outlined
                                        : Icons.notifications_none_outlined,
                                    color: accentTextColor,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        alert.productName,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        notified
                                            ? 'Back in stock'
                                            : 'Waiting for restock',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: notified
                                              ? accentColor
                                              : secondaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                if (notified &&
                                    widget.cartItems != null) ...[
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: accentColor,
                                        foregroundColor: onAccentColor,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      onPressed: () => addToCart(alert),
                                      icon: const Icon(
                                        Icons.add_shopping_cart,
                                        size: 18,
                                      ),
                                      label: const Text('Add to Cart'),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                ],
                                Expanded(
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: secondaryColor,
                                      side: BorderSide(color: borderColor),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(10),
                                      ),
                                    ),
                                    onPressed: () => removeAlert(
                                      alert,
                                      notified
                                          ? 'Alert dismissed.'
                                          : 'Stock alert cancelled.',
                                    ),
                                    child: Text(
                                      notified ? 'Dismiss' : 'Cancel Alert',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
