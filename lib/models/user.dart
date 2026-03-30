class User {
  final int? id;
  final String username;
  final String email;
  final String role;
  final String? createdAt;

  User({
    this.id,
    required this.username,
    required this.email,
    this.role = 'user',
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'role': role,
      'created_at': createdAt,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      username: map['username'],
      email: map['email'],
      role: map['role'] ?? 'user',
      createdAt: map['created_at'],
    );
  }

  bool get isAdmin => role == 'admin';
  bool get isStudent => role == 'user';
}
