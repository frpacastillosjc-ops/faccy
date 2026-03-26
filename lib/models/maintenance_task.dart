class MaintenanceTask {
  final int? id;
  final String title;
  final String description;
  final String status;
  final String? dueDate;
  final int? createdBy;
  final String? createdAt;

  MaintenanceTask({
    this.id,
    required this.title,
    this.description = '',
    this.status = 'pending',
    this.dueDate,
    this.createdBy,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status,
      'due_date': dueDate,
      'created_by': createdBy,
      'created_at': createdAt,
    };
  }

  factory MaintenanceTask.fromMap(Map<String, dynamic> map) {
    return MaintenanceTask(
      id: map['id'],
      title: map['title'],
      description: map['description'] ?? '',
      status: map['status'] ?? 'pending',
      dueDate: map['due_date'],
      createdBy: map['created_by'],
      createdAt: map['created_at'],
    );
  }
}
