import 'package:flutter/foundation.dart';
import 'package:project/entity/product.dart';

class CartItem {
  final Product product;
  int quantity;
  String? note;

  CartItem({required this.product, this.quantity = 1, this.note});
}

class CartProvider with ChangeNotifier {
  final Map<int, CartItem> _items = {};

  Map<int, CartItem> get items => _items;

  double get totalAmount {
    var total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.product.price * cartItem.quantity;
    });
    return total;
  }

  int get itemCount => _items.length;

  void addItem(Product product, {String? note}) {
    if (product.productID == null) return;
    
    if (_items.containsKey(product.productID)) {
      _items.update(
        product.productID!,
        (existing) => CartItem(
          product: existing.product,
          quantity: existing.quantity + 1,
          note: note ?? existing.note,
        ),
      );
    } else {
      _items.putIfAbsent(
        product.productID!,
        () => CartItem(product: product, note: note),
      );
    }
    notifyListeners();
  }

  void removeSingleItem(int productId) {
    if (!_items.containsKey(productId)) return;
    if (_items[productId]!.quantity > 1) {
      _items.update(productId, (existing) => CartItem(
        product: existing.product,
        quantity: existing.quantity - 1,
        note: existing.note,
      ));
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  void removeItem(int productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
