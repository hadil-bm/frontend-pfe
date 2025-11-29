class UserModel {
  final String? id;
  final String username;
  final String email;
  final List<String> roles;

  UserModel({
    this.id,
    required this.username,
    required this.email,
    required this.roles,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString(),
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      roles: List<String>.from(json['roles'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'username': username,
      'email': email,
      'roles': roles,
    };
  }

  /// Enhanced role checking that handles both formats: "ROLE_X" and "X"
  bool hasRole(String role) {
    // Check for exact match first
    if (roles.contains(role)) return true;

    // Check with ROLE_ prefix
    if (roles.contains('ROLE_$role')) return true;

    // Check without ROLE_ prefix
    final cleanRole = role.startsWith('ROLE_') ? role.substring(5) : role;
    if (roles.contains(cleanRole)) return true;

    return false;
  }

  bool get isAdmin {
    return hasRole('ADMIN') ||
        hasRole('ROLE_ADMIN') ||
        roles.any((r) => r.toUpperCase().contains('ADMIN'));
  }

  bool get isDemandeur {
    return hasRole('DEMANDEUR') ||
        hasRole('ROLE_DEMANDEUR') ||
        roles.any((r) => r.toUpperCase().contains('DEMANDEUR'));
  }

  bool get isCloudTeam {
    return hasRole('EQUIPECLOUD') ||
        hasRole('ROLE_EQUIPECLOUD') ||
        hasRole('CLOUDTEAM') ||
        hasRole('ROLE_CLOUDTEAM') ||
        roles.any((r) => r.toUpperCase().contains('CLOUD'));
  }

  bool get isSupport {
    return hasRole('EQUIPESUPPORT') ||
        hasRole('ROLE_EQUIPESUPPORT') ||
        hasRole('SUPPORT') ||
        hasRole('ROLE_SUPPORT') ||
        roles.any((r) => r.toUpperCase().contains('SUPPORT'));
  }

  @override
  String toString() {
    return 'UserModel(id: $id, username: $username, email: $email, roles: $roles)';
  }
}