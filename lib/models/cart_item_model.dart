import '../models/product_model.dart';

/// Represents a product and its quantity in the shopping cart.
class CartItemModel {
  final ProductModel product;
  final int quantity;

  /// Creates a cart item with a default quantity of one.
  const CartItemModel({required this.product, this.quantity = 1});

  /// Calculates the subtotal using the product price and quantity.
  double get subtotal => product.price * quantity;

  /// Creates a copy with updated values while preserving unchanged fields.
  CartItemModel copyWith({ProductModel? product, int? quantity}) {
    return CartItemModel(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }
}
