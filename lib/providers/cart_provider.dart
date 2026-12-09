import 'package:flutter/foundation.dart';

import '../models/cart_item_model.dart';
import '../models/product_model.dart';

/// Manages shopping cart items and notifies listeners when the cart changes.
class CartProvider extends ChangeNotifier {
  final List<CartItemModel> _items = [];

  /// Returns an unmodifiable list of the current cart items.
  List<CartItemModel> get items => List.unmodifiable(_items);

  /// Returns the total number of product units in the cart.
  int get itemCount {
    return _items.fold(0, (total, item) => total + item.quantity);
  }

  /// Returns the number of different products in the cart.
  int get uniqueItemCount => _items.length;

  /// Calculates the total price of all items in the cart.
  double get total {
    return _items.fold(0.0, (sum, item) => sum + item.subtotal);
  }

  /// Indicates whether the cart contains no products.
  bool get isEmpty => _items.isEmpty;

  /// Adds a product to the cart or increases its quantity if it already exists.
  void addProduct(ProductModel product) {
    final index = _items.indexWhere((item) => item.product.id == product.id);

    if (index >= 0) {
      final currentItem = _items[index];

      _items[index] = currentItem.copyWith(quantity: currentItem.quantity + 1);
    } else {
      _items.add(CartItemModel(product: product));
    }

    notifyListeners();
  }

  /// Increases the quantity of a product identified by its ID.
  void increaseQuantity(int productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);

    if (index == -1) return;

    final currentItem = _items[index];

    _items[index] = currentItem.copyWith(quantity: currentItem.quantity + 1);

    notifyListeners();
  }

  /// Decreases a product's quantity or removes it when its quantity reaches one.
  void decreaseQuantity(int productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);

    if (index == -1) return;

    final currentItem = _items[index];

    if (currentItem.quantity <= 1) {
      _items.removeAt(index);
    } else {
      _items[index] = currentItem.copyWith(quantity: currentItem.quantity - 1);
    }

    notifyListeners();
  }

  /// Removes a product from the cart using its ID.
  void removeProduct(int productId) {
    _items.removeWhere((item) => item.product.id == productId);

    notifyListeners();
  }

  /// Removes all products from the cart.
  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
