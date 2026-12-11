
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController =
      TextEditingController();

  final DataServices dataServices = DataServices();

  String searchQuery = '';
  String selectedCategory = 'All';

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
  }

  // Retrieve products from Firestore.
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
  void openCart() async {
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
    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      openLogin();
      return;
    }

    Map<String, dynamic>? userData =
        await dataServices.getUser(user.uid);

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
      debugPrint('User profile not found in Firestore.');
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

  // Check whether a user is logged in.
  bool get isUserLoggedIn {
    return FirebaseAuth.instance.currentUser != null;
  }

  // Add or edit a product.
  Future<void> showProductDialog({Product? product}) async {
    if (!isUserLoggedIn) {
      openLogin();
      return;
    }

    final nameController =
        TextEditingController(text: product?.name ?? '');

    final priceController =
        TextEditingController(text: product?.price ?? '');

    final imageController =
        TextEditingController(text: product?.image ?? '');

    String category = product?.category ?? 'Food';

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                product == null ? 'Add Product' : 'Edit Product',
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Product Name',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter product name';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      TextFormField(
                        controller: priceController,
                        decoration: const InputDecoration(
                          labelText: 'Product Price',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter product price';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      TextFormField(
                        controller: imageController,
                        decoration: const InputDecoration(
                          labelText: 'Image Asset Path',
                          hintText: 'assets/images/product.png',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter image asset path';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      DropdownButtonFormField<String>(
                        value: category,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Food',
                            child: Text('Food'),
                          ),
                          DropdownMenuItem(
                            value: 'Stationery',
                            child: Text('Stationery'),
                          ),
                          DropdownMenuItem(
                            value: 'Drinks',
                            child: Text('Drinks'),
                          ),
                          DropdownMenuItem(
                            value: 'Other',
                            child: Text('Other'),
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
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Cancel'),
                ),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF203F89),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(dialogContext, true);
                    }
                  },
                  child: Text(
                    product == null ? 'Add' : 'Update',
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == true) {
      try {
        final newProduct = Product(
          id: product?.id ??
              DateTime.now().millisecondsSinceEpoch.toString(),
          name: nameController.text.trim(),
          price: priceController.text.trim(),
          image: imageController.text.trim(),
          category: category,
        );

        if (product == null) {
          await dataServices.addProduct(newProduct);
        } else {
          await dataServices.updateProduct(newProduct);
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
      } catch (error) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Operation failed: $error'),
          ),
        );
      }
    }

    nameController.dispose();
    priceController.dispose();
    imageController.dispose();
  }

  // Delete product.
  Future<void> deleteProduct(Product product) async {
    if (!isUserLoggedIn) {
      openLogin();
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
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
                backgroundColor: Colors.red,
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
        await dataServices.deleteProduct(product.id);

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
          SnackBar(
            content: Text('Delete failed: $error'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,

        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.school,
              color: Color(0xFF203F89),
              size: 30,
            ),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                'CampusConnect',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Color(0xFF203F89),
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
          ],
        ),

        actions: [
          // Product management button for logged-in users.
          if (isUserLoggedIn)
            IconButton(
              onPressed: () {
                showProductDialog();
              },
              tooltip: 'Add Product',
              icon: const Icon(
                Icons.add_box_outlined,
                color: Color(0xFF203F89),
              ),
            ),

          // Shopping cart.
          IconButton(
            onPressed: openCart,
            tooltip: 'Shopping Cart',
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.shopping_cart,
                  color: Color(0xFF203F89),
                  size: 28,
                ),
                if (cartItems.isNotEmpty)
                  Positioned(
                    right: -7,
                    top: -7,
                    child: CircleAvatar(
                      radius: 9,
                      backgroundColor: Colors.red,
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

          TextButton(
            onPressed: openLogin,
            child: const Text(
              'Login',
              style: TextStyle(
                color: Color(0xFF203F89),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF203F89),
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

          PopupMenuButton<String>(
            tooltip: 'More options',
            icon: const Icon(
              Icons.menu,
              color: Color(0xFF203F89),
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
                    color: const Color(0xFF203F89),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, Student! 👋',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Your campus essentials, all in one place.',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.white70,
                        ),
                      ),
                      SizedBox(height: 16),
                      Row(
                        children: [
                          Icon(
                            Icons.shopping_bag_outlined,
                            color: Colors.white,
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
                      color: Color(0xFF203F89),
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
                    fillColor: const Color(0xFFF8FAFF),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFFDCE5F5),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFFDCE5F5),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFF203F89),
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
                    color: Color(0xFF203F89),
                  ),
                ),

                const SizedBox(height: 15),

                Row(
                  children: categories.map((category) {
                    final String name = category['name'] as String;
                    final IconData icon = category['icon'] as IconData;
                    final bool isSelected = selectedCategory == name;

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
                                    ? const Color(0xFF203F89)
                                    : const Color(0xFFE8F0FF),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                icon,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF203F89),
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
                                    ? const Color(0xFF203F89)
                                    : Colors.black87,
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
                        color: Color(0xFF203F89),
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
                        child: const Text('View All'),
                      ),
                  ],
                ),

                const SizedBox(height: 15),

                if (isLoadingProducts)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (productsError != null)
                  Center(
                    child: Column(
                      children: [
                        const Text('Unable to load products'),
                        TextButton(
                          onPressed: loadProducts,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                else if (filteredProducts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 55,
                          color: Colors.blueGrey,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No products found',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ],
                    ),
                  )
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

  // Product card.
  Widget productCard({
    required Product product,
    required VoidCallback onAdd,
  }) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shadowColor: Colors.black12,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFF0F2F8)),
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
                  color: const Color(0xFFE8F0FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Image.asset(
                      product.image,
                      fit: BoxFit.contain,
                      width: double.infinity,
                      height: double.infinity,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.image_not_supported,
                          size: 45,
                          color: Colors.blueGrey,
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
                color: Color(0xFF202A44),
              ),
            ),

            const SizedBox(height: 4),

            Text(
              product.category,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.blueGrey,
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
                      color: Color(0xFF203F89),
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
                      color: Color(0xFF203F89),
                      size: 27,
                    ),
                  ),
                ),
              ],
            ),

            // Edit and Delete buttons for logged-in users.
            if (isUserLoggedIn) ...[
              const Divider(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    onPressed: () {
                      showProductDialog(product: product);
                    },
                    tooltip: 'Edit Product',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.edit,
                      color: Color(0xFF203F89),
                      size: 20,
                    ),
                  ),

                  IconButton(
                    onPressed: () {
                      deleteProduct(product);
                    },
                    tooltip: 'Delete Product',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
