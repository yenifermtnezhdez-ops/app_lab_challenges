
import 'package:flutter/material.dart';

import '../models/product_model.dart';
import 'product_card.dart';

class ProductGrid extends StatefulWidget {
  final List<ProductModel> products;
  final ValueChanged<ProductModel> onProductTap;
  final VoidCallback onLoadMore;
  final bool isLoadingMore;
  final bool hasMore;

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

class _ProductGridState extends State<ProductGrid> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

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
    final crossAxisCount =
        MediaQuery.sizeOf(context).width >= 600 ? 3 : 2;

    return GridView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: widget.products.length +
          (widget.isLoadingMore ? 1 : 0),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.68,
      ),
      itemBuilder: (context, index) {
        if (index >= widget.products.length) {
          return const Center(
            child: CircularProgressIndicator(),
          );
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
