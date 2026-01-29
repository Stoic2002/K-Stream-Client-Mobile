import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../shared/models/drama_model.dart';
import '../datasources/watchlist_remote_datasource.dart';

/// Watchlist repository
class WatchlistRepository {
  final WatchlistRemoteDataSource _dataSource;

  WatchlistRepository(this._dataSource);

  /// Get user's watchlist
  Future<Either<Failure, List<DramaModel>>> getWatchlist() async {
    try {
      final result = await _dataSource.getWatchlist();
      return Right(result);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  /// Add drama to watchlist
  Future<Either<Failure, void>> addToWatchlist(String dramaId) async {
    try {
      await _dataSource.addToWatchlist(dramaId);
      return const Right(null);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  /// Remove drama from watchlist
  Future<Either<Failure, void>> removeFromWatchlist(String dramaId) async {
    try {
      await _dataSource.removeFromWatchlist(dramaId);
      return const Right(null);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  /// Check if drama is in watchlist
  Future<bool> isInWatchlist(String dramaId) async {
    return _dataSource.isInWatchlist(dramaId);
  }
}
