import '../../../../core/errors/failures.dart';
import '../../../../shared/models/history_model.dart';
import '../../../../shared/models/api_response.dart';
import '../datasources/history_remote_datasource.dart';

class HistoryRepository {
  final HistoryRemoteDataSource _remoteDataSource;

  HistoryRepository(this._remoteDataSource);

  Future<PaginatedResponse<HistoryModel>> getMine({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      return await _remoteDataSource.getMine(page: page, limit: limit);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  Future<void> record({
    required String episodeId,
    required int progressSeconds,
    required bool isFinished,
  }) async {
    try {
      await _remoteDataSource.record(
        episodeId: episodeId,
        progressSeconds: progressSeconds,
        isFinished: isFinished,
      );
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  Future<HistoryModel?> getProgress(String episodeId) async {
    try {
      return await _remoteDataSource.getProgress(episodeId);
    } catch (e) {
      // Return null on failure for progress check, don't block playback
      return null;
    }
  }
}
