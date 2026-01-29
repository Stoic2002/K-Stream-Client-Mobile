import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../shared/models/drama_model.dart';
import '../../../../shared/models/genre_model.dart';
import '../../../../shared/models/api_response.dart';
import '../datasources/drama_remote_datasource.dart';

/// Drama repository for handling drama operations
class DramaRepository {
  final DramaRemoteDataSource _dataSource;

  DramaRepository(this._dataSource);

  /// Get drama list with pagination and filters
  Future<Either<Failure, PaginatedResponse<DramaModel>>> getDramas({
    int page = 1,
    int limit = 20,
    String? status,
    String? genreId,
    String? search,
    String? sort,
    String? year,
  }) async {
    try {
      final result = await _dataSource.getDramas(
        page: page,
        limit: limit,
        status: status,
        genreId: genreId,
        search: search,
        sort: sort,
        year: year,
      );
      return Right(result);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  /// Get trending dramas
  Future<Either<Failure, List<DramaModel>>> getTrendingDramas({
    int limit = 10,
  }) async {
    try {
      final result = await _dataSource.getTrendingDramas(limit: limit);
      return Right(result);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  /// Get all genres
  Future<Either<Failure, List<GenreModel>>> getGenres() async {
    try {
      final result = await _dataSource.getGenres();
      return Right(result);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  /// Get drama detail
  Future<Either<Failure, DramaModel>> getDramaDetail(String id) async {
    try {
      final result = await _dataSource.getDramaDetail(id);
      return Right(result);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  /// Increment view count
  Future<void> incrementView(String id) async {
    await _dataSource.incrementView(id);
  }
}
