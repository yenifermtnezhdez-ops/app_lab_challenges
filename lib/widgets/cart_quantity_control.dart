import 'package:flutter/material.dart';

/// Displays the current cart quantity with increase and decrease controls.
class CartQuantityControl extends StatelessWidget {
  /// Creates quantity controls with the current value and action callbacks.
  const CartQuantityControl({
    super.key,
    required this.quantity,
    required this.onDecrease,
    required this.onIncrease,
  });

  /// Current quantity of the product.
  final int quantity;

  /// Callback invoked when the quantity is decreased.
  final VoidCallback onDecrease;

  /// Callback invoked when the quantity is increased.
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QuantityButton(
            icon: Icons.remove_rounded,
            tooltip: 'Disminuir cantidad',
            onPressed: onDecrease,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '$quantity',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          _QuantityButton(
            icon: Icons.add_rounded,
            tooltip: 'Aumentar cantidad',
            onPressed: onIncrease,
          ),
        ],
      ),
    );
  }
}

/// Builds a reusable icon button for changing product quantities.
class _QuantityButton extends StatelessWidget {
  /// Creates a quantity button with an icon, tooltip, and callback.
  const _QuantityButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      icon: Icon(icon, size: 19),
      style: IconButton.styleFrom(
        foregroundColor: theme.colorScheme.primary,
        shape: const CircleBorder(),
      ),
    );
  }
}
