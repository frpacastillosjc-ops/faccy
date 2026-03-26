class Product {
  final int? id;
  final String productName;
  final String category;
  final String description;
  final int quantity;
  final double price;
  final String? createdAt;

  Product({
    this.id,
    required this.productName,
    required this.category,
    this.description = '',
    this.quantity = 0,
    this.price = 0.0,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_name': productName,
      'category': category,
      'description': description,
      'quantity': quantity,
      'price': price,
      'created_at': createdAt,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      productName: map['product_name'],
      category: map['category'] ?? '',
      description: map['description'] ?? '',
      quantity: map['quantity'] ?? 0,
      price: (map['price'] ?? 0).toDouble(),
      createdAt: map['created_at'],
    );
  }
}
