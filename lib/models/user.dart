class User {
  final int id;
  final String name;
  final String phone;
  final DateTime? createdAt;

  User({
    required this.id,
    required this.name,
    required this.phone,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    // API often wraps data in a 'data' key or returns it directly
    final data = json.containsKey('data') ? json['data'] : json;
    return User(
      id: data['id'],
      name: data['name'],
      phone: data['phone'] ?? '',
      createdAt: data['created_at'] != null ? DateTime.parse(data['created_at']) : null,
    );
  }
}
