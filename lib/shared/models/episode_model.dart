import 'package:equatable/equatable.dart';

/// Episode entity
class EpisodeEntity extends Equatable {
  final String id;
  final String seasonId;
  final int episodeNumber;
  final String title;
  final String videoUrl; // iframe URL
  final int duration; // in seconds
  final String? thumbnailUrl;
  final int viewCount;
  final String? sourceUrl;

  const EpisodeEntity({
    required this.id,
    required this.seasonId,
    required this.episodeNumber,
    required this.title,
    required this.videoUrl,
    required this.duration,
    this.thumbnailUrl,
    required this.viewCount,
    this.sourceUrl,
  });

  /// Get formatted duration (e.g., "45:00")
  String get formattedDuration {
    final hours = duration ~/ 3600;
    final minutes = (duration % 3600) ~/ 60;
    final seconds = duration % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  List<Object?> get props => [
    id,
    seasonId,
    episodeNumber,
    title,
    videoUrl,
    duration,
    thumbnailUrl,
    viewCount,
    sourceUrl,
  ];
}

/// Episode model for JSON serialization
class EpisodeModel extends EpisodeEntity {
  const EpisodeModel({
    required super.id,
    required super.seasonId,
    required super.episodeNumber,
    required super.title,
    required super.videoUrl,
    required super.duration,
    super.thumbnailUrl,
    required super.viewCount,
    super.sourceUrl,
  });

  factory EpisodeModel.fromJson(Map<String, dynamic> json) {
    return EpisodeModel(
      id: json['id'] as String,
      seasonId: json['season_id'] as String,
      episodeNumber: json['episode_number'] as int,
      title: json['title'] as String? ?? '',
      videoUrl: json['video_url'] as String? ?? '',
      duration: json['duration'] as int? ?? 0,
      thumbnailUrl: json['thumbnail_url'] as String?,
      viewCount: json['view_count'] as int? ?? 0,
      sourceUrl: json['source_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'season_id': seasonId,
      'episode_number': episodeNumber,
      'title': title,
      'video_url': videoUrl,
      'duration': duration,
      'thumbnail_url': thumbnailUrl,
      'view_count': viewCount,
      'source_url': sourceUrl,
    };
  }
}
