
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:shared_preferences/shared_preferences.dart';

import 'login.dart';
import 'signup.dart';
import 'Cart.dart';
import 'MyOrders.dart';
import 'HelpSupport.dart';
import 'MyProfile.dart';
import 'Api_Services/NewsScreen.dart';
import 'dataservices.dart';
import 'Models/Product.dart';
import 'Models/User.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController =
      TextEditingController();

  final DataServices dataServices = DataServices();

  static const Color primaryColor = Color(0xFF18181B);
  static const Color accentColor = Color(0xFF059669);
  static const Color backgroundColor = Color(0xFFF4F4F5);
  static const Color textColor = Color(0xFF27272A);
  static const Color secondaryColor = Color(0xFF71717A);
  static const Color cardColor = Color(0xFFFFFFFF);

  String searchQuery = '';
  String selectedCategory = 'All';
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
    loadProducts();
    loadCategoryPreference();
    loadUserName();
  }

  // READ: Retrieve products from Firestore.
  Future<void> loadProducts() async {
    try {
      setState(() {
        isLoadingProducts = true;
        productsError = null;
      });

      final loadedProducts = await dataServices.getProducts();

      if (!mounted) return;

      setState(() {
        products = loadedProducts;
        isLoadingProducts = false;
      });
    } catch (error) {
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
      User? userData = await dataServices.getUser(user.uid);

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

  // Load previously selected category.
  Future<void> loadCategoryPreference() async {
    final prefs = await SharedPreferences.getInstance();

    final savedCategory =
        prefs.getString('selectedCategory') ?? 'All';

    if (!mounted) return;

    setState(() {
      selectedCategory = savedCategory;
    });
  }

  // Save selected category.
  Future<void> saveCategoryPreference(String category) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('selectedCategory', category);
  }

  // Search and category filtering.
  List<Product> get filteredProducts {
    final filtered = products.where((product) {
      final matchesSearch = product.name
          .toLowerCase()
          .contains(searchQuery.toLowerCase());

      final matchesCategory = selectedCategory == 'All' ||
          product.category == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();

    if (selectedCategory == 'All' && searchQuery.isEmpty) {
      return filtered.take(10).toList();
    }

    return filtered;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Add product to cart.
  void addToCart(Map<String, String> product) {
    setState(() {
      cartItems.add(Map<String, String>.from(product));
    });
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

  void openLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );
  }

  void openSignUp() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SignUpScreen(),
      ),
    );
  }

  // Retrieve logged-in user's profile.
  Future<void> openProfile() async {
    auth.User? user = auth.FirebaseAuth.instance.currentUser;

    if (user == null) {
      openLogin();
      return;
    }

    try {
      debugPrint('Logged-in UID: ${user.uid}');

      User? userData = await dataServices.getUser(user.uid);

      if (!mounted) return;

      if (userData != null) {
        debugPrint('User name: ${userData.name}');
        debugPrint('User email: ${userData.email}');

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
        elevation: 0,
        scrolledUnderElevation: 0,

        title: const Row(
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
          // Shopping cart.
          IconButton(
            onPressed: openCart,
            tooltip: 'Shopping Cart',
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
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

          // Show Login and Sign Up only for guests.
          if (!isLoggedIn) ...[
            TextButton(
              onPressed: openLogin,
              child: const Text(
                'Login',
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                onPressed: openSignUp,
                child: const Text('Sign Up'),
              ),
            ),
          ],

          PopupMenuButton<String>(
            tooltip: 'More options',
            icon: const Icon(
              Icons.menu,
              color: primaryColor,
              size: 27,
            ),
            onSelected: (value) {
              if (value == 'home') {
                setState(() {
                  selectedCategory = 'All';
                  searchQuery = '';
                  searchController.clear();
                });

                saveCategoryPreference('All');
              } else if (value == 'profile') {
                openProfile();
              } else if (value == 'orders') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MyOrdersScreen(),
                  ),
                );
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
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, $studentName! 👋',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Your campus essentials, all in one place.',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Row(
                        children: [
                          Icon(
                            Icons.shopping_bag_outlined,
                            color: Color(0xFF34D399),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Explore food, drinks and stationery',
                              style: TextStyle(
                                color: Colors.white,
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

                // Search bar.
                TextField(
                  controller: searchController,
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search food, stationery...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: accentColor,
                    ),
                    suffixIcon: searchQuery.isNotEmpty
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
                      borderSide: const BorderSide(
                        color: Color(0xFFE4E4E7),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFFE4E4E7),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: accentColor,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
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
                          final newCategory =
                              isSelected ? 'All' : name;

                          setState(() {
                            selectedCategory = newCategory;
                          });

                          saveCategoryPreference(newCategory);
                        },
                        child: Column(
                          children: [
                            Container(
                              height: 58,
                              width: 58,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? accentColor
                                    : const Color(0xFFD1FAE5),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                icon,
                                color: isSelected
                                    ? Colors.white
                                    : accentColor,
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
                                    ? accentColor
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
                    const Text(
                      'Popular Items',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),

                    if (selectedCategory != 'All')
                      TextButton(
                        onPressed: () {
                          setState(() {
                            selectedCategory = 'All';
                          });

                          saveCategoryPreference('All');
                        },
                        child: const Text(
                          'View All',
                          style: TextStyle(color: accentColor),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 15),

                // Loading products.
                if (isLoadingProducts)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: CircularProgressIndicator(
                        color: accentColor,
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
                          child: const Text(
                            'Retry',
                            style: TextStyle(color: accentColor),
                          ),
                        ),
                      ],
                    ),
                  )

                // No products found.
                else if (filteredProducts.isEmpty)
                  const Padding(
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
                      childAspectRatio: 0.78,
                    ),
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];

                      return productCard(
                        product: product,
                        onAdd: () {
                          addToCart({
                            'name': product.name,
                            'price': product.price,
                            'image': product.image,
                            'category': product.category,
                          });
                        },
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
        side: const BorderSide(color: Color(0xFFE4E4E7)),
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
                              return const Icon(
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
                              return const Icon(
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
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              product.category,
              style: const TextStyle(
                fontSize: 11,
                color: secondaryColor,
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
                    style: const TextStyle(
                      fontSize: 13,
                      color: accentColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                InkWell(
                  onTap: onAdd,
                  borderRadius: BorderRadius.circular(20),
                  child: const Padding(
                    padding: EdgeInsets.all(3),
                    child: Icon(
                      Icons.add_circle,
                      color: accentColor,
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
