class AppUser {
  final String id;
  final String name;
  final String email;
  final String role; // 'customer' or 'admin'
  final String phone;
  final String address;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'customer',
    this.phone = '',
    this.address = '',
  });

  bool get isAdmin => role == 'admin';

  // Factory pattern: makes an object from the data in Firestore
  factory AppUser.fromMap(String id, Map<String, dynamic> map) {
    return AppUser(
      id: id,
      // ?? is used if a field is missing in Firestore
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'customer',
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'phone': phone,
      'address': address,
    };
  }
}
