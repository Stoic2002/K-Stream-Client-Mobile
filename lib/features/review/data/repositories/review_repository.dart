import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../shared/models/api_response.dart';
import '../../../../shared/models/review_model.dart';
import '../datasources/review_remote_datasource.dart';

class ReviewRepository {
  final ReviewRemoteDataSource _dataSource;

  ReviewRepository(this._dataSource);

  Future<Either<Failure, PaginatedResponse<ReviewModel>>> getReviews(
    String dramaId, {
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final result = await _dataSource.getReviews(
        dramaId,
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

  Future<Either<Failure, ReviewModel>> create(
    String dramaId,
    int rating,
    String reviewText,
  ) async {
    try {
      final result = await _dataSource.createReview(
        dramaId,
        rating,
        reviewText,
      );
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, ReviewModel>> update(
    String reviewId,
    int rating,
    String reviewText,
  ) async {
    try {
      final result = await _dataSource.updateReview(
        reviewId,
        rating,
        reviewText,
      );
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, void>> delete(String reviewId) async {
    try {
      await _dataSource.deleteReview(reviewId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
