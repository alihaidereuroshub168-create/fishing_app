class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.restaurantName,
    required this.address,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      name: json['name'] as String,
      email: json['email'] as String,
      restaurantName: json['restaurantName'] as String,
      address: json['address'] as String,
      role: json['role'] as String,
    );
  }

  final String id;
  final String name;
  final String email;
  final String restaurantName;
  final String address;
  final String role; // cliente / vendedor
}
