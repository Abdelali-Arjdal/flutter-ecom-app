import 'package:flutter/foundation.dart';
import '../models/cart_item_model.dart';
import '../models/product.dart';

class CartController extends ChangeNotifier {
  final Map<String, CartItemModel> _items = {};

  Map<String, CartItemModel> get items => Map.unmodifiable(_items);

  List<CartItemModel> get itemsList => _items.values.toList();

  int get itemsCount {
    return _items.values.fold(0, (sum, item) => sum + item.quantity);
  }

  int get uniqueItemsCount => _items.length;

  double get total {
    return _items.values.fold(0.0, (sum, item) => sum + (item.price * item.quantity));
  }

  bool get isEmpty => _items.isEmpty;

  void addToCart(Product product) {
    if (_items.containsKey(product.id)) {
      final existingItem = _items[product.id]!;
      _items[product.id] = existingItem.copyWith(
        quantity: existingItem.quantity + 1,
      );
    } else {
      _items[product.id] = CartItemModel(
        productId: product.id,
        name: product.name,
        price: product.price,
        imageUrl: product.imageUrl,
        quantity: 1,
      );
    }
    notifyListeners();
  }

  void removeFromCart(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void increaseQty(String productId) {
    if (_items.containsKey(productId)) {
      final existingItem = _items[productId]!;
      _items[productId] = existingItem.copyWith(
        quantity: existingItem.quantity + 1,
      );
      notifyListeners();
    }
  }

  void decreaseQty(String productId) {
    if (_items.containsKey(productId)) {
      final existingItem = _items[productId]!;
      if (existingItem.quantity > 1) {
        _items[productId] = existingItem.copyWith(
          quantity: existingItem.quantity - 1,
        );
      } else {
        _items.remove(productId);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}

