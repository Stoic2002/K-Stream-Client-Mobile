import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../shared/models/comment_model.dart';
import '../../../../shared/providers/dio_provider.dart';
import '../../data/datasources/comment_remote_datasource.dart';
import '../../data/repositories/comment_repository.dart';

/// Comment data source provider
final commentDataSourceProvider = Provider<CommentRemoteDataSource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return CommentRemoteDataSource(dioClient);
});

/// Comment repository provider
final commentRepositoryProvider = Provider<CommentRepository>((ref) {
  final dataSource = ref.watch(commentDataSourceProvider);
  return CommentRepository(dataSource);
});

/// Comment state
class CommentState {
  final List<CommentModel> comments;
  final bool isLoading;
  final String? error;
  final int page;
  final bool hasMore;

  const CommentState({
    this.comments = const [],
    this.isLoading = false,
    this.error,
    this.page = 1,
    this.hasMore = true,
  });

  CommentState copyWith({
    List<CommentModel>? comments,
    bool? isLoading,
    String? error,
    int? page,
    bool? hasMore,
  }) {
    return CommentState(
      comments: comments ?? this.comments,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

/// Comment notifier
class CommentNotifier extends StateNotifier<CommentState> {
  final String episodeId;
  final Ref ref;

  CommentNotifier(this.episodeId, this.ref)
    : super(const CommentState(isLoading: true)) {
    fetchComments();
  }

  CommentRepository get _repository => ref.read(commentRepositoryProvider);

  /// Fetch comments (initial or refresh)
  Future<void> fetchComments({bool refresh = false}) async {
    if (refresh) {
      state = state.copyWith(
        isLoading: true,
        error: null,
        page: 1,
        comments: [],
        hasMore: true,
      );
    } else if (state.isLoading && state.comments.isNotEmpty) {
      // Already loading more
      return;
    }

    final page = refresh ? 1 : state.page;

    // Don't load if no more data and not refreshing
    if (!refresh && !state.hasMore) return;

    final result = await _repository.getComments(episodeId, page: page);

    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (response) {
        final newComments = refresh
            ? response.comments
            : [...state.comments, ...response.comments];

        state = state.copyWith(
          isLoading: false,
          comments: newComments,
          page: page + 1,
          hasMore: response.hasMore,
        );
      },
    );
  }

  /// Load more comments
  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;
    await fetchComments();
  }

  /// Create comment
  Future<bool> createComment(String text) async {
    final result = await _repository.create(episodeId, text);
    return result.fold(
      (failure) {
        // Handle error (maybe show snackbar in UI)
        return false;
      },
      (comment) {
        // Prepend new comment
        state = state.copyWith(comments: [comment, ...state.comments]);
        return true;
      },
    );
  }

  /// Delete comment
  Future<bool> deleteComment(String commentId) async {
    final result = await _repository.delete(commentId);
    return result.fold((failure) => false, (_) {
      state = state.copyWith(
        comments: state.comments.where((c) => c.id != commentId).toList(),
      );
      return true;
    });
  }
}

/// Comment provider family
final commentProvider =
    StateNotifierProvider.family<CommentNotifier, CommentState, String>(
      (ref, episodeId) => CommentNotifier(episodeId, ref),
    );
