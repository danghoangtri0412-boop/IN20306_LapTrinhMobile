class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String role;
  final String status;
  final String createdAt;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.role = 'User',
    this.status = 'Active',
    required this.createdAt,
  });

  factory UserModel.fromMap(String id, Map<dynamic, dynamic> data) {
    return UserModel(
      id: id,
      fullName: data['fullName'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      role: data['role'] ?? 'User',
      status: data['status'] ?? 'Active',
      createdAt: data['createdAt'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'role': role,
      'status': status,
      'createdAt': createdAt,
    };
  }
}
