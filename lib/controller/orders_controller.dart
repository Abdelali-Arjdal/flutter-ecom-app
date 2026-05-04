import 'dart:async';
import 'package:flutter/foundation.dart';

import '../models/cart_item_model.dart';
import '../models/order_model.dart';

/// Mock OrdersController - Ready for Firestore integration later
/// 
/// Currently uses in-memory storage for demo purposes.
/// When Firebase is ready, replace with Firestore implementation.
class OrdersController extends ChangeNotifier {
  // Static storage to persist orders across controller instances
  static final List<OrderModel> _allOrders = [];
  String? _userId;
  StreamController<List<OrderModel>>? _ordersController;

  void bindUser(String? userId) {
    if (_userId == userId) return;
    _userId = userId;
    _createStreamController();
    _emitOrders();
    notifyListeners();
  }

  bool get canReadOrders => _userId != null;

  List<OrderModel> _getUserOrders() {
    if (_userId == null) return [];
    
    final userOrders = _allOrders
        .where((order) => order.userId == _userId)
        .toList()
      ..sort((a, b) {
        final aTime = a.createdAt ?? DateTime(1970);
        final bTime = b.createdAt ?? DateTime(1970);
        return bTime.compareTo(aTime);
      });
    
    return userOrders;
  }

  void _createStreamController() {
    _ordersController?.close();
    _ordersController = StreamController<List<OrderModel>>.broadcast();
    // Emit immediately after creating
    _emitOrders();
  }

  void _emitOrders() {
    if (_ordersController != null && !_ordersController!.isClosed) {
      final orders = _getUserOrders();
      _ordersController!.add(orders);
    }
  }

  /// Stream of orders for the current user
  Stream<List<OrderModel>> ordersStream() {
    if (_userId == null) {
      return Stream.value([]);
    }
    
    // Create stream controller if it doesn't exist or is closed
    if (_ordersController == null || _ordersController!.isClosed) {
      _createStreamController();
    }
    
    // Emit current orders immediately to ensure data is available
    _emitOrders();
    
    // Return the stream
    return _ordersController!.stream;
  }

  /// Create an order from cart items
  /// Returns the order ID
  Future<String> placeOrder({
    required List<CartItemModel> cartItems,
    required double total,
    String currency = 'MAD',
  }) async {
    final uid = _userId;
    if (uid == null) {
      throw StateError('User not logged in');
    }
    if (cartItems.isEmpty) {
      throw StateError('Cart is empty');
    }

    final items = cartItems
        .map(
          (e) => OrderItemModel(
            productId: e.productId,
            name: e.name,
            price: e.price,
            imageUrl: e.imageUrl,
            quantity: e.quantity,
          ),
        )
        .toList(growable: false);

    final orderId = 'order_${DateTime.now().millisecondsSinceEpoch}';

    final order = OrderModel(
      id: orderId,
      userId: uid,
      total: total,
      currency: currency,
      createdAt: DateTime.now(),
      status: 'confirmed',
      items: items,
    );

    // Add to static storage
    _allOrders.add(order);
    
    // Emit updated orders immediately (synchronously)
    _emitOrders();
    notifyListeners();

    return orderId;
  }

  @override
  void dispose() {
    _ordersController?.close();
    super.dispose();
  }
}
