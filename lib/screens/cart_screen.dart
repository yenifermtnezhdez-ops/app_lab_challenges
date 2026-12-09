import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../widgets/cart_item_card.dart';
import '../widgets/cart_summary.dart';
import '../widgets/empty_cart_view.dart';

/// Displays the shopping cart and allows users to manage its products.
class CartScreen extends StatelessWidget {
  /// Creates the shopping cart screen.
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mi carrito',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              if (cart.isEmpty) {
                return const SizedBox.shrink();
              }

              return IconButton(
                tooltip: 'Vaciar carrito',
                icon: const Icon(Icons.delete_sweep_outlined),
                onPressed: () => _confirmClearCart(context),
              );
            },
          ),
        ],
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, child) {
          if (cart.isEmpty) {
            return EmptyCartView(
              onContinueShopping: () => Navigator.pop(context),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${cart.itemCount} productos en tu carrito',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: cart.items.length,
                  separatorBuilder: (context, index) {
                    return const SizedBox(height: 12);
                  },
                  itemBuilder: (context, index) {
                    final item = cart.items[index];
                    final product = item.product;

                    return CartItemCard(
                      title: product.title,
                      thumbnail: product.thumbnail,
                      price: product.price,
                      quantity: item.quantity,
                      onDecrease: () {
                        cart.decreaseQuantity(product.id);
                      },
                      onIncrease: () {
                        cart.increaseQuantity(product.id);
                      },
                      onRemove: () {
                        cart.removeProduct(product.id);
                      },
                    );
                  },
                ),
              ),
              CartSummary(
                total: cart.total,
                onContinuePurchase: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'El proceso de compra estará disponible próximamente.',
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmClearCart(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Vaciar carrito'),
          content: const Text(
            '¿Estás seguro de que deseas eliminar todos los productos?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                context.read<CartProvider>().clearCart();
                Navigator.pop(dialogContext);
              },
              child: const Text('Vaciar'),
            ),
          ],
        );
      },
    );
  }
}
