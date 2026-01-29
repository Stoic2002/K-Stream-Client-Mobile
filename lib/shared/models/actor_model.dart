import 'package:equatable/equatable.dart';

/// Actor entity
class ActorEntity extends Equatable {
  final String id;
  final String name;
  final String? photoUrl;

  const ActorEntity({required this.id, required this.name, this.photoUrl});

  @override
  List<Object?> get props => [id, name, photoUrl];
}

/// Actor model for JSON serialization
class ActorModel extends ActorEntity {
  const ActorModel({required super.id, required super.name, super.photoUrl});

  factory ActorModel.fromJson(Map<String, dynamic> json) {
    return ActorModel(
      id: json['id'] as String,
      name: json['name'] as String,
      photoUrl: json['photo_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'photo_url': photoUrl};
  }
}

/// Drama actor with role (main/support)
class DramaActorModel extends Equatable {
  final ActorModel actor;
  final String role;

  const DramaActorModel({required this.actor, required this.role});

  factory DramaActorModel.fromJson(Map<String, dynamic> json) {
    return DramaActorModel(
      actor: ActorModel.fromJson(json['actor'] as Map<String, dynamic>),
      role: json['role'] as String,
    );
  }

  bool get isMainRole => role == 'main';
  bool get isSupportRole => role == 'support';

  @override
  List<Object?> get props => [actor, role];
}
