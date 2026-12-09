
import 'package:flutter/foundation.dart';

import '../models/cart_item_model.dart';
import '../models/product_model.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItemModel> _items = [];


  List<CartItemModel> get items => List.unmodifiable(_items);

  int get itemCount {
    return _items.fold(
      0,
      (total, item) => total + item.quantity,
    );
  }


  int get uniqueItemCount => _items.length;


  double get total {
    return _items.fold(
      0.0,
      (sum, item) => sum + item.subtotal,
    );
  }


  bool get isEmpty => _items.isEmpty;


  void addProduct(ProductModel product) {
    final index = _items.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (index >= 0) {
      final currentItem = _items[index];

      _items[index] = currentItem.copyWith(
        quantity: currentItem.quantity + 1,
      );
    } else {
      _items.add(
        CartItemModel(product: product),
      );
    }

    notifyListeners();
  }


  void increaseQuantity(int productId) {
    final index = _items.indexWhere(
      (item) => item.product.id == productId,
    );

    if (index == -1) return;

    final currentItem = _items[index];

    _items[index] = currentItem.copyWith(
      quantity: currentItem.quantity + 1,
    );

    notifyListeners();
  }


  void decreaseQuantity(int productId) {
    final index = _items.indexWhere(
      (item) => item.product.id == productId,
    );

    if (index == -1) return;

    final currentItem = _items[index];

    if (currentItem.quantity <= 1) {
      _items.removeAt(index);
    } else {
      _items[index] = currentItem.copyWith(
        quantity: currentItem.quantity - 1,
      );
    }

    notifyListeners();
  }

  void removeProduct(int productId) {
    _items.removeWhere(
      (item) => item.product.id == productId,
    );

    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
