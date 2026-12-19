import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../providers/catalog_provider.dart';
import 'product_grid.dart';

/// Displays the catalog header and the content for each loading state.
class CatalogContent extends StatelessWidget {
  /// The current loading, success, empty, or error state.
  final CatalogStatus status;

  /// The products currently available for display.
  final List<ProductModel> products;

  /// An optional message describing a catalog loading error.
  final String? errorMessage;

  /// An optional message describing a pagination error.
  final String? paginationErrorMessage;

  /// Indicates whether another page of products is being loaded.
  final bool isLoadingMore;

  /// Indicates whether additional products are available.
  final bool hasMore;

  /// Header content displayed above catalog results.
  final Widget header;

  /// Callback used to refresh the catalog.
  final Future<void> Function() onRefresh;

  /// Callback used to load the next page of products.
  final Future<void> Function() onLoadMore;

  /// Callback invoked when a product is selected.
  final ValueChanged<ProductModel> onProductTap;

  /// Callback used to add a product directly to the cart.
  final ValueChanged<ProductModel> onAddToCart;

  /// Callback used to retry a failed catalog request.
  final VoidCallback onRetry;

  /// Creates catalog content with its state and interaction callbacks.
  const CatalogContent({
    super.key,
    required this.status,
    required this.products,
    required this.errorMessage,
    required this.paginationErrorMessage,
    required this.isLoadingMore,
    required this.hasMore,
    required this.header,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onProductTap,
    required this.onAddToCart,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.axis == Axis.vertical &&
              notification.metrics.extentAfter < 360 &&
              hasMore &&
              !isLoadingMore &&
              paginationErrorMessage == null) {
            onLoadMore();
          }
          return false;
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: header),
            switch (status) {
              CatalogStatus.loading => const ProductGridSkeleton(),
              CatalogStatus.success => ProductGrid(
                products: products,
                onProductTap: onProductTap,
                onAddToCart: onAddToCart,
              ),
              CatalogStatus.empty => SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.search_off_rounded,
                            size: 42,
                            color: theme.colorScheme.onSecondary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'No encontramos productos',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Prueba otro término o explora una categoría diferente.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              CatalogStatus.error => SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.errorContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.wifi_off_rounded,
                            size: 40,
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'No se pudo cargar el catálogo',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          errorMessage ??
                              'Ocurrió un error al cargar el catálogo.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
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
                ),
              ),
            },
            if (status == CatalogStatus.success && isLoadingMore)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
            if (status == CatalogStatus.success &&
                paginationErrorMessage != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  child: Column(
                    children: [
                      Text(
                        paginationErrorMessage!,
                        textAlign: TextAlign.center,
                      ),
                      TextButton(
                        onPressed: onLoadMore,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
