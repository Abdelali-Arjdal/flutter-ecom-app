import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ProductApi {
  static const String _baseUrl = 'https://dummyjson.com/products';

  /// Fetch all products with pagination to get more products
  static Future<List<Product>> fetchProducts() async {
    final List<Product> allProducts = [];
    int skip = 0;
    const int limit = 100; // Fetch 100 products at a time
    bool hasMore = true;

    while (hasMore) {
      final response = await http.get(
        Uri.parse('$_baseUrl?limit=$limit&skip=$skip'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List products = data['products'] as List;
        final int total = data['total'] as int;

        allProducts.addAll(products.map((item) {
          return Product(
            id: item['id'].toString(),
            name: item['title'],
            imageUrl: item['thumbnail'],
            price: (item['price'] as num).toDouble(),
            description: item['description'] ?? '',
            category: item['category'] ?? 'Uncategorized',
            rating: item['rating'] != null ? (item['rating'] as num).toDouble() : null,
            stock: item['stock'] as int?,
          );
        }));

        skip += limit;
        hasMore = skip < total;
      } else {
        throw Exception('Failed to load products');
      }
    }

    return allProducts;
  }

  /// Fetch products by category
  static Future<List<Product>> fetchProductsByCategory(String category) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/category/$category'),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List products = data['products'] as List;

      return products.map((item) {
        return Product(
          id: item['id'].toString(),
          name: item['title'],
          imageUrl: item['thumbnail'],
          price: (item['price'] as num).toDouble(),
          description: item['description'] ?? '',
          category: item['category'] ?? 'Uncategorized',
          rating: item['rating'] != null ? (item['rating'] as num).toDouble() : null,
          stock: item['stock'] as int?,
        );
      }).toList();
    } else {
      throw Exception('Failed to load products for category: $category');
    }
  }

  /// Fetch all available categories and group them
  static Future<Map<String, List<String>>> fetchGroupedCategories() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/categories'),
      );

      if (response.statusCode == 200) {
        final dynamic data = jsonDecode(response.body);
        List<String> allCategories;
        
        // Handle both array and object responses
        if (data is List) {
          allCategories = data.map((cat) => cat.toString()).toList();
        } else if (data is Map && data.containsKey('categories')) {
          allCategories = (data['categories'] as List).map((cat) => cat.toString()).toList();
        } else {
          // Fallback to default categories
          return getDefaultCategories();
        }
        
        // Remove beauty category if present
        allCategories.removeWhere((cat) => cat.toLowerCase() == 'beauty');
        
        // Group categories
        final Map<String, List<String>> grouped = {};
        
        for (final category in allCategories) {
          final lowerCategory = category.toLowerCase();
          String? mainCategory;
          
          // Determine main category - flexible matching
          if (lowerCategory.startsWith('mens-') || lowerCategory == 'mens') {
            mainCategory = 'Men';
          } else if (lowerCategory.startsWith('womens-') || lowerCategory == 'womens') {
            mainCategory = 'Women';
          } else if (lowerCategory.contains('grocery') || lowerCategory == 'groceries') {
            mainCategory = 'Groceries';
          } else if (lowerCategory == 'smartphones' || 
                     lowerCategory == 'laptops' || 
                     lowerCategory == 'tablets' ||
                     lowerCategory == 'monitors' ||
                     lowerCategory == 'electronics') {
            mainCategory = 'Electronics';
          } else if (lowerCategory == 'furniture') {
            mainCategory = 'Furniture';
          } else if (lowerCategory == 'fragrances') {
            mainCategory = 'Fragrances';
          } else if (lowerCategory == 'home-decoration' || lowerCategory == 'home decoration') {
            mainCategory = 'Home-decoration';
          }
          
          if (mainCategory != null) {
            if (!grouped.containsKey(mainCategory)) {
              grouped[mainCategory] = [];
            }
            // Add subcategory if it's different from main category
            if (category.toLowerCase() != mainCategory.toLowerCase()) {
              grouped[mainCategory]!.add(category);
            }
          }
        }
        
        // If no categories were grouped, return defaults
        if (grouped.isEmpty) {
          return getDefaultCategories();
        }
        
        return grouped;
      } else {
        return getDefaultCategories();
      }
    } catch (e) {
      // Return default grouped categories if API fails
      return getDefaultCategories();
    }
  }

  /// Get default categories as fallback
  static Map<String, List<String>> getDefaultCategories() {
    return {
      'Men': ['mens-shoes', 'mens-shirts', 'mens-watches'],
      'Women': ['womens-bags', 'womens-dresses', 'womens-jewellery'],
      'Groceries': [],
      'Electronics': ['smartphones', 'laptops', 'tablets', 'monitors'],
      'Furniture': [],
      'Fragrances': [],
      'Home-decoration': [],
    };
  }
}
