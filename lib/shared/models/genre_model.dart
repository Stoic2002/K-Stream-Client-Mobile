import 'package:equatable/equatable.dart';

/// Genre entity
class GenreEntity extends Equatable {
  final String id;
  final String name;
  final String slug;

  const GenreEntity({required this.id, required this.name, required this.slug});

  @override
  List<Object?> get props => [id, name, slug];
}

/// Genre model for JSON serialization
class GenreModel extends GenreEntity {
  const GenreModel({
    required super.id,
    required super.name,
    required super.slug,
  });

  factory GenreModel.fromJson(Map<String, dynamic> json) {
    return GenreModel(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'slug': slug};
  }
}
