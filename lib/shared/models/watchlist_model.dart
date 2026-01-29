import 'package:equatable/equatable.dart';
import 'drama_model.dart';

/// Watchlist entity
class WatchlistEntity extends Equatable {
  final String id;
  final String userId;
  final String dramaId;
  final DateTime addedAt;
  final DramaEntity? drama;

  const WatchlistEntity({
    required this.id,
    required this.userId,
    required this.dramaId,
    required this.addedAt,
    this.drama,
  });

  @override
  List<Object?> get props => [id, userId, dramaId, addedAt, drama];
}

/// Watchlist model for JSON serialization
class WatchlistModel extends WatchlistEntity {
  const WatchlistModel({
    required super.id,
    required super.userId,
    required super.dramaId,
    required super.addedAt,
    super.drama,
  });

  factory WatchlistModel.fromJson(Map<String, dynamic> json) {
    return WatchlistModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      dramaId: json['drama_id'] as String,
      addedAt: DateTime.parse(json['added_at'] as String),
      drama: json['drama'] != null
          ? DramaModel.fromJson(json['drama'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'drama_id': dramaId,
      'added_at': addedAt.toIso8601String(),
    };
  }
}
