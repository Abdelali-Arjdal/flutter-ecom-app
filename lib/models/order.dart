import 'cart_item_model.dart';

class Order {
  final String id; // Firestore document ID
  final String userId;
  final List<CartItemModel> products;
  final double total;
  final String status; // e.g., "pending", "completed"
  final DateTime? createdAt;

  Order({
    required this.id,
    required this.userId,
    required this.products,
    required this.total,
    required this.status,
    this.createdAt,
  });

  /// Convert Order to Map (for saving to Firestore)
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'products': products.map((item) => item.toMap()).toList(),
      'total': total,
      'status': status,
      'createdAt': createdAt != null ? createdAt!.toIso8601String() : null,
    };
  }

  /// Create Order from Firestore Map
  factory Order.fromMap(Map<String, dynamic> map, String id) {
    return Order(
      id: id,
      userId: map['userId'] as String,
      products: (map['products'] as List<dynamic>)
          .map((item) => CartItemModel.fromMap(item as Map<String, dynamic>))
          .toList(),
      total: (map['total'] as num).toDouble(),
      status: map['status'] as String? ?? 'pending',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : null,
    );
  }
}
