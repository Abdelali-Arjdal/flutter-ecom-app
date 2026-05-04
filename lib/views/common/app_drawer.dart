import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controller/auth_controller.dart';
import '../../data/product_api.dart';
import '../products/category_products_screen.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  Map<String, List<String>> _groupedCategories = {};
  bool _isLoadingCategories = true;
  Map<String, bool> _expandedCategories = {};

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() => _isLoadingCategories = true);
    try {
      final grouped = await ProductApi.fetchGroupedCategories();
      if (mounted) {
        setState(() {
          _groupedCategories = grouped;
          _isLoadingCategories = false;
          // Initialize expanded state
          for (final key in grouped.keys) {
            _expandedCategories[key] = false;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingCategories = false;
          // Use default categories on error
          _groupedCategories = ProductApi.getDefaultCategories();
          for (final key in _groupedCategories.keys) {
            _expandedCategories[key] = false;
          }
        });
      }
      debugPrint('Error loading categories: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthController>();

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Header
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
            ),
            accountName: Text(
              auth.isLoggedIn ? 'User' : 'Guest',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(auth.currentEmail ?? 'Not logged in'),
            currentAccountPicture: CircleAvatar(
              backgroundColor: theme.colorScheme.onPrimary,
              child: Text(
                (auth.currentEmail ?? 'G').isNotEmpty
                    ? (auth.currentEmail ?? 'G')[0].toUpperCase()
                    : 'G',
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          // Menu items
          ListTile(
            leading: const Icon(Icons.storefront),
            title: const Text('Products'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/products');
            },
          ),

          ListTile(
            leading: const Icon(Icons.shopping_cart),
            title: const Text('Cart'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/cart');
            },
          ),

          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('My Orders'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/orders');
            },
          ),

          const Divider(),

          // Categories Section
          ExpansionTile(
            leading: const Icon(Icons.category),
            title: const Text('Categories'),
            initiallyExpanded: false,
            children: [
              if (_isLoadingCategories)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_groupedCategories.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('No categories available'),
                )
              else
                ..._groupedCategories.entries.map((entry) {
                  final mainCategory = entry.key;
                  final subCategories = entry.value;
                  
                  // If no subcategories, make it directly clickable
                  if (subCategories.isEmpty) {
                    return ListTile(
                      leading: const Icon(Icons.label_outline, size: 20),
                      title: Text(
                        mainCategory,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CategoryProductsScreen(
                              categoryName: mainCategory.toLowerCase(),
                            ),
                          ),
                        );
                      },
                    );
                  }
                  
                  // If has subcategories, show as expandable but without "All" option
                  return ExpansionTile(
                    leading: const Icon(Icons.label_outline, size: 20),
                    title: Text(
                      mainCategory,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    initiallyExpanded: _expandedCategories[mainCategory] ?? false,
                    onExpansionChanged: (expanded) {
                      setState(() {
                        _expandedCategories[mainCategory] = expanded;
                      });
                    },
                    children: [
                      // Only show subcategories (removed "All" option)
                      ...subCategories.map((subCategory) {
                        return ListTile(
                          leading: const SizedBox(width: 20),
                          title: Text(
                            _formatCategoryName(subCategory),
                            style: const TextStyle(fontSize: 13),
                          ),
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CategoryProductsScreen(
                                  categoryName: subCategory,
                                ),
                              ),
                            );
                          },
                        );
                      }),
                    ],
                  );
                }),
            ],
          ),

          const Divider(),

          if (!auth.isLoggedIn)
            ListTile(
              leading: const Icon(Icons.login),
              title: const Text('Login'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/login');
              },
            )
          else
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                Navigator.pop(context);
                await context.read<AuthController>().signOut();
              },
            ),
        ],
      ),
    );
  }

  String _formatCategoryName(String category) {
    // Convert "mens-shoes" to "Shoes", "womens-bags" to "Bags", etc.
    if (category.contains('-')) {
      final parts = category.split('-');
      if (parts.length > 1) {
        // Capitalize first letter of each word
        return parts.skip(1).map((part) {
          if (part.isEmpty) return '';
          return part[0].toUpperCase() + part.substring(1);
        }).join(' ');
      }
    }
    // Capitalize first letter
    if (category.isEmpty) return category;
    return category[0].toUpperCase() + category.substring(1);
  }
}
