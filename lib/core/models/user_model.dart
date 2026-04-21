enum UserRole { donor, fundraiser, admin }

UserRole userRoleFromString(String? r) {
  switch (r) {
    case 'fundraiser':
      return UserRole.fundraiser;
    case 'admin':
      return UserRole.admin;
    default:
      return UserRole.donor;
  }
}

String userRoleLabel(UserRole r) {
  switch (r) {
    case UserRole.fundraiser:
      return 'Fundraiser';
    case UserRole.admin:
      return 'Admin';
    case UserRole.donor:
      return 'Donor';
  }
}

class UserModel {
  final String id;
  final String username;
  final String email;
  final UserRole role;
  final String? profilePicture;
  final DateTime? createdAt;

  const UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    this.profilePicture,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) {
    final id = (j['_id'] ?? j['userId'] ?? j['id'] ?? '').toString();
    return UserModel(
      id: id,
      username: (j['username'] ?? j['name'] ?? '').toString(),
      email: (j['email'] ?? '').toString(),
      role: userRoleFromString(j['role']?.toString()),
      profilePicture: j['profilePicture']?.toString(),
      createdAt: j['createdAt'] != null ? DateTime.tryParse(j['createdAt'].toString()) : null,
    );
  }
}
