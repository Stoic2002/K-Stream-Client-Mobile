import 'package:equatable/equatable.dart';
import 'episode_model.dart';

/// Watch history entity
class HistoryEntity extends Equatable {
  final String id;
  final String userId;
  final String episodeId;
  final int watchedDuration; // in seconds
  final DateTime lastWatched;
  final EpisodeEntity? episode;

  const HistoryEntity({
    required this.id,
    required this.userId,
    required this.episodeId,
    required this.watchedDuration,
    required this.lastWatched,
    this.episode,
  });

  /// Calculate watch progress percentage
  double progressPercent(int totalDuration) {
    if (totalDuration == 0) return 0;
    return (watchedDuration / totalDuration).clamp(0.0, 1.0);
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    episodeId,
    watchedDuration,
    lastWatched,
    episode,
  ];
}

/// History model for JSON serialization
class HistoryModel extends HistoryEntity {
  const HistoryModel({
    required super.id,
    required super.userId,
    required super.episodeId,
    required super.watchedDuration,
    required super.lastWatched,
    super.episode,
  });

  factory HistoryModel.fromJson(Map<String, dynamic> json) {
    return HistoryModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      episodeId: json['episode_id'] as String,
      watchedDuration: json['progress_seconds'] as int? ?? 0,
      lastWatched: DateTime.parse(json['last_watched_at'] as String),
      episode: json['episode'] != null
          ? EpisodeModel.fromJson(json['episode'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'episode_id': episodeId,
      'progress_seconds': watchedDuration,
      'last_watched_at': lastWatched.toIso8601String(),
    };
  }
}
