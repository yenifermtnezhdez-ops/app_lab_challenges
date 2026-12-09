import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../providers/catalog_provider.dart';
import 'product_grid.dart';

class CatalogContent extends StatelessWidget {
  final CatalogStatus status;
  final List<ProductModel> products;
  final String? errorMessage;

  final bool isLoadingMore;
  final bool hasMore;

  final Future<void> Function() onRefresh;
  final Future<void> Function() onLoadMore;
  final ValueChanged<ProductModel> onProductTap;
  final VoidCallback onRetry;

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
