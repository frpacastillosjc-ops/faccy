class Order {
  final int? id;
  final String orderDate;
  final int userId;
  final String username;
  final double totalAmount;

  Order({
    this.id,
    required this.orderDate,
    required this.userId,
    this.username = '',
    this.totalAmount = 0.0,
  });

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'],
      orderDate: map['order_date'],
      userId: map['user_id'] ?? 0,
      username: map['username'] ?? '',
      totalAmount: (map['total_amount'] ?? 0).toDouble(),
    );
  }
}

class OrderItem {
  final int? id;
  final int orderId;
  final int productId;
  final String productName;
  final int quantity;
  final double price;

  OrderItem({
    this.id,
    required this.orderId,
    required this.productId,
    this.productName = '',
    required this.quantity,
    required this.price,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      id: map['id'],
      orderId: map['order_id'],
      productId: map['product_id'],
      productName: map['product_name'] ?? '',
      quantity: map['quantity'] ?? 0,
      price: (map['price'] ?? 0).toDouble(),
    );
  }
}
