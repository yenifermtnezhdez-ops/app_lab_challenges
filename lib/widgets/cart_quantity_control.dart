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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _QuantityButton(
          icon: Icons.remove,
          tooltip: 'Disminuir cantidad',
          onPressed: onDecrease,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            '$quantity',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        _QuantityButton(
          icon: Icons.add,
          tooltip: 'Aumentar cantidad',
          onPressed: onIncrease,
        ),
      ],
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
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      icon: Icon(icon, size: 18),
      style: IconButton.styleFrom(
        side: BorderSide(color: Colors.grey.shade300),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
