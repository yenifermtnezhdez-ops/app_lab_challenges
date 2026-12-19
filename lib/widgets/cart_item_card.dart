import 'package:flutter/material.dart';

import 'cart_quantity_control.dart';

/// Displays a shopping cart item with its price and quantity controls.
class CartItemCard extends StatelessWidget {
  /// Creates a cart item card with product information and action callbacks.
  const CartItemCard({
    super.key,
    required this.title,
    required this.thumbnail,
    required this.price,
    required this.quantity,
    required this.onDecrease,
    required this.onIncrease,
    required this.onRemove,
  });

  /// Name of the product displayed in the card.
  final String title;

  /// URL of the product thumbnail image.
  final String thumbnail;

  /// Unit price of the product.
  final double price;

  /// Current quantity of the product in the cart.
  final int quantity;

  /// Callback invoked when the product quantity is decreased.
  final VoidCallback onDecrease;

  /// Callback invoked when the product quantity is increased.
  final VoidCallback onIncrease;

  /// Callback invoked when the product is removed from the cart.
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ColoredBox(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: SizedBox(
                      width: 80,
                      height: 80,
                      child: thumbnail.isNotEmpty
                          ? Image.network(
                              thumbnail,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return Icon(
                                  Icons.image_not_supported_outlined,
                                  size: 35,
                                  color: theme.colorScheme.onSurfaceVariant,
                                );
                              },
                            )
                          : Icon(
                              Icons.image_outlined,
                              size: 35,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '\$${price.toStringAsFixed(2)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                CartQuantityControl(
                  quantity: quantity,
                  onDecrease: onDecrease,
                  onIncrease: onIncrease,
                ),
                const Spacer(),
                IconButton(
                  onPressed: onRemove,
                  tooltip: 'Eliminar producto',
                  style: IconButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
