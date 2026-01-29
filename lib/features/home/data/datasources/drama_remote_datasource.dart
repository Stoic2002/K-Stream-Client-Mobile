import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../shared/models/drama_model.dart';
import '../../../../shared/models/genre_model.dart';
import '../../../../shared/models/api_response.dart';

/// Drama remote data source for API calls
class DramaRemoteDataSource {
  final DioClient _dioClient;

  DramaRemoteDataSource(this._dioClient);

  /// Get drama list with pagination and filters
  Future<PaginatedResponse<DramaModel>> getDramas({
    int page = 1,
    int limit = 20,
    String? status,
    String? genreId,
    String? search,
    String? sort,
    String? year,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
        if (status != null) 'status': status,
        if (genreId != null) 'genre': genreId, // Server expects 'genre'
        if (search != null && search.isNotEmpty) 'q': search,
        if (sort != null) 'sort': sort,
        if (year != null) 'year': year,
      };

      final response = await _dioClient.get(
        ApiEndpoints.dramas,
        queryParameters: queryParams,
      );

      final data = response.data;
      if (data['success'] == true) {
        final responseData = data['data'] as Map<String, dynamic>?;
        if (responseData != null) {
          return PaginatedResponse.fromJson(
            responseData,
            (json) => DramaModel.fromJson(json),
          );
        }
      }

      throw ServerException(message: data['message'] ?? 'Failed to get dramas');
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: 'Failed to get dramas: $e');
    }
  }

  /// Get trending/popular dramas
  Future<List<DramaModel>> getTrendingDramas({int limit = 10}) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.dramas,
        queryParameters: {
          'limit': limit,
          'sort_by': 'view_count',
          'sort_order': 'desc',
        },
      );

      final data = response.data;
      if (data['success'] == true) {
        final responseData = data['data'] as Map<String, dynamic>?;
        final items = responseData?['items'] as List?;
        return items?.map((e) => DramaModel.fromJson(e)).toList() ?? [];
      }

      throw ServerException(
        message: data['message'] ?? 'Failed to get trending',
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: 'Failed to get trending: $e');
    }
  }

  /// Get all genres
  Future<List<GenreModel>> getGenres() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.genres);

      final data = response.data;
      if (data['success'] == true) {
        final items = data['data'] as List?;
        return items?.map((e) => GenreModel.fromJson(e)).toList() ?? [];
      }

      throw ServerException(message: data['message'] ?? 'Failed to get genres');
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: 'Failed to get genres: $e');
    }
  }

  /// Get drama detail by ID
  Future<DramaModel> getDramaDetail(String id) async {
    try {
      final response = await _dioClient.get('${ApiEndpoints.dramas}/$id');

      final data = response.data;
      if (data['success'] == true && data['data'] != null) {
        return DramaModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ServerException(message: data['message'] ?? 'Failed to get drama');
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: 'Failed to get drama: $e');
    }
  }

  /// Increment view count
  Future<void> incrementView(String id) async {
    try {
      await _dioClient.post('${ApiEndpoints.dramas}/$id/view');
    } catch (e) {
      // Silently fail - view count is not critical
    }
  }
}
