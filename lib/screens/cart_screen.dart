import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../widgets/cart_item_card.dart';
import '../widgets/cart_summary.dart';
import '../widgets/empty_cart_view.dart';
import '../widgets/theme_mode_button.dart';
import 'order_confirmation_screen.dart';

/// Displays the shopping cart and allows users to manage its products.
class CartScreen extends StatelessWidget {
  /// Callback used to return to the catalog when this screen is a tab.
  final VoidCallback? onContinueShopping;

  /// Creates the shopping cart screen.
  const CartScreen({super.key, this.onContinueShopping});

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
          const ThemeModeButton(),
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
              onContinueShopping:
                  onContinueShopping ?? () => Navigator.pop(context),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.secondary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.shopping_bag_outlined,
                        color: theme.colorScheme.onSecondary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${cart.itemCount} ${cart.itemCount == 1 ? 'producto' : 'productos'} en tu carrito',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.onSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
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
                onContinuePurchase: () => _simulatePurchase(context, cart),
              ),
            ],
          );
        },
      ),
    );
  }

  void _simulatePurchase(BuildContext context, CartProvider cart) {
    if (cart.isEmpty) return;

    final itemCount = cart.itemCount;
    final total = cart.total;
    cart.clearCart();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => OrderConfirmationScreen(
          itemCount: itemCount,
          total: total,
          onContinueShopping: () {
            Navigator.of(context).pop();
            onContinueShopping?.call();
          },
        ),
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
