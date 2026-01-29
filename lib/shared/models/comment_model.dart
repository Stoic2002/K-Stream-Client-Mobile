import 'package:equatable/equatable.dart';
import 'user_model.dart';

/// Comment entity
class CommentEntity extends Equatable {
  final String id;
  final String episodeId;
  final String userId;
  final String content;
  final DateTime createdAt;
  final UserEntity? user;

  const CommentEntity({
    required this.id,
    required this.episodeId,
    required this.userId,
    required this.content,
    required this.createdAt,
    this.user,
  });

  @override
  List<Object?> get props => [id, episodeId, userId, content, createdAt, user];
}

/// Comment model for JSON serialization
class CommentModel extends CommentEntity {
  const CommentModel({
    required super.id,
    required super.episodeId,
    required super.userId,
    required super.content,
    required super.createdAt,
    super.user,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['id'] as String,
      episodeId: json['episode_id'] as String,
      userId: json['user_id'] as String,
      content: json['comment_text'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
      user: json['user'] != null
          ? UserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'episode_id': episodeId,
      'user_id': userId,
      'comment_text': content,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
