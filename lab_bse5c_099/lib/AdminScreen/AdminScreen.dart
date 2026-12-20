
import 'package:flutter/material.dart';

import '../Theme/AppTheme.dart';
import '../Theme/ThemeController.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../FirestoreCrud/ProductServices.dart';
import '../FirestoreCrud/UserServices.dart';
import '../Models/Product.dart';
import 'AdminLoginScreen.dart';
import 'StockManagementScreen.dart';
import 'ViewOrders.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with RouteAware {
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

  List<Product> products = [];
  bool isLoading = true;

  String selectedCategory = 'All';


  // ==================== FILTERED PRODUCTS ====================

  List<Product> get filteredProducts {
    if (selectedCategory == 'All') {
      return products;
    }

    return products
        .where((product) => product.category == selectedCategory)
        .toList();
  }

  @override
  void initState() {
    super.initState();
    LastScreen.save('admin_dashboard');
    loadProducts();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      LastScreen.routeObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    LastScreen.routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    // Back on the dashboard: it is the current screen again.
    LastScreen.save('admin_dashboard');
  }

  // ==================== READ PRODUCTS ====================

  Future<void> readProducts() async {
    final loadedProducts = await productServices.getProducts();

    if (!mounted) return;

    setState(() {
      products = loadedProducts;
      isLoading = false;
    });
  }

  Future<void> loadProducts() async {
    try {
      setState(() {
        isLoading = true;
      });

      await readProducts();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load products: $error')),
      );
    }
  }

  // ==================== CREATE / UPDATE ====================

  Future<void> createProduct(Product newProduct) async {
    await productServices.addProduct(newProduct);
  }

  Future<void> updateProduct(Product updatedProduct) async {
    await productServices.updateProduct(updatedProduct);
  }

  // ==================== PRODUCT IMAGE ====================

  Widget buildProductImage(
    String image, {
    BoxFit fit = BoxFit.contain,
  }) {
    if (image.startsWith('http')) {
      return Image.network(
        image,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Icons.image_not_supported_outlined,
            color: secondaryColor,
            size: 35,
          );
        },
      );
    }

    return Image.asset(
      image,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.image_not_supported_outlined,
          color: secondaryColor,
          size: 35,
        );
      },
    );
  }

  // ==================== VIEW ORDERS ====================

  void openViewOrders() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ViewOrders(),
      ),
    );
  }

  // ==================== MANAGE STOCK ====================

  Future<void> openStockManagement() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const StockManagementScreen(),
      ),
    );

    // Refresh the read-only stock status shown on the dashboard.
    if (mounted) {
      await loadProducts();
    }
  }

  // ==================== FEEDBACK ====================

  void showFeedbacks() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: SizedBox(
            width: 550,
            height: 550,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 12, 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: lightAccentColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderColor),
                        ),
                        child: Icon(
                          Icons.feedback_outlined,
                          color: accentTextColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Student Feedback',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                              ),
                            ),
                            Text(
                              'Feedback submitted by users',
                              style: TextStyle(
                                fontSize: 12,
                                color: secondaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                        },
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),

                const Divider(height: 1),

                Expanded(
                  child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection('feedbacks')
                        .orderBy('createdAt', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              'Unable to load feedback. Check Firestore rules.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: dangerColor),
                            ),
                          ),
                        );
                      }

                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return Center(
                          child: CircularProgressIndicator(
                            color: accentTextColor,
                          ),
                        );
                      }

                      final List<QueryDocumentSnapshot<Map<String, dynamic>>>
                          feedbacks = snapshot.data?.docs ??
                              <QueryDocumentSnapshot<Map<String, dynamic>>>[];

                      if (feedbacks.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline,
                                size: 55,
                                color: secondaryColor,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'No feedback yet',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: textColor,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Submitted feedback will appear here.',
                                style: TextStyle(
                                  color: secondaryColor,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: feedbacks.length,
                        itemBuilder: (context, index) {
                          final data = feedbacks[index].data()
                              as Map<String, dynamic>;

                          final String name =
                              data['name']?.toString() ?? 'Unknown User';

                          final String feedback =
                              data['feedback']?.toString() ?? '';

                          final Timestamp? timestamp =
                              data['createdAt'] as Timestamp?;

                          final String date = timestamp == null
                              ? 'Date unavailable'
                              : '${timestamp.toDate().day.toString().padLeft(2, '0')}/'
                                  '${timestamp.toDate().month.toString().padLeft(2, '0')}/'
                                  '${timestamp.toDate().year}';

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: backgroundColor,
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: borderColor,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 19,
                                      backgroundColor:
                                          lightAccentColor,
                                      child: Text(
                                        name.isNotEmpty
                                            ? name[0].toUpperCase()
                                            : '?',
                                        style: TextStyle(
                                          color: accentTextColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        name,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      date,
                                      style: TextStyle(
                                        color: secondaryColor,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 13),
                                Text(
                                  feedback,
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 14,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==================== ADD / EDIT FORM ====================

  Future<void> showProductDialog({Product? product}) async {
    final nameController =
        TextEditingController(text: product?.name ?? '');

    final priceController =
        TextEditingController(text: product?.price ?? '');

    final imageController =
        TextEditingController(text: product?.image ?? '');

    final stockController = TextEditingController(
      text: product?.stock?.toString() ?? '',
    );

    String category = product?.category ?? 'Food';

    final formKey = GlobalKey<FormState>();

    try {
      final result = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                backgroundColor: cardColor,
                surfaceTintColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                title: Text(
                  product == null ? 'Add Product' : 'Edit Product',
                  style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 21,
                  ),
                ),
                content: SizedBox(
                  width: 400,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(dialogContext)
                          .viewInsets
                          .bottom,
                    ),
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Product Image',
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Container(
                            height: 155,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: backgroundColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: borderColor,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: ValueListenableBuilder<TextEditingValue>(
                              valueListenable: imageController,
                              builder: (context, value, child) {
                                final imagePath = value.text.trim();

                                if (imagePath.isEmpty) {
                                  return Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.image_outlined,
                                        size: 42,
                                        color: secondaryColor,
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Image preview will appear here',
                                        style: TextStyle(
                                          color: secondaryColor,
                                        ),
                                      ),
                                    ],
                                  );
                                }

                                return Image.asset(
                                  imagePath,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Center(
                                      child: Text(
                                        'Image not found. Check the asset path.',
                                        style: TextStyle(
                                          color: dangerColor,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),

                          const SizedBox(height: 14),

                          TextFormField(
                            controller: imageController,
                            decoration: InputDecoration(
                              labelText: 'Image Asset Path',
                              hintText:
                                  'assets/images/products/chicken_burger.png',
                              prefixIcon: const Icon(
                                Icons.image_outlined,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Enter product image path';
                              }

                              if (!value.trim().startsWith(
                                  'assets/images/products/')) {
                                return 'Enter a valid product asset path';
                              }

                              return null;
                            },
                          ),

                          const SizedBox(height: 18),

                          TextFormField(
                            controller: nameController,
                            decoration: InputDecoration(
                              labelText: 'Product Name',
                              prefixIcon: const Icon(
                                Icons.shopping_bag_outlined,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Enter product name';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 14),

                          TextFormField(
                            controller: priceController,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: 'Product Price',
                              prefixIcon: const Icon(
                                Icons.payments_outlined,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Enter product price';
                              }

                              final price =
                                  double.tryParse(value.trim());

                              if (price == null || price <= 0) {
                                return 'Enter a valid price';
                              }

                              return null;
                            },
                          ),

                          // Stock quantity is only asked when adding a
                          // new product. Updating quantity happens only
                          // on the Manage Stock screen.
                          if (product == null) ...[
                            const SizedBox(height: 14),

                            TextFormField(
                              controller: stockController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Stock Quantity',
                                hintText: 'e.g. 20',
                                helperText:
                                    'How many are available to sell',
                                prefixIcon: const Icon(
                                  Icons.inventory_2_outlined,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              validator: (value) {
                                final text = value?.trim() ?? '';

                                if (text.isEmpty) {
                                  return 'Enter stock quantity';
                                }

                                final stock = int.tryParse(text);

                                if (stock == null || stock < 0) {
                                  return 'Enter a whole number, 0 or more';
                                }

                                return null;
                              },
                              ),
                          ],

                          const SizedBox(height: 14),

                          DropdownButtonFormField<String>(
                            value: category,
                            style: TextStyle(color: textColor),
                            dropdownColor: cardColor,
                            iconEnabledColor: accentTextColor,
                            iconDisabledColor: secondaryColor,
                            decoration: InputDecoration(
                              labelText: 'Category',
                              prefixIcon: const Icon(
                                Icons.category_outlined,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            items: [
                              DropdownMenuItem(
                                value: 'Food',
                                child: Text('Food', style: TextStyle(color: textColor)),
                              ),
                              DropdownMenuItem(
                                value: 'Stationery',
                                child: Text('Stationery', style: TextStyle(color: textColor)),
                              ),
                              DropdownMenuItem(
                                value: 'Drinks',
                                child: Text('Drinks', style: TextStyle(color: textColor)),
                              ),
                              DropdownMenuItem(
                                value: 'Other',
                                child: Text('Other', style: TextStyle(color: textColor)),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setDialogState(() {
                                  category = value;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext, false);
                    },
                    child: Text(
                      'Cancel',
                      style: TextStyle(color: secondaryColor),
                    ),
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
                      if (!formKey.currentState!.validate()) return;

                      Navigator.pop(dialogContext, true);
                    },
                    child: Text(
                      product == null ? 'Add Product' : 'Save Changes',
                    ),
                  ),
                ],
              );
            },
          );
        },
      );

      if (result == true) {
        final productId = product?.id ??
            DateTime.now().millisecondsSinceEpoch.toString();

        final updatedProduct = Product(
          id: productId,
          name: nameController.text.trim(),
          price: priceController.text.trim(),
          image: imageController.text.trim(),
          category: category,
          // Quantity is set when adding; editing leaves stock untouched
          // (null omits the field, so Firestore keeps the current value).
          stock: product == null
              ? int.parse(stockController.text.trim())
              : null,
        );

        if (product == null) {
          await createProduct(updatedProduct);
        } else {
          await updateProduct(updatedProduct);
        }

        await loadProducts();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              product == null
                  ? 'Product added successfully'
                  : 'Product updated successfully',
            ),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Operation failed: $error'),
        ),
      );
    } finally {
      nameController.dispose();
      priceController.dispose();
      imageController.dispose();
      stockController.dispose();
    }
  }

  // ==================== DELETE ====================

  Future<void> removeProduct(String id) async {
    await productServices.deleteProduct(id);
  }

  Future<void> deleteProduct(Product product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Delete Product'),
          content: Text(
            'Are you sure you want to delete ${product.name}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: dangerFillColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      try {
        await removeProduct(product.id);
        await loadProducts();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Product deleted successfully'),
          ),
        );
      } catch (error) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Delete failed: $error')),
        );
      }
    }
  }

  // ==================== LOGOUT ====================

  Future<void> logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: const Text('Logout'),
          content: const Text(
            'Are you sure you want to logout?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: dangerFillColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      try {
        await LastScreen.clear();
        await FirebaseAuth.instance.signOut();

        if (!mounted) return;

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const AdminLoginScreen(),
          ),
          (route) => false,
        );
      } catch (error) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logout failed: $error'),
          ),
        );
      }
    }
  }

  // ==================== ADMIN DASHBOARD ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: appBarColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CampusConnect',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Admin Dashboard',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            onPressed: loadProducts,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Products',
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: RefreshIndicator(
        color: accentTextColor,
        onRefresh: loadProducts,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text(
              'Welcome, Admin',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              'Manage your campus products and inventory.',
              style: TextStyle(
                color: secondaryColor,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 22),

            // ==================== DASHBOARD SUMMARY ====================

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: appBarColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.24),
                      ),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.inventory_2_outlined,
                      color: Color(0xFF6EE7B7),
                      size: 30,
                    ),
                  ),

                  const SizedBox(width: 16),

                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Products',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Products in inventory',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Text(
                    '${products.length}',
                    style: const TextStyle(
                      color: Color(0xFF6EE7B7),
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // ==================== QUICK ACTIONS ====================

            Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),

            const SizedBox(height: 13),

            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: openViewOrders,
                    borderRadius: BorderRadius.circular(15),
                    child: Container(
                      height: 115,
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: lightAccentColor,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: accentTextColor,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            color: accentTextColor,
                            size: 27,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Manage Orders',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'View customer orders',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: textColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: InkWell(
                    onTap: showFeedbacks,
                    borderRadius: BorderRadius.circular(15),
                    child: Container(
                      height: 115,
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: backgroundColor,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: borderColor,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(
                            Icons.feedback_outlined,
                            color: accentTextColor,
                            size: 27,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Feedback',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Read student feedback',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: secondaryColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ==================== MANAGE STOCK ====================

            InkWell(
              onTap: openStockManagement,
              borderRadius: BorderRadius.circular(15),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: lightAccentColor,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: accentTextColor,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      color: accentTextColor,
                      size: 27,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Manage Stock',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Update quantity of all products',
                            style: TextStyle(
                              fontSize: 11,
                              color: textColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: secondaryColor,
                      size: 15,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ==================== DARK LOGOUT BUTTON ====================

            InkWell(
              onTap: logout,
              borderRadius: BorderRadius.circular(13),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF27272A),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: const Color(0xFF3F3F46),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.logout,
                      color: Colors.white,
                      size: 22,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Logout',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Sign out from admin account',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white70,
                      size: 15,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            // ==================== PRODUCT MANAGEMENT ====================

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Product Management',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                Text(
                  '${filteredProducts.length} items',
                  style: TextStyle(
                    fontSize: 12,
                    color: secondaryColor,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 13),

            // CATEGORY FILTER

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  'All',
                  'Food',
                  'Stationery',
                  'Drinks',
                  'Other',
                ].map((category) {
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
                }).toList(),
              ),
            ),

            const SizedBox(height: 15),

            // ==================== PRODUCT LIST ====================

            if (isLoading)
              Padding(
                padding: EdgeInsets.only(top: 80),
                child: Center(
                  child: CircularProgressIndicator(
                    color: accentTextColor,
                  ),
                ),
              )
            else if (filteredProducts.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 65),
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
                      'Add your first campus product.',
                      style: TextStyle(
                        color: secondaryColor,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...filteredProducts.map((product) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: borderColor,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: 76,
                        width: 76,
                        decoration: BoxDecoration(
                          color: backgroundColor,
                          border: Border.all(color: borderColor),
                          borderRadius: BorderRadius.circular(12),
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
                              product.stock == null
                                  ? 'Stock not set'
                                  : product.isOutOfStock
                                      ? 'Out of Stock'
                                      : product.isLowStock
                                          ? 'Low Stock: ${product.stock} left'
                                          : 'Stock: ${product.stock}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: product.isOutOfStock
                                    ? dangerColor
                                    : product.isLowStock
                                        ? warningColor
                                        : secondaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Column(
                        children: [
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () {
                              showProductDialog(product: product);
                            },
                            icon: Icon(
                              Icons.edit_outlined,
                              color: primaryColor,
                            ),
                            tooltip: 'Edit',
                          ),

                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () {
                              deleteProduct(product);
                            },
                            icon: Icon(
                              Icons.delete_outline,
                              color: dangerColor,
                            ),
                            tooltip: 'Delete',
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showProductDialog();
        },
        backgroundColor: accentColor,
        foregroundColor: onAccentColor,
        elevation: 3,
        icon: const Icon(Icons.add),
        label: const Text(
          'Add Product',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
