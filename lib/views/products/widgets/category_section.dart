import 'package:flutter/material.dart';
import '../../../models/product.dart';
import '../category_products_screen.dart';
import 'product_card.dart';

class CategorySection extends StatefulWidget {
  final String categoryName;
  final List<Product> products;
  final Function(Product) onProductTap;

  const CategorySection({
    super.key,
    required this.categoryName,
    required this.products,
    required this.onProductTap,
  });

  @override
  State<CategorySection> createState() => _CategorySectionState();
}

class _CategorySectionState extends State<CategorySection> {
  static const int _itemsToShow = 4;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final productsToShow = widget.products.take(_itemsToShow).toList();
    final hasMore = widget.products.length > _itemsToShow;

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.categoryName,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (hasMore)
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CategoryProductsScreen(
                            categoryName: widget.categoryName,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('View More'),
                  ),
              ],
            ),
          ),
          // Products Grid
          SizedBox(
            height: 280,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: productsToShow.length,
              itemBuilder: (context, index) {
                final product = productsToShow[index];
                return Container(
                  width: 180,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  child: ProductCard(
                    product: product,
                    onTap: () => widget.onProductTap(product),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
