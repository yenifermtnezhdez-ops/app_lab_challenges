import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/catalog_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/catalog_search_field.dart';
import '../widgets/catalog_header.dart';
import '../widgets/catalog_content.dart';
import '../widgets/offline_banner.dart';
import 'cart_screen.dart';
import 'product_detail_screen.dart';

/// Displays the product catalog and provides access to its main features.
class CatalogScreen extends StatefulWidget {
  /// Creates the catalog screen.
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final provider = context.read<CatalogProvider>();

      provider.loadProducts();
      provider.loadCategories();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text(
          'MarketLab',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        actions: [
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const CartScreen()),
                  );
                },
                icon: Badge(
                  label: Text('${cart.itemCount}'),
                  isLabelVisible: cart.itemCount > 0,
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
                tooltip: 'Mi carrito',
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<CatalogProvider>(
        builder: (context, provider, child) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (provider.isOffline) OfflineBanner(onRetry: provider.retry),

              CatalogSearchField(
                controller: _searchController,
                onChanged: provider.searchProducts,
              ),

              CatalogHeader(
                productCount: provider.products.length,
                total: provider.total,
                lastUpdated: provider.lastUpdated,
              ),

              CategoryChipBar(
                categories: provider.categories,
                selectedCategory: provider.selectedCategory,
                onCategorySelected: (category) {
                  _searchController.clear();
                  provider.selectCategory(category);
                },
              ),

              Expanded(
                child: CatalogContent(
                  status: provider.status,
                  products: provider.products,
                  errorMessage: provider.errorMessage,
                  isLoadingMore: provider.isLoadingMore,
                  hasMore: provider.hasMore,
                  onRefresh: provider.refresh,
                  onLoadMore: provider.loadMoreProducts,
                  onRetry: provider.retry,
                  onProductTap: (product) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ProductDetailScreen(product: product),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
