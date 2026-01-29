import 'package:equatable/equatable.dart';

/// Season entity
class SeasonEntity extends Equatable {
  final String id;
  final String dramaId;
  final int seasonNumber;
  final String title;
  final String? synopsis;
  final String? posterUrl;
  final DateTime? releaseDate;

  const SeasonEntity({
    required this.id,
    required this.dramaId,
    required this.seasonNumber,
    required this.title,
    this.synopsis,
    this.posterUrl,
    this.releaseDate,
  });

  @override
  List<Object?> get props => [
    id,
    dramaId,
    seasonNumber,
    title,
    synopsis,
    posterUrl,
    releaseDate,
  ];
}

/// Season model for JSON serialization
class SeasonModel extends SeasonEntity {
  const SeasonModel({
    required super.id,
    required super.dramaId,
    required super.seasonNumber,
    required super.title,
    super.synopsis,
    super.posterUrl,
    super.releaseDate,
  });

  factory SeasonModel.fromJson(Map<String, dynamic> json) {
    return SeasonModel(
      id: json['id'] as String,
      dramaId: json['drama_id'] as String,
      seasonNumber: json['season_number'] as int,
      title: json['title'] as String? ?? '',
      synopsis: json['synopsis'] as String?,
      posterUrl: json['poster_url'] as String?,
      releaseDate: json['release_date'] != null
          ? DateTime.tryParse(json['release_date'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'drama_id': dramaId,
      'season_number': seasonNumber,
      'title': title,
      'synopsis': synopsis,
      'poster_url': posterUrl,
      'release_date': releaseDate?.toIso8601String(),
    };
  }
}
