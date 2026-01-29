import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../shared/models/api_response.dart';
import '../../../../shared/models/review_model.dart';
import '../../../../core/network/dio_client.dart';

abstract class ReviewRemoteDataSource {
  Future<PaginatedResponse<ReviewModel>> getReviews(
    String dramaId, {
    int page = 1,
    int limit = 10,
  });
  Future<ReviewModel> createReview(
    String dramaId,
    int rating,
    String reviewText,
  );
  Future<ReviewModel> updateReview(
    String reviewId,
    int rating,
    String reviewText,
  );
  Future<void> deleteReview(String reviewId);
}

class ReviewRemoteDataSourceImpl implements ReviewRemoteDataSource {
  final DioClient _dioClient;

  ReviewRemoteDataSourceImpl(this._dioClient);

  @override
  Future<PaginatedResponse<ReviewModel>> getReviews(
    String dramaId, {
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.dramaReviewsById(dramaId),
        queryParameters: {'page': page, 'limit': limit},
      );

      final data = response.data;
      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to get reviews',
        );
      }

      final paginatedData = PaginatedResponse<ReviewModel>.fromJson(
        data['data'] as Map<String, dynamic>,
        (json) => ReviewModel.fromJson(json),
      );

      return paginatedData;
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? e.message);
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<ReviewModel> createReview(
    String dramaId,
    int rating,
    String reviewText,
  ) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.reviews,
        data: {
          'drama_id': dramaId,
          'rating': rating,
          'review_text': reviewText,
        },
      );

      final apiResponse = ApiResponse<ReviewModel>.fromJson(
        response.data,
        (json) => ReviewModel.fromJson(json as Map<String, dynamic>),
      );

      if (!apiResponse.success) {
        throw ServerException(message: apiResponse.message);
      }

      return apiResponse.data!;
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? e.message);
    }
  }

  @override
  Future<ReviewModel> updateReview(
    String reviewId,
    int rating,
    String reviewText,
  ) async {
    try {
      final response = await _dioClient.put(
        ApiEndpoints.reviewById(reviewId),
        data: {'rating': rating, 'review_text': reviewText},
      );

      final apiResponse = ApiResponse<ReviewModel>.fromJson(
        response.data,
        (json) => ReviewModel.fromJson(json as Map<String, dynamic>),
      );

      if (!apiResponse.success) {
        throw ServerException(message: apiResponse.message);
      }

      return apiResponse.data!;
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? e.message);
    }
  }

  @override
  Future<void> deleteReview(String reviewId) async {
    try {
      await _dioClient.delete(ApiEndpoints.reviewById(reviewId));
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? e.message);
    }
  }
}
