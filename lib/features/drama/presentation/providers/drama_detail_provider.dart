import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../shared/models/drama_model.dart';
import '../../../../shared/models/season_model.dart';
import '../../../../shared/models/episode_model.dart';
import '../../../../shared/providers/dio_provider.dart';
import '../../../home/data/datasources/drama_remote_datasource.dart';
import '../../../home/data/repositories/drama_repository.dart';
import '../../data/datasources/season_remote_datasource.dart';
import '../../data/repositories/season_repository.dart';

/// Season data source provider
final seasonDataSourceProvider = Provider<SeasonRemoteDataSource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return SeasonRemoteDataSource(dioClient);
});

/// Season repository provider
final seasonRepositoryProvider = Provider<SeasonRepository>((ref) {
  final dataSource = ref.watch(seasonDataSourceProvider);
  return SeasonRepository(dataSource);
});

/// Drama detail provider (by ID)
final dramaDetailProvider = FutureProvider.family<DramaModel, String>((
  ref,
  dramaId,
) async {
  final dramaDataSource = ref.watch(
    Provider((ref) {
      final dioClient = ref.watch(dioClientProvider);
      return DramaRemoteDataSource(dioClient);
    }),
  );
  final repository = DramaRepository(dramaDataSource);

  final result = await repository.getDramaDetail(dramaId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (drama) => drama,
  );
});

/// Seasons provider (by drama ID)
final seasonsProvider = FutureProvider.family<List<SeasonModel>, String>((
  ref,
  dramaId,
) async {
  final repository = ref.watch(seasonRepositoryProvider);
  final result = await repository.getSeasons(dramaId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (seasons) => seasons,
  );
});

/// Episodes provider (by season ID)
final episodesProvider = FutureProvider.family<List<EpisodeModel>, String>((
  ref,
  seasonId,
) async {
  final repository = ref.watch(seasonRepositoryProvider);
  final result = await repository.getEpisodes(seasonId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (episodes) => episodes,
  );
});

/// Selected season index
final selectedSeasonIndexProvider = StateProvider.family<int, String>(
  (ref, dramaId) => 0,
);

/// Episode detail provider
final episodeDetailProvider = FutureProvider.family<EpisodeModel, String>((
  ref,
  episodeId,
) async {
  final repository = ref.watch(seasonRepositoryProvider);
  final result = await repository.getEpisodeDetail(episodeId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (episode) => episode,
  );
});
