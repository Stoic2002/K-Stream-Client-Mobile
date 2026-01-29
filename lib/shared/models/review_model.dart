import 'package:equatable/equatable.dart';
import 'user_model.dart';

/// Review entity
class ReviewEntity extends Equatable {
  final String id;
  final String dramaId;
  final String userId;
  final int rating;
  final String reviewText;
  final DateTime createdAt;
  final UserEntity? user;

  const ReviewEntity({
    required this.id,
    required this.dramaId,
    required this.userId,
    required this.rating,
    required this.reviewText,
    required this.createdAt,
    this.user,
  });

  @override
  List<Object?> get props => [
    id,
    dramaId,
    userId,
    rating,
    reviewText,
    createdAt,
    user,
  ];
}

/// Review model for JSON serialization
class ReviewModel extends ReviewEntity {
  const ReviewModel({
    required super.id,
    required super.dramaId,
    required super.userId,
    required super.rating,
    required super.reviewText,
    required super.createdAt,
    super.user,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] as String,
      dramaId: json['drama_id'] as String,
      userId: json['user_id'] as String,
      rating: json['rating'] as int,
      reviewText: json['review_text'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
      user: json['user'] != null
          ? UserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'drama_id': dramaId,
      'user_id': userId,
      'rating': rating,
      'review_text': reviewText,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
