/// User model representing a registered user in the sports hub
class User {
  final String id;
  final String name;
  final String email;
  final String mobileNumber;
  final String? dateOfBirth;
  final String role;
  final String gender;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.mobileNumber,
    this.dateOfBirth,
    this.role = 'user',
    this.gender = 'other',
  });

  /// Create User from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    print('User.fromJson called with: $json');
    final user = User(
      id: json['id']?.toString() ?? json['user_id']?.toString() ?? '',
      name: json['name'] ?? json['username'] ?? '',
      email: json['email'] ?? '',
      mobileNumber: json['mobile_number'] ?? json['mobileNumber'] ?? '',
      dateOfBirth: json['date_of_birth']?.toString(),
      role: json['role'] ?? 'user',
      gender: json['gender'] ?? 'other',
    );
    print('User created: ${user.name}, role: ${user.role}, gender: ${user.gender}');
    return user;
  }

  /// Convert User to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'mobile_number': mobileNumber,
      'date_of_birth': dateOfBirth,
      'role': role,
      'gender': gender,
    };
  }

  /// Create a copy of User with updated fields
  User copyWith({
    String? id,
    String? name,
    String? email,
    String? mobileNumber,
    String? dateOfBirth,
    String? role,
    String? gender,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      role: role ?? this.role,
      gender: gender ?? this.gender,
    );
  }
}
