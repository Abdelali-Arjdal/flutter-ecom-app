class OrderItemModel {
  final String productId;
  final String name;
  final double price;
  final String imageUrl;
  final int quantity;

  const OrderItemModel({
    required this.productId,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.quantity,
  });

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'name': name,
        'price': price,
        'imageUrl': imageUrl,
        'quantity': quantity,
      };

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      productId: (map['productId'] ?? '') as String,
      name: (map['name'] ?? '') as String,
      price: (map['price'] is int)
          ? (map['price'] as int).toDouble()
          : (map['price'] ?? 0.0) as double,
      imageUrl: (map['imageUrl'] ?? '') as String,
      quantity: (map['quantity'] ?? 0) as int,
    );
  }
}

class OrderModel {
  final String id;
  final String userId;
  final double total;
  final String currency;
  final DateTime? createdAt;
  final String status;
  final List<OrderItemModel> items;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.total,
    required this.currency,
    required this.createdAt,
    required this.status,
    required this.items,
  });
}
