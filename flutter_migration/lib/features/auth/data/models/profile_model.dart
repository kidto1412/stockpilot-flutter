import '../../domain/entities/auth_user_entity.dart';

class ProfileModel {
  const ProfileModel({
    required this.id,
    required this.username,
    required this.role,
  });

  final String id;
  final String username;
  final String role;

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: (json['id'] ?? '').toString(),
      username: json['username'] as String? ?? '',
      role: (json['role'] as String? ?? '').toUpperCase(),
    );
  }

  AuthUserEntity toEntity() {
    return AuthUserEntity(id: id, username: username, role: role);
  }
}
