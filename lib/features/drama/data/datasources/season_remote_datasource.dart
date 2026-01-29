import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../shared/models/season_model.dart';
import '../../../../shared/models/episode_model.dart';

/// Season & Episode remote data source
class SeasonRemoteDataSource {
  final DioClient _dioClient;

  SeasonRemoteDataSource(this._dioClient);

  /// Get seasons for a drama
  Future<List<SeasonModel>> getSeasons(String dramaId) async {
    try {
      final response = await _dioClient.get(
        '${ApiEndpoints.dramas}/$dramaId/seasons',
      );

      final data = response.data;
      if (data['success'] == true) {
        final items = data['data'] as List?;
        return items?.map((e) => SeasonModel.fromJson(e)).toList() ?? [];
      }

      throw ServerException(
        message: data['message'] ?? 'Failed to get seasons',
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: 'Failed to get seasons: $e');
    }
  }

  /// Get episodes for a season
  Future<List<EpisodeModel>> getEpisodes(String seasonId) async {
    try {
      final response = await _dioClient.get(
        '${ApiEndpoints.seasons}/$seasonId/episodes',
      );

      final data = response.data;
      if (data['success'] == true) {
        final items = data['data'] as List?;
        return items?.map((e) => EpisodeModel.fromJson(e)).toList() ?? [];
      }

      throw ServerException(
        message: data['message'] ?? 'Failed to get episodes',
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: 'Failed to get episodes: $e');
    }
  }

  /// Get episode detail
  Future<EpisodeModel> getEpisodeDetail(String episodeId) async {
    try {
      final response = await _dioClient.get(
        '${ApiEndpoints.episodes}/$episodeId',
      );

      final data = response.data;
      if (data['success'] == true && data['data'] != null) {
        return EpisodeModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ServerException(
        message: data['message'] ?? 'Failed to get episode',
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: 'Failed to get episode: $e');
    }
  }
}
