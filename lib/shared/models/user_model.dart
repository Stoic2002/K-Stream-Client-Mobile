import 'package:equatable/equatable.dart';

/// User entity matching backend model
class UserEntity extends Equatable {
  final String id;
  final String email;
  final String name;
  final String role;
  final String? avatarUrl;
  final bool? isBanned;

  const UserEntity({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.avatarUrl,
    this.isBanned,
  });

  bool get isAdmin => role == 'admin';
  bool get isUser => role == 'user';

  @override
  List<Object?> get props => [id, email, name, role, avatarUrl, isBanned];
}

/// User model for JSON serialization
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.email,
    required super.name,
    required super.role,
    super.avatarUrl,
    super.isBanned,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      role: json['role'] as String,
      avatarUrl: json['avatar_url'] as String?,
      isBanned: json['is_banned'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role,
      'avatar_url': avatarUrl,
      'is_banned': isBanned,
    };
  }

  UserEntity toEntity() => this;

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      email: entity.email,
      name: entity.name,
      role: entity.role,
      avatarUrl: entity.avatarUrl,
      isBanned: entity.isBanned,
    );
  }
}
