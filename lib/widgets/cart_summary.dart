import 'package:flutter/material.dart';

/// Displays the cart subtotal, total, and purchase continuation button.
class CartSummary extends StatelessWidget {
  /// Creates a cart summary with its total and purchase callback.
  const CartSummary({
    super.key,
    required this.total,
    required this.onContinuePurchase,
  });

  /// Current total price of the shopping cart.
  final double total;

  /// Callback invoked when the user continues the purchase process.
  final VoidCallback onContinuePurchase;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(color: theme.dividerColor.withValues(alpha: 0.3)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Subtotal'),
                Text('\$${total.toStringAsFixed(2)}'),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '\$${total.toStringAsFixed(2)}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onContinuePurchase,
              icon: const Icon(Icons.shopping_bag_outlined),
              label: const Text('Continuar compra'),
            ),
          ],
        ),
      ),
    );
  }
}
