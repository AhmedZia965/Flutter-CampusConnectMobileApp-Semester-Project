
import 'dart:async';

import 'package:flutter/material.dart';

import '../Theme/AppTheme.dart';
import '../Theme/ThemeController.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:shared_preferences/shared_preferences.dart';

import 'Cart.dart';
import 'MyOrders.dart';
import 'HelpSupport.dart';
import 'MyProfile.dart';
import 'StockAlertsScreen.dart';
import '../Api_Services/NewsScreen.dart';
import '../FirestoreCrud/ProductServices.dart';
import '../FirestoreCrud/UserServices.dart';
import '../FirestoreCrud/StockAlertServices.dart';
import '../Models/Product.dart';
import '../Models/User.dart';
import '../Models/StockAlert.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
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
  final TextEditingController searchController =
      TextEditingController();

  final ProductServices productServices = ProductServices();
  final UserServices userServices = UserServices();
  final StockAlertServices stockAlertServices = StockAlertServices();

  // Products this customer already has a back-in-stock alert for, and how
  // many alerts have come back in stock.
  Set<String> alertProductIds = {};
  int notifiedAlertCount = 0;
  StreamSubscription<List<StockAlert>>? stockAlertsSubscription;


  String searchQuery = '';
  String selectedCategory = '';
  String studentName = 'Student';

  bool get isLoggedIn =>
      auth.FirebaseAuth.instance.currentUser != null;

  List<Product> products = [];
  bool isLoadingProducts = true;
  String? productsError;

  final List<Map<String, String>> cartItems = [];

  final List<Map<String, dynamic>> categories = [
    {'name': 'Food', 'icon': Icons.restaurant},
    {'name': 'Stationery', 'icon': Icons.menu_book},
    {'name': 'Drinks', 'icon': Icons.local_cafe},
    {'name': 'Other', 'icon': Icons.shopping_bag},
  ];

  @override
  void initState() {
    super.initState();
    LastScreen.save('customer_home');
    loadProducts();
    loadCategoryPreference();
    loadUserName();
    watchStockAlerts();
  }

  // Keep the Notify Me buttons and the alerts badge up to date.
  void watchStockAlerts() {
    final user = auth.FirebaseAuth.instance.currentUser;
    if (user == null) return;

    stockAlertsSubscription =
        stockAlertServices.watchUserAlerts(user.uid).listen((alerts) {
      if (!mounted) return;

      setState(() {
        alertProductIds = alerts.map((alert) => alert.productId).toSet();
        notifiedAlertCount =
            alerts.where((alert) => alert.isNotified).length;
      });
    }, onError: (Object error, StackTrace stackTrace) {
      // Badge/alerts simply stay as they are if the stream fails
      // (offline, rules); Home itself must keep working.
      debugPrint('Stock alerts stream failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    });
  }

  // READ: Retrieve products from Firestore.
  Future<void> loadProducts() async {
    try {
      setState(() {
        isLoadingProducts = true;
        productsError = null;
      });

      final loadedProducts = await productServices.getProducts();

      if (!mounted) return;

      setState(() {
        products = loadedProducts;
        isLoadingProducts = false;
      });
    } catch (error) {
      debugPrint('Caught error in HomeScreen.dart: $error');
      if (!mounted) return;

      setState(() {
        productsError = error.toString();
        isLoadingProducts = false;
      });
    }
  }

  // Load logged-in user's name from Firestore.
  Future<void> loadUserName() async {
    auth.User? user = auth.FirebaseAuth.instance.currentUser;

    if (user == null) return;

    try {
      User? userData = await userServices.getUser(user.uid);

      if (!mounted) return;

      if (userData != null) {
        setState(() {
          studentName = userData.name;
        });
      }
    } catch (error) {
      debugPrint('Unable to load user name: $error');
    }
  }

  // Start with no category selected.
  Future<void> loadCategoryPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('selectedCategory');
    } catch (error, stackTrace) {
      debugPrint('Category preference load failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }

    if (!mounted) return;

    setState(() {
      selectedCategory = '';
    });
  }

  // Save selected category.
  Future<void> saveCategoryPreference(String category) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selectedCategory', category);
    } catch (error, stackTrace) {
      debugPrint('Category preference save failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  // Search and category filtering.
  List<Product> get filteredProducts {
    if (selectedCategory.isEmpty) {
      return [];
    }

    return products.where((product) {
      final matchesSearch = product.name
          .toLowerCase()
          .contains(searchQuery.toLowerCase());

      final matchesCategory =
          product.category == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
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
  void didPopNext() {
    // Back on Home: it is the current screen again.
    LastScreen.save('customer_home');
  }

  @override
  void dispose() {
    LastScreen.routeObserver.unsubscribe(this);
    searchController.dispose();
    stockAlertsSubscription?.cancel();
    super.dispose();
  }

  // Add product to cart, respecting the available stock.
  void addToCart(Product product) {
    if (product.isOutOfStock) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${product.name} is out of stock.')),
      );
      return;
    }

    final inCart =
        cartItems.where((item) => item['id'] == product.id).length;

    if (product.stock != null && inCart >= product.stock!) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Only ${product.stock} of ${product.name} in stock.'),
        ),
      );
      return;
    }

    setState(() {
      cartItems.add({
        'id': product.id,
        'name': product.name,
        'price': product.price,
        'image': product.image,
        'category': product.category,
        'stock': product.stock?.toString() ?? '',
      });
    });
  }

  // Ask to be told when an out-of-stock product is available again.
  Future<void> requestStockAlert(Product product) async {
    final user = auth.FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login to set a stock alert.'),
        ),
      );
      return;
    }

    try {
      final created = await stockAlertServices.requestAlert(
        StockAlert(
          userId: user.uid,
          userEmail: user.email ?? '',
          productId: product.id,
          productName: product.name,
        ),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            created
                ? 'We will alert you when ${product.name} is back in stock.'
                : 'You already have a stock alert for ${product.name}.',
          ),
        ),
      );
    } catch (error) {
      debugPrint('Caught error in HomeScreen.dart: $error');
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to set stock alert: $error'),
          backgroundColor: dangerFillColor,
        ),
      );
    }
  }

  // Open back-in-stock alerts.
  Future<void> openStockAlerts() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StockAlertsScreen(
          cartItems: cartItems,
          onCartChanged: () {
            if (mounted) setState(() {});
          },
        ),
      ),
    );

    if (mounted) {
      setState(() {});
      loadProducts();
    }
  }

  // Open cart.
  Future<void> openCart() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CartScreen(
          cartItems: cartItems,
        ),
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  // Retrieve logged-in user's profile.
  Future<void> openProfile() async {
    auth.User? user = auth.FirebaseAuth.instance.currentUser;

    if (user == null) {
      return;
    }

    try {

      User? userData = await userServices.getUser(user.uid);

      if (!mounted) return;

      if (userData != null) {

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MyProfileScreen(
              userData: userData,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('User profile not found in Firestore.'),
          ),
        );
      }
    } catch (error) {
      debugPrint('Profile loading error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to open profile: $error'),
        ),
      );
    }
  }

  // Open Campus News.
  void openNews() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const NewsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: cardColor,
        foregroundColor: primaryColor,
        iconTheme: IconThemeData(color: primaryColor),
        actionsIconTheme: IconThemeData(color: primaryColor),
        elevation: 0,
        scrolledUnderElevation: 0,

        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.school,
              color: primaryColor,
              size: 30,
            ),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                'CampusConnect',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
          ],
        ),

        actions: [
          ThemeToggleButton(iconColor: primaryColor),

          // Back-in-stock alerts.
          IconButton(
            onPressed: openStockAlerts,
            tooltip: 'Stock Alerts',
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  Icons.notifications_outlined,
                  color: primaryColor,
                  size: 27,
                ),
                if (notifiedAlertCount > 0)
                  Positioned(
                    right: -7,
                    top: -7,
                    child: CircleAvatar(
                      radius: 9,
                      backgroundColor: dangerFillColor,
                      child: Text(
                        '$notifiedAlertCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Shopping cart.
          IconButton(
            onPressed: openCart,
            tooltip: 'Shopping Cart',
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  Icons.shopping_cart,
                  color: primaryColor,
                  size: 28,
                ),
                if (cartItems.isNotEmpty)
                  Positioned(
                    right: -7,
                    top: -7,
                    child: CircleAvatar(
                      radius: 9,
                      backgroundColor: accentColor,
                      child: Text(
                        '${cartItems.length}',
                        style: TextStyle(
                          color: onAccentColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          PopupMenuButton<String>(
            tooltip: 'More options',
            icon: Icon(
              Icons.menu,
              color: primaryColor,
              size: 27,
            ),
            onSelected: (value) {
              if (value == 'home') {
                setState(() {
                  selectedCategory = '';
                  searchQuery = '';
                  searchController.clear();
                });

                saveCategoryPreference('');
              } else if (value == 'profile') {
                openProfile();
              } else if (value == 'orders') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MyOrdersScreen(),
                  ),
                );
              } else if (value == 'alerts') {
                openStockAlerts();
              } else if (value == 'help') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HelpSupportScreen(),
                  ),
                );
              } else if (value == 'news') {
                openNews();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'home',
                child: Row(
                  children: [
                    Icon(Icons.home_outlined),
                    SizedBox(width: 10),
                    Text('Home'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person_outline),
                    SizedBox(width: 10),
                    Text('My Profile'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'orders',
                child: Row(
                  children: [
                    Icon(Icons.receipt_long_outlined),
                    SizedBox(width: 10),
                    Text('My Orders'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'alerts',
                child: Row(
                  children: [
                    Icon(Icons.notifications_outlined),
                    SizedBox(width: 10),
                    Text('Stock Alerts'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'help',
                child: Row(
                  children: [
                    Icon(Icons.help_outline),
                    SizedBox(width: 10),
                    Text('Help & Support'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'news',
                child: Row(
                  children: [
                    Icon(Icons.newspaper),
                    SizedBox(width: 10),
                    Text('Campus News'),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(width: 4),
        ],
      ),

      body: SafeArea(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                const SizedBox(height: 10),

                // Welcome banner.
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    // Banner body follows the theme: light card in light
                    // mode, dark card in dark mode, border visible in both.
                    color: cardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, $studentName! 👋',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Your campus essentials, all in one place.',
                        style: TextStyle(
                          fontSize: 15,
                          color: secondaryColor,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Icon(
                            Icons.shopping_bag_outlined,
                            color: accentTextColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Explore food, drinks and stationery',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // Search bar. This is a live filter, not a submit
                // form, so it is intentionally not form-validated:
                // the query is capped, trimmed and sanitised, and
                // matching uses literal contains() so special
                // characters can never break it.
                TextField(
                  controller: searchController,
                  maxLength: 60,
                  textInputAction: TextInputAction.search,
                  onChanged: (String value) {
                    setState(() {
                      searchQuery = value
                          .replaceAll(
                            RegExp(r'[\x00-\x1F\x7F]'),
                            '',
                          )
                          .trim()
                          .replaceAll(RegExp(r'\s+'), ' ');
                    });
                  },
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: 'Search food, stationery...',
                    prefixIcon: Icon(
                      Icons.search,
                      color: accentTextColor,
                    ),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              searchController.clear();
                              setState(() {
                                searchQuery = '';
                              });
                            },
                            icon: const Icon(Icons.clear),
                          )
                        : null,
                    filled: true,
                    fillColor: cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: borderColor,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: borderColor,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: accentTextColor,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                Text(
                  'Categories',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),

                const SizedBox(height: 15),

                Row(
                  children: categories.map((category) {
                    final String name = category['name'] as String;
                    final IconData icon = category['icon'] as IconData;
                    final bool isSelected =
                        selectedCategory == name;

                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedCategory = name;
                          });

                          saveCategoryPreference(name);
                        },
                        child: Column(
                          children: [
                            Container(
                              height: 58,
                              width: 58,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? accentColor
                                    : lightAccentColor,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? accentColor
                                      : borderColor,
                                ),
                              ),
                              child: Icon(
                                icon,
                                color: isSelected
                                    ? onAccentColor
                                    : accentTextColor,
                                size: 29,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              name,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected
                                    ? accentTextColor
                                    : textColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 28),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Popular Items',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),

                    if (selectedCategory.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            selectedCategory = '';
                          });

                          saveCategoryPreference('');
                        },
                        child: Text(
                          'Clear',
                          style: TextStyle(color: accentTextColor),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 15),

                // Loading products.
                if (isLoadingProducts)
                  Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: CircularProgressIndicator(
                        color: accentTextColor,
                      ),
                    ),
                  )

                // Error loading products.
                else if (productsError != null)
                  Center(
                    child: Column(
                      children: [
                        const Text('Unable to load products'),
                        TextButton(
                          onPressed: loadProducts,
                          child: Text(
                            'Retry',
                            style: TextStyle(color: accentTextColor),
                          ),
                        ),
                      ],
                    ),
                  )

                // No category selected.
                else if (selectedCategory.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      children: [
                        Icon(
                          Icons.category_outlined,
                          size: 55,
                          color: secondaryColor,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Select a category to view products',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: secondaryColor,
                          ),
                        ),
                      ],
                    ),
                  )

                // No products found.
                else if (filteredProducts.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 55,
                          color: secondaryColor,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No products found',
                          style: TextStyle(
                            fontSize: 16,
                            color: secondaryColor,
                          ),
                        ),
                      ],
                    ),
                  )

                // Display products.
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredProducts.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.70,
                    ),
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];

                      return productCard(
                        product: product,
                        onAdd: () => addToCart(product),
                      );
                    },
                  ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Product card: display product and add it to the cart.
  Widget productCard({
    required Product product,
    required VoidCallback onAdd,
  }) {
    return Card(
      color: cardColor,
      elevation: 2,
      shadowColor: Colors.black12,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: borderColor),
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: product.image.startsWith('http')
                        ? Image.network(
                            product.image,
                            fit: BoxFit.contain,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.image_not_supported,
                                size: 45,
                                color: secondaryColor,
                              );
                            },
                          )
                        : Image.asset(
                            product.image,
                            fit: BoxFit.contain,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.image_not_supported,
                                size: 45,
                                color: secondaryColor,
                              );
                            },
                          ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 9),

            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              product.category,
              style: TextStyle(
                fontSize: 11,
                color: secondaryColor,
              ),
            ),

            const SizedBox(height: 4),

            // Stock state: customers can always see what is out of stock.
            Text(
              product.isOutOfStock
                  ? 'Out of Stock'
                  : product.isLowStock
                      ? 'Only ${product.stock} left'
                      : product.stock != null
                          ? '${product.stock} in stock'
                          : 'In Stock',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: product.isOutOfStock
                    ? dangerColor
                    : product.isLowStock
                        ? warningColor
                        : accentTextColor,
              ),
            ),

            const SizedBox(height: 7),

            Row(
              children: [
                Expanded(
                  child: Text(
                    product.price,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: accentTextColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                if (product.isOutOfStock)
                  TextButton.icon(
                    onPressed: alertProductIds.contains(product.id)
                        ? null
                        : () => requestStockAlert(product),
                    style: TextButton.styleFrom(
                      foregroundColor: accentTextColor,
                      disabledForegroundColor: secondaryColor,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: const Size(0, 36),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: Icon(
                      alertProductIds.contains(product.id)
                          ? Icons.notifications_active
                          : Icons.notifications_none_outlined,
                      size: 18,
                    ),
                    label: Text(
                      alertProductIds.contains(product.id)
                          ? 'Alert Set'
                          : 'Notify Me',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else
                  InkWell(
                    onTap: onAdd,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: Icon(
                        Icons.add_circle,
                        color: accentTextColor,
                        size: 27,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
