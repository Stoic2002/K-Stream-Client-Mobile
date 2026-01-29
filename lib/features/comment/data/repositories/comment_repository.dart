import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../shared/models/comment_model.dart';
import '../datasources/comment_remote_datasource.dart';

/// Comment repository
class CommentRepository {
  final CommentRemoteDataSource _remoteDataSource;

  CommentRepository(this._remoteDataSource);

  /// Get comments by episode
  Future<Either<Failure, CommentResponse>> getComments(
    String episodeId, {
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final result = await _remoteDataSource.getByEpisode(
        episodeId,
        page: page,
        limit: limit,
      );
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  /// Create comment
  Future<Either<Failure, CommentModel>> create(
    String episodeId,
    String text,
  ) async {
    try {
      final result = await _remoteDataSource.create(episodeId, text);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  /// Delete comment
  Future<Either<Failure, void>> delete(String commentId) async {
    try {
      await _remoteDataSource.delete(commentId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
