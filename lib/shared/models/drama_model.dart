import 'package:equatable/equatable.dart';
import 'genre_model.dart';
import 'actor_model.dart';

/// Drama entity
class DramaEntity extends Equatable {
  final String id;
  final String title;
  final String synopsis;
  final String posterUrl;
  final int year;
  final double? rating;
  final int totalSeasons;
  final String status; // 'ongoing' or 'completed'
  final int viewCount;
  final String? sourceUrl;
  final DateTime? createdAt;
  final List<GenreEntity>? genres;
  final List<DramaActorModel>? actors;

  const DramaEntity({
    required this.id,
    required this.title,
    required this.synopsis,
    required this.posterUrl,
    required this.year,
    this.rating,
    required this.totalSeasons,
    required this.status,
    required this.viewCount,
    this.sourceUrl,
    this.createdAt,
    this.genres,
    this.actors,
  });

  bool get isOngoing => status == 'ongoing';
  bool get isCompleted => status == 'completed';

  @override
  List<Object?> get props => [
    id,
    title,
    synopsis,
    posterUrl,
    year,
    rating,
    totalSeasons,
    status,
    viewCount,
    sourceUrl,
    createdAt,
    genres,
    actors,
  ];
}

/// Drama model for JSON serialization
class DramaModel extends DramaEntity {
  const DramaModel({
    required super.id,
    required super.title,
    required super.synopsis,
    required super.posterUrl,
    required super.year,
    super.rating,
    required super.totalSeasons,
    required super.status,
    required super.viewCount,
    super.sourceUrl,
    super.createdAt,
    super.genres,
    super.actors,
  });

  factory DramaModel.fromJson(Map<String, dynamic> json) {
    return DramaModel(
      id: json['id'] as String,
      title: json['title'] as String,
      synopsis: json['synopsis'] as String? ?? '',
      posterUrl: json['poster_url'] as String? ?? '',
      year: json['year'] as int? ?? 0,
      rating: (json['rating'] as num?)?.toDouble(),
      totalSeasons: json['total_seasons'] as int? ?? 1,
      status: json['status'] as String? ?? 'ongoing',
      viewCount: json['view_count'] as int? ?? 0,
      sourceUrl: json['source_url'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      genres: json['genres'] != null
          ? (json['genres'] as List)
                .map((g) => GenreModel.fromJson(g as Map<String, dynamic>))
                .toList()
          : null,
      actors: json['actors'] != null
          ? (json['actors'] as List)
                .map((a) => DramaActorModel.fromJson(a as Map<String, dynamic>))
                .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'synopsis': synopsis,
      'poster_url': posterUrl,
      'year': year,
      'rating': rating,
      'total_seasons': totalSeasons,
      'status': status,
      'view_count': viewCount,
      'source_url': sourceUrl,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
