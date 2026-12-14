
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../dataservices.dart';
import '../Models/Product.dart';
import 'AdminLoginScreen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final DataServices dataServices = DataServices();

  List<Product> products = [];
  bool isLoading = true;

  static const Color primaryColor = Color(0xFF203F89);

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  // ==================== READ ====================

  Future<void> readProducts() async {
    final loadedProducts = await dataServices.getProducts();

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

  // ==================== CREATE ====================

  Future<void> createProduct(Product newProduct) async {
    await dataServices.addProduct(newProduct);
  }

  // ==================== UPDATE ====================

  Future<void> updateProduct(Product updatedProduct) async {
    await dataServices.updateProduct(updatedProduct);
  }

  // ==================== ADD / EDIT FORM ====================

  Future<void> showProductDialog({Product? product}) async {
    final nameController =
        TextEditingController(text: product?.name ?? '');

    final priceController =
        TextEditingController(text: product?.price ?? '');

    final imageController =
        TextEditingController(text: product?.image ?? '');

    String category = product?.category ?? 'Food';

    final formKey = GlobalKey<FormState>();

    try {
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
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Enter product name';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 12),

                        TextFormField(
                          controller: priceController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Product Price',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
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
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Enter image path';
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
                      backgroundColor: primaryColor,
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
        final newProduct = Product(
          id: product?.id ??
              DateTime.now().millisecondsSinceEpoch.toString(),
          name: nameController.text.trim(),
          price: priceController.text.trim(),
          image: imageController.text.trim(),
          category: category,
        );

        if (product == null) {
          await createProduct(newProduct);
        } else {
          await updateProduct(newProduct);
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
        SnackBar(content: Text('Operation failed: $error')),
      );
    } finally {
      nameController.dispose();
      priceController.dispose();
      imageController.dispose();
    }
  }

  // ==================== DELETE ====================

  Future<void> removeProduct(String id) async {
    await dataServices.deleteProduct(id);
  }

  Future<void> deleteProduct(Product product) async {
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
                backgroundColor: Colors.red,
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

  // ==================== ADMIN SCREEN UI ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),

      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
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
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: loadProducts,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Products',
          ),

          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Product Management',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Add, update and manage campus products.',
              style: TextStyle(
                color: Colors.blueGrey,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 20),

            // TOTAL PRODUCTS
            Card(
              elevation: 1,
              color: Colors.white,
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE8F0FF),
                  child: Icon(
                    Icons.inventory_2_outlined,
                    color: primaryColor,
                  ),
                ),
                title: const Text(
                  'Total Products',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: Text(
                  '${products.length}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'All Products',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            // PRODUCT LIST
            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : products.isEmpty
                      ? const Center(
                          child: Text('No products available'),
                        )
                      : ListView.builder(
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            final product = products[index];

                            return Card(
                              color: Colors.white,
                              elevation: 2,
                              margin: const EdgeInsets.only(
                                bottom: 12,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Row(
                                  children: [
                                    // PRODUCT IMAGE
                                    Container(
                                      height: 75,
                                      width: 75,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE8F0FF),
                                        borderRadius:
                                            BorderRadius.circular(10),
                                      ),
                                      child: Image.asset(
                                        product.image,
                                        fit: BoxFit.contain,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          return const Icon(
                                            Icons.image_not_supported,
                                            color: Colors.blueGrey,
                                            size: 35,
                                          );
                                        },
                                      ),
                                    ),

                                    const SizedBox(width: 12),

                                    // PRODUCT DETAILS
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            product.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),

                                          const SizedBox(height: 4),

                                          Text(
                                            product.category,
                                            style: const TextStyle(
                                              color: Colors.blueGrey,
                                              fontSize: 12,
                                            ),
                                          ),

                                          const SizedBox(height: 4),

                                          Text(
                                            product.price,
                                            style: const TextStyle(
                                              color: primaryColor,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // EDIT AND DELETE BUTTONS
                                    Column(
                                      children: [
                                        IconButton(
                                          onPressed: () {
                                            showProductDialog(
                                              product: product,
                                            );
                                          },
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            color: primaryColor,
                                          ),
                                        ),

                                        IconButton(
                                          onPressed: () {
                                            deleteProduct(product);
                                          },
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),

      // ADD PRODUCT BUTTON
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showProductDialog();
        },
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),
    );
  }
}
