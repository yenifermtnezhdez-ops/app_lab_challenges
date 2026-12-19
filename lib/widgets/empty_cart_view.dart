import 'package:flutter/material.dart';

/// Displays an empty cart message and a button to continue shopping.
class EmptyCartView extends StatelessWidget {
  /// Creates an empty cart view with a shopping callback.
  const EmptyCartView({super.key, required this.onContinueShopping});

  /// Callback invoked when the user chooses to continue shopping.
  final VoidCallback onContinueShopping;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                color: theme.colorScheme.secondary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.shopping_bag_outlined,
                size: 52,
                color: theme.colorScheme.onSecondary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Tu carrito está vacío',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Agrega productos para verlos aquí.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onContinueShopping,
              child: const Text('Seguir comprando'),
            ),
          ],
        ),
      ),
    );
  }
}
