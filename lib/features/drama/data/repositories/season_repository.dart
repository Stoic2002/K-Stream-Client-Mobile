import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../shared/models/season_model.dart';
import '../../../../shared/models/episode_model.dart';
import '../datasources/season_remote_datasource.dart';

/// Season repository for handling season/episode operations
class SeasonRepository {
  final SeasonRemoteDataSource _dataSource;

  SeasonRepository(this._dataSource);

  /// Get seasons for a drama
  Future<Either<Failure, List<SeasonModel>>> getSeasons(String dramaId) async {
    try {
      final result = await _dataSource.getSeasons(dramaId);
      return Right(result);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  /// Get episodes for a season
  Future<Either<Failure, List<EpisodeModel>>> getEpisodes(
    String seasonId,
  ) async {
    try {
      final result = await _dataSource.getEpisodes(seasonId);
      return Right(result);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  /// Get episode detail
  Future<Either<Failure, EpisodeModel>> getEpisodeDetail(
    String episodeId,
  ) async {
    try {
      final result = await _dataSource.getEpisodeDetail(episodeId);
      return Right(result);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
