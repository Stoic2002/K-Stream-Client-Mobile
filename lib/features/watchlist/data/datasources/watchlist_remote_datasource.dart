import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../shared/models/drama_model.dart';

/// Watchlist remote data source
class WatchlistRemoteDataSource {
  final DioClient _dioClient;

  WatchlistRemoteDataSource(this._dioClient);

  /// Get user's watchlist
  Future<List<DramaModel>> getWatchlist() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.watchlist);

      final data = response.data;
      if (data['success'] == true) {
        final responseData = data['data'];

        // Handle different response formats
        List<dynamic>? items;

        if (responseData is List) {
          // Direct list format
          items = responseData;
        } else if (responseData is Map<String, dynamic>) {
          // Paginated format: { items: [...], page: X, ... }
          items =
              responseData['items'] as List? ??
              responseData['watchlist'] as List? ??
              responseData['data'] as List?;
        }

        if (items == null) {
          return [];
        }

        return items.map((e) {
          // Handle both direct drama and nested { drama: {...} } format
          final dramaData = e is Map<String, dynamic>
              ? (e['drama'] as Map<String, dynamic>?) ?? e
              : e;
          return DramaModel.fromJson(dramaData as Map<String, dynamic>);
        }).toList();
      }

      throw ServerException(
        message: data['message'] ?? 'Failed to get watchlist',
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: 'Failed to get watchlist: $e');
    }
  }

  /// Add drama to watchlist
  Future<void> addToWatchlist(String dramaId) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.watchlist,
        data: {'drama_id': dramaId},
      );

      final data = response.data;
      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to add to watchlist',
        );
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: 'Failed to add to watchlist: $e');
    }
  }

  /// Remove drama from watchlist
  Future<void> removeFromWatchlist(String dramaId) async {
    try {
      final response = await _dioClient.delete(
        '${ApiEndpoints.watchlist}/$dramaId',
      );

      final data = response.data;
      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to remove from watchlist',
        );
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: 'Failed to remove from watchlist: $e');
    }
  }

  /// Check if drama is in watchlist
  Future<bool> isInWatchlist(String dramaId) async {
    try {
      final response = await _dioClient.get(
        '${ApiEndpoints.watchlist}/$dramaId/check',
      );

      final data = response.data;
      return data['data']?['in_watchlist'] == true;
    } catch (e) {
      return false;
    }
  }
}
