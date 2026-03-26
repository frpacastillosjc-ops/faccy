class ReceivingRecord {
  final int? id;
  final String documentNo;
  final String dateReceived;
  final String receivedFrom;
  final String facilityTo;
  final int totalItems;
  final double totalCost;
  final double totalPrice;
  final String status;
  final String? createdAt;

  ReceivingRecord({
    this.id,
    required this.documentNo,
    required this.dateReceived,
    required this.receivedFrom,
    required this.facilityTo,
    this.totalItems = 0,
    this.totalCost = 0.0,
    this.totalPrice = 0.0,
    this.status = 'Created',
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'document_no': documentNo,
      'date_received': dateReceived,
      'received_from': receivedFrom,
      'facility_to': facilityTo,
      'total_items': totalItems,
      'total_cost': totalCost,
      'total_price': totalPrice,
      'status': status,
      'created_at': createdAt,
    };
  }

  factory ReceivingRecord.fromMap(Map<String, dynamic> map) {
    return ReceivingRecord(
      id: map['id'],
      documentNo: map['document_no'] ?? '',
      dateReceived: map['date_received'] ?? '',
      receivedFrom: map['received_from'] ?? '',
      facilityTo: map['facility_to'] ?? '',
      totalItems: map['total_items'] ?? 0,
      totalCost: (map['total_cost'] ?? 0).toDouble(),
      totalPrice: (map['total_price'] ?? 0).toDouble(),
      status: map['status'] ?? 'Created',
      createdAt: map['created_at'],
    );
  }
}
