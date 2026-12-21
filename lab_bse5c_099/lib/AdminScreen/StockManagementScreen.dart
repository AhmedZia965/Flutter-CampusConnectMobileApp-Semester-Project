import 'package:flutter/material.dart';

import '../FirestoreCrud/ProductServices.dart';
import '../FirestoreCrud/UserServices.dart';
import '../Models/Product.dart';
import '../Theme/AppTheme.dart';
import '../Theme/ThemeController.dart';
import '../Validators/AppValidators.dart';

/// Admin-only screen for managing the stock quantity of every product.
///
/// Quantity changes happen only here (and when a new product is added).
/// The list is live, so when a customer orders a product the reduced
/// quantity shows up here straight away.
class StockManagementScreen extends StatefulWidget {
  const StockManagementScreen({super.key});

  @override
  State<StockManagementScreen> createState() => _StockManagementScreenState();
}

class _StockManagementScreenState extends State<StockManagementScreen> {

  @override
  void initState() {
    super.initState();
    LastScreen.save('admin_stock');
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

  final ProductServices productServices = ProductServices();

  String selectedCategory = 'All';
  String? updatingProductId;

  // ==================== UPDATE STOCK ====================

  Future<void> updateStock(Product product, int quantity) async {
    if (quantity < 0) return;

    setState(() {
      updatingProductId = product.id;
    });

    try {
      await productServices.updateStock(product.id, quantity);

      if (!mounted) return;

      setState(() {
        updatingProductId = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            quantity == 0
                ? '${product.name} is now out of stock.'
                : '${product.name} stock updated to $quantity.',
          ),
        ),
      );
    } catch (error) {
      debugPrint('Caught error in StockManagementScreen.dart: $error');
      if (!mounted) return;

      setState(() {
        updatingProductId = null;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to update stock: $error')));
    }
  }

  // Tap-to-set dialog for entering an exact quantity.
  Future<void> showSetStockDialog(Product product) async {
    final TextEditingController stockController = TextEditingController(
      text: product.stock?.toString() ?? '',
    );
    // Select the current quantity so typing replaces it straight away.
    stockController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: stockController.text.length,
    );
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    try {
      final bool? result = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: cardColor,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: Text(
              'Set Stock Quantity',
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            content: SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(dialogContext).viewInsets.bottom,
              ),
              child: Form(
                key: formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.stock == null
                          ? 'Stock is not set for this product yet.'
                          : 'Current stock: ${product.stock}',
                      style: TextStyle(color: secondaryColor, fontSize: 13),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: stockController,
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      inputFormatters: AppValidators.digitsOnly,
                      maxLength: 6,
                      onFieldSubmitted: (String value) {
                        if ((formKey.currentState?.validate() ?? false)) {
                          Navigator.pop(dialogContext, true);
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'Stock Quantity',
                        hintText: 'e.g. 20',
                        helperText: '0 shows the product as out of stock',
                        counterText: '',
                        prefixIcon: const Icon(Icons.inventory_2_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        errorStyle: TextStyle(color: dangerColor),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: dangerColor),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: dangerColor,
                            width: 1.5,
                          ),
                        ),
                      ),
                      validator: AppValidators.stockQuantity,
                    ),
                  ],
                ),
              ),
            ),
            actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },
                child: Text('Cancel', style: TextStyle(color: secondaryColor)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor,
                  foregroundColor: onAccentColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                onPressed: () {
                  if (!(formKey.currentState?.validate() ?? false)) return;

                  Navigator.pop(dialogContext, true);
                },
                child: const Text('Save Quantity'),
              ),
            ],
          );
        },
      );

      if (result == true) {
        await updateStock(
                        product,
                        int.tryParse(stockController.text.trim()) ?? 0,
                      );
      }
    } finally {
      stockController.dispose();
    }
  }

  // ==================== PRODUCT IMAGE ====================

  Widget buildProductImage(String image) {
    if (image.startsWith('http')) {
      return Image.network(
        image,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Icons.image_not_supported_outlined,
            color: secondaryColor,
            size: 32,
          );
        },
      );
    }

    return Image.asset(
      image,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.image_not_supported_outlined,
          color: secondaryColor,
          size: 32,
        );
      },
    );
  }

  // ==================== STOCK STATUS ====================

  String stockStatusText(Product product) {
    if (product.stock == null) return 'Stock not set';
    if (product.isOutOfStock) return 'Out of Stock';
    if (product.isLowStock) return 'Low Stock: ${product.stock} left';
    return 'Stock: ${product.stock}';
  }

  Color stockStatusColor(Product product) {
    if (product.isOutOfStock) return dangerColor;
    if (product.isLowStock) return warningColor;
    return secondaryColor;
  }

  // ==================== STEPPER BUTTON ====================

  Widget stepperButton({
    required IconData icon,
    required VoidCallback? onPressed,
    required String tooltip,
  }) {
    return IconButton(
      visualDensity: VisualDensity.compact,
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, color: onPressed == null ? null : accentColor),
    );
  }

  // ==================== PRODUCT CARD ====================

  Widget buildProductCard(Product product) {
    final isUpdating = updatingProductId == product.id;
    final stock = product.stock;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 64,
                width: 64,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor),
                ),
                clipBehavior: Clip.antiAlias,
                child: buildProductImage(product.image),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: lightAccentColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: borderColor),
                      ),
                      child: Text(
                        product.category,
                        style: TextStyle(
                          color: accentTextColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      product.price,
                      style: TextStyle(
                        color: accentTextColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stockStatusText(product),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: stockStatusColor(product),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: borderColor),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                'Quantity',
                style: TextStyle(
                  color: secondaryColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (isUpdating)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: accentTextColor,
                    ),
                  ),
                )
              else ...[
                stepperButton(
                  icon: Icons.remove_circle_outline,
                  tooltip: 'Decrease stock',
                  onPressed: stock == null || stock <= 0
                      ? null
                      : () => updateStock(product, stock - 1),
                ),
                InkWell(
                  onTap: () => showSetStockDialog(product),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: borderColor),
                    ),
                    child: Text(
                      stock?.toString() ?? '—',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                stepperButton(
                  icon: Icons.add_circle_outline,
                  tooltip: 'Increase stock',
                  onPressed: stock == null
                      ? null
                      : () => updateStock(product, stock + 1),
                ),
              ],
              TextButton(
                onPressed: isUpdating
                    ? null
                    : () => showSetStockDialog(product),
                child: Text(
                  stock == null ? 'Set Stock' : 'Set',
                  style: TextStyle(
                    color: isUpdating
                        ? secondaryColor
                        : accentTextColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================== SCREEN ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Manage Stock',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        actions: const [ThemeToggleButton(), SizedBox(width: 8)],
      ),
      body: StreamBuilder<List<Product>>(
        stream: productServices.watchProducts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: accentColor));
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Unable to load products. Please try again.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: secondaryColor, fontSize: 15),
                ),
              ),
            );
          }

          final List<Product> products = [...(snapshot.data ?? <Product>[])]
            ..sort(
              (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
            );

          final List<Product> filteredProducts = selectedCategory == 'All'
              ? products
              : products
                    .where((product) => product.category == selectedCategory)
                    .toList();

          final outOfStockCount = filteredProducts
              .where((product) => product.isOutOfStock)
              .length;

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Text(
                'Stock / Inventory',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Update the quantity of every product here. '
                'Orders reduce stock automatically, and a quantity '
                'of 0 shows the product as out of stock.',
                style: TextStyle(color: secondaryColor, fontSize: 14),
              ),
              const SizedBox(height: 16),

              // CATEGORY FILTER

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['All', 'Food', 'Stationery', 'Drinks', 'Other']
                      .map((category) {
                        final isSelected = selectedCategory == category;

                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: isSelected,
                            selectedColor: accentColor,
                            backgroundColor: cardColor,
                            labelStyle: TextStyle(
                              color: isSelected ? onAccentColor : textColor,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (selected) {
                              setState(() {
                                selectedCategory = category;
                              });
                            },
                          ),
                        );
                      })
                      .toList(),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      color: accentTextColor,
                      size: 28,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        selectedCategory == 'All'
                            ? '${filteredProducts.length} products'
                            : '${filteredProducts.length} $selectedCategory products',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '$outOfStockCount out of stock',
                      style: TextStyle(
                        color: outOfStockCount > 0
                            ? dangerColor
                            : secondaryColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (filteredProducts.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 45),
                  child: Column(
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 65,
                        color: secondaryColor,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        selectedCategory == 'All'
                            ? 'No products available'
                            : 'No products in $selectedCategory',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        selectedCategory == 'All'
                            ? 'Add a product from the dashboard first.'
                            : 'Products added to this category will appear here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: secondaryColor, fontSize: 13),
                      ),
                    ],
                  ),
                )
              else
                ...filteredProducts.map(buildProductCard),
            ],
          );
        },
      ),
    );
  }
}
