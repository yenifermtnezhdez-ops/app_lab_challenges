import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../providers/catalog_provider.dart';
import 'product_grid.dart';

/// Displays the appropriate catalog content based on its current state.
class CatalogContent extends StatelessWidget {
  /// The current loading, success, empty, or error state.
  final CatalogStatus status;

  /// The products currently available for display.
  final List<ProductModel> products;

  /// An optional message describing a catalog loading error.
  final String? errorMessage;

  /// Indicates whether another page of products is being loaded.
  final bool isLoadingMore;

  /// Indicates whether additional products are available.
  final bool hasMore;

  /// Callback used to refresh the catalog.
  final Future<void> Function() onRefresh;

  /// Callback used to load the next page of products.
  final Future<void> Function() onLoadMore;

  /// Callback invoked when a product is selected.
  final ValueChanged<ProductModel> onProductTap;

  /// Callback used to retry a failed catalog request.
  final VoidCallback onRetry;

  /// Creates catalog content with its state and interaction callbacks.
  const CatalogContent({
    super.key,
    required this.status,
    required this.products,
    required this.errorMessage,
    required this.isLoadingMore,
    required this.hasMore,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onProductTap,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case CatalogStatus.loading:
        return const Center(child: CircularProgressIndicator());

      case CatalogStatus.success:
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ProductGrid(
            products: products,
            onProductTap: onProductTap,
            onLoadMore: onLoadMore,
            isLoadingMore: isLoadingMore,
            hasMore: hasMore,
          ),
        );

      case CatalogStatus.empty:
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              SizedBox(height: 100),
              Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Center(
                child: Text(
                  'No se encontraron productos.',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        );

      case CatalogStatus.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.wifi_off_rounded,
                  size: 64,
                  color: Colors.grey,
                ),
                const SizedBox(height: 16),
                Text(
                  errorMessage ?? 'Ocurrió un error al cargar el catálogo.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        );
    }
  }
}
