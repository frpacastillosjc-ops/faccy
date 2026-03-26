class MaintenanceReport {
  final int? id;
  final String username;
  final String issue;
  final String location;
  final String status;
  final String? createdAt;

  MaintenanceReport({
    this.id,
    required this.username,
    required this.issue,
    required this.location,
    this.status = 'pending',
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'issue': issue,
      'location': location,
      'status': status,
      'created_at': createdAt,
    };
  }

  factory MaintenanceReport.fromMap(Map<String, dynamic> map) {
    return MaintenanceReport(
      id: map['id'],
      username: map['username'],
      issue: map['issue'],
      location: map['location'],
      status: map['status'] ?? 'pending',
      createdAt: map['created_at'],
    );
  }
}
