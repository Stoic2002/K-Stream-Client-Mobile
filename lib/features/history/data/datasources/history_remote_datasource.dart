import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../shared/models/history_model.dart';
import '../../../../shared/models/api_response.dart';

class HistoryRemoteDataSource {
  final DioClient _dioClient;

  HistoryRemoteDataSource(this._dioClient);

  Future<PaginatedResponse<HistoryModel>> getMine({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.history,
        queryParameters: {'page': page, 'limit': limit},
      );

      final data = response.data;
      if (data['success'] == true) {
        final responseData = data['data'];
        final historyList =
            (responseData['items'] as List?)
                ?.map((e) => HistoryModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [];

        final int total = responseData['total'] as int? ?? 0;
        final int limitVal = responseData['limit'] as int? ?? 10;
        final int totalPages = (total / limitVal).ceil();
        final int currentPage = responseData['page'] as int? ?? 1;

        return PaginatedResponse<HistoryModel>(
          items: historyList,
          total: total,
          page: currentPage,
          limit: limitVal,
          totalPages: totalPages,
          hasMore:
              responseData['has_more'] as bool? ?? (currentPage < totalPages),
        );
      } else {
        throw ServerException(
          message: data['message'] ?? 'Failed to get history',
        );
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: 'Failed to get history: $e');
    }
  }

  Future<void> record({
    required String episodeId,
    required int progressSeconds,
    required bool isFinished,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.history,
        data: {
          'episode_id': episodeId,
          'progress_seconds': progressSeconds,
          'completed': isFinished,
        },
      );

      if (response.data['success'] != true) {
        throw ServerException(
          message: response.data['message'] ?? 'Failed to record history',
        );
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: 'Failed to record history: $e');
    }
  }

  Future<HistoryModel?> getProgress(String episodeId) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.historyByEpisode(episodeId),
      );

      final data = response.data;
      if (data['success'] == true) {
        // Handle case where data might be null if no history exists yet
        if (data['data'] == null) return null;

        return HistoryModel.fromJson(data['data'] as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      // If 404, it might just mean no history, return null
      // But usually we'd want to handle specific error codes.
      // Assuming 404 is "no history found", we return null.
      // Ideally we check exception type/status code.
      return null;
    }
  }
}
