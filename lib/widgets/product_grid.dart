import 'package:flutter/material.dart';

import '../models/product_model.dart';
import 'product_card.dart';

/// Builds product-card placeholders while the first catalog page loads.
class ProductGridSkeleton extends StatelessWidget {
  /// Creates a responsive catalog skeleton grid.
  const ProductGridSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = _columnCount(width);
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: _gridAspectRatio(width, textScale),
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => const _ProductCardSkeleton(),
          childCount: columns * 3,
        ),
      ),
    );
  }
}

/// Builds a responsive product grid as a sliver in a scrolling catalog.
class ProductGrid extends StatelessWidget {
  /// Products currently available in the catalog.
  final List<ProductModel> products;

  /// Callback invoked when a product is selected.
  final ValueChanged<ProductModel> onProductTap;

  /// Callback used to add a product to the cart without opening its details.
  final ValueChanged<ProductModel> onAddToCart;

  /// Creates a product grid with selection and quick-add callbacks.
  const ProductGrid({
    super.key,
    required this.products,
    required this.onProductTap,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = _columnCount(width);
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: _gridAspectRatio(width, textScale),
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final product = products[index];

          return ProductCard(
            product: product,
            onTap: () => onProductTap(product),
            onAddToCart: () => onAddToCart(product),
          );
        }, childCount: products.length),
      ),
    );
  }
}

int _columnCount(double width) {
  if (width >= 900) return 4;
  if (width >= 600) return 3;
  return 2;
}

double _gridAspectRatio(double width, double textScale) {
  const horizontalPadding = 32.0;
  const crossAxisSpacing = 12.0;
  const imageAspectRatio = 1.04;
  final availableWidth =
      width.isFinite && width > horizontalPadding + crossAxisSpacing
      ? width
      : 360.0;
  final safeTextScale = textScale.isFinite && textScale > 0 ? textScale : 1.0;
  final columns = _columnCount(availableWidth);
  final cardWidth =
      (availableWidth - horizontalPadding - (columns - 1) * crossAxisSpacing) /
      columns;
  final cardContentHeight = 40 + 72 * safeTextScale;

  final aspectRatio =
      cardWidth / (cardWidth / imageAspectRatio + cardContentHeight);

  return aspectRatio.isFinite && aspectRatio > 0 ? aspectRatio : 0.5;
}

class _ProductCardSkeleton extends StatelessWidget {
  const _ProductCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final skeleton = theme.colorScheme.surfaceContainerHighest;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1.04,
            child: ColoredBox(
              color: skeleton,
              child: Center(
                child: Icon(
                  Icons.image_outlined,
                  size: 38,
                  color: theme.colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.45,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SkeletonBar(width: 62, height: 8, color: skeleton),
                const SizedBox(height: 10),
                _SkeletonBar(
                  width: double.infinity,
                  height: 10,
                  color: skeleton,
                ),
                const SizedBox(height: 6),
                _SkeletonBar(width: 82, height: 10, color: skeleton),
                const SizedBox(height: 10),
                _SkeletonBar(width: 70, height: 14, color: skeleton),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final animationDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 700);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.55, end: 1),
      duration: animationDuration,
      builder: (context, opacity, child) => Opacity(
        opacity: opacity,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}
