import 'package:flutter/material.dart';

import '../models/product_model.dart';
import 'product_card.dart';

/// Displays products in a responsive grid with automatic pagination.
class ProductGrid extends StatefulWidget {
  /// Products currently available in the catalog.
  final List<ProductModel> products;

  /// Callback invoked when a product is selected.
  final ValueChanged<ProductModel> onProductTap;

  /// Callback used to request the next page of products.
  final VoidCallback onLoadMore;

  /// Indicates whether another page is currently loading.
  final bool isLoadingMore;

  /// Indicates whether more products are available.
  final bool hasMore;

  /// Creates a product grid with pagination and selection callbacks.
  const ProductGrid({
    super.key,
    required this.products,
    required this.onProductTap,
    required this.onLoadMore,
    required this.isLoadingMore,
    required this.hasMore,
  });

  @override
  State<ProductGrid> createState() => _ProductGridState();
}

/// Manages the grid scroll controller and pagination detection.
class _ProductGridState extends State<ProductGrid> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  // Requests more products when the user approaches the end of the grid.
  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.extentAfter < 300 &&
        widget.hasMore &&
        !widget.isLoadingMore) {
      widget.onLoadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = MediaQuery.sizeOf(context).width >= 600 ? 3 : 2;

    return GridView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: widget.products.length + (widget.isLoadingMore ? 1 : 0),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.68,
      ),
      itemBuilder: (context, index) {
        if (index >= widget.products.length) {
          return const Center(child: CircularProgressIndicator());
        }

        final product = widget.products[index];

        return ProductCard(
          product: product,
          onTap: () => widget.onProductTap(product),
        );
      },
    );
  }
}
