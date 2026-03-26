class Supplier {
  final int? id;
  final String name;
  final String contact;
  final String address;
  final String? createdAt;

  Supplier({
    this.id,
    required this.name,
    this.contact = '',
    this.address = '',
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'contact': contact,
      'address': address,
      'created_at': createdAt,
    };
  }

  factory Supplier.fromMap(Map<String, dynamic> map) {
    return Supplier(
      id: map['id'],
      name: map['name'],
      contact: map['contact'] ?? '',
      address: map['address'] ?? '',
      createdAt: map['created_at'],
    );
  }
}
