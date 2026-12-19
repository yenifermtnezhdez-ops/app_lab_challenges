import 'package:flutter/material.dart';

/// Shows the result of a local-only, simulated checkout.
class OrderConfirmationScreen extends StatelessWidget {
  /// Number of product units in the simulated order.
  final int itemCount;

  /// Total value captured before the cart is cleared.
  final double total;

  /// Callback that returns the user to the product catalog.
  final VoidCallback onContinueShopping;

  /// Creates a simulated-order confirmation screen.
  const OrderConfirmationScreen({
    super.key,
    required this.itemCount,
    required this.total,
    required this.onContinueShopping,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Confirmación de compra')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 28),
              Center(
                child: CircleAvatar(
                  radius: 46,
                  backgroundColor: theme.colorScheme.secondary,
                  child: Icon(
                    Icons.local_shipping_outlined,
                    size: 48,
                    color: theme.colorScheme.onSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Compra simulada',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '¡Tu pedido va en camino!',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Esta es una demostración: no se realizó ningún pago ni se '
                'generó un envío real.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 28),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      _OrderDetailRow(label: 'Productos', value: '$itemCount'),
                      const SizedBox(height: 12),
                      Divider(color: theme.colorScheme.outlineVariant),
                      const SizedBox(height: 8),
                      _OrderDetailRow(
                        label: 'Total simulado',
                        value: '\$${total.toStringAsFixed(2)}',
                        emphasized: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onContinueShopping,
                icon: const Icon(Icons.storefront_outlined),
                label: const Text('Seguir explorando'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderDetailRow extends StatelessWidget {
  const _OrderDetailRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style =
        (emphasized ? theme.textTheme.titleMedium : theme.textTheme.bodyLarge)
            ?.copyWith(
              color: emphasized ? theme.colorScheme.primary : null,
              fontWeight: emphasized ? FontWeight.w800 : FontWeight.w500,
            );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}
