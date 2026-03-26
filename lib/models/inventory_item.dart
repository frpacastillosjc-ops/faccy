class InventoryItem {
  final int? id;
  final String itemName;
  final String category;
  final int stock;
  final int reorderLevel;
  final String location;
  final String? lastUpdated;
  final String? createdAt;

  InventoryItem({
    this.id,
    required this.itemName,
    required this.category,
    this.stock = 0,
    this.reorderLevel = 10,
    this.location = '',
    this.lastUpdated,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'item_name': itemName,
      'category': category,
      'stock': stock,
      'reorder_level': reorderLevel,
      'location': location,
      'last_updated': lastUpdated,
      'created_at': createdAt,
    };
  }

  factory InventoryItem.fromMap(Map<String, dynamic> map) {
    return InventoryItem(
      id: map['id'],
      itemName: map['item_name'],
      category: map['category'] ?? '',
      stock: map['stock'] ?? 0,
      reorderLevel: map['reorder_level'] ?? 10,
      location: map['location'] ?? '',
      lastUpdated: map['last_updated'],
      createdAt: map['created_at'],
    );
  }

  bool get isLowStock => stock < reorderLevel;
  bool get isOutOfStock => stock == 0;
}
