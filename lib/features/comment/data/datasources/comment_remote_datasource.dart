import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../shared/models/comment_model.dart';

/// Comment remote data source
class CommentRemoteDataSource {
  final DioClient _dioClient;

  CommentRemoteDataSource(this._dioClient);

  /// Get comments by episode
  Future<CommentResponse> getByEpisode(
    String episodeId, {
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.episodeComments(episodeId),
        queryParameters: {'page': page, 'limit': limit},
      );

      final data = response.data;
      if (data['success'] == true) {
        final responseData = data['data'];
        final commentsData = responseData['items'] as List?;

        final comments =
            commentsData
                ?.map((e) => CommentModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [];

        final currentPage = responseData['page'] as int? ?? 1;
        final totalPages = responseData['total_pages'] as int? ?? 0;

        return CommentResponse(
          comments: comments,
          total: responseData['total'] as int? ?? 0,
          page: currentPage,
          limit: responseData['limit'] as int? ?? 10,
          hasMore:
              responseData['has_more'] as bool? ?? (currentPage < totalPages),
        );
      }

      throw ServerException(
        message: data['message'] ?? 'Failed to get comments',
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: 'Failed to get comments: $e');
    }
  }

  /// Create comment
  Future<CommentModel> create(String episodeId, String text) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.comments,
        data: {'episode_id': episodeId, 'comment_text': text},
      );

      final data = response.data;
      if (data['success'] == true) {
        return CommentModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ServerException(
        message: data['message'] ?? 'Failed to create comment',
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: 'Failed to create comment: $e');
    }
  }

  /// Delete comment
  Future<void> delete(String commentId) async {
    try {
      final response = await _dioClient.delete(
        '${ApiEndpoints.comments}/$commentId',
      );

      final data = response.data;
      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to delete comment',
        );
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(message: 'Failed to delete comment: $e');
    }
  }
}

class CommentResponse {
  final List<CommentModel> comments;
  final int total;
  final int page;
  final int limit;
  final bool hasMore;

  CommentResponse({
    required this.comments,
    required this.total,
    required this.page,
    required this.limit,
    required this.hasMore,
  });
}
