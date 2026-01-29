import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../shared/models/review_model.dart';
import '../../../../shared/providers/dio_provider.dart';
import '../../data/datasources/review_remote_datasource.dart';
import '../../data/repositories/review_repository.dart';

/// Review data source provider
final reviewDataSourceProvider = Provider<ReviewRemoteDataSource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return ReviewRemoteDataSourceImpl(dioClient);
});

/// Review repository provider
final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  final dataSource = ref.watch(reviewDataSourceProvider);
  return ReviewRepository(dataSource);
});

/// Review state
class ReviewState {
  final List<ReviewModel> reviews;
  final bool isLoading;
  final String? error;
  final int page;
  final bool hasMore;

  const ReviewState({
    this.reviews = const [],
    this.isLoading = false,
    this.error,
    this.page = 1,
    this.hasMore = true,
  });

  ReviewState copyWith({
    List<ReviewModel>? reviews,
    bool? isLoading,
    String? error,
    int? page,
    bool? hasMore,
  }) {
    return ReviewState(
      reviews: reviews ?? this.reviews,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

/// Review notifier
class ReviewNotifier extends StateNotifier<ReviewState> {
  final String dramaId;
  final Ref ref;

  ReviewNotifier(this.dramaId, this.ref)
    : super(const ReviewState(isLoading: true)) {
    getReviews();
  }

  ReviewRepository get _repository => ref.read(reviewRepositoryProvider);

  Future<void> getReviews({bool refresh = false}) async {
    if (refresh) {
      state = state.copyWith(
        isLoading: true, // Show loading on refresh? Or keep old data?
        // Usually we keep old data but show loading indicator or just handle internally.
        // Let's reset for full refresh or just set loading=true
        error: null,
        page: 1,
        // reviews: [], // Keep reviews to avoid flicker?
        // If we want pull-to-refresh style, we might want to clear.
        // Let's clear if manual refresh for now to be safe.
      );
      if (refresh) state = state.copyWith(reviews: [], hasMore: true);
    } else if (state.isLoading && state.reviews.isNotEmpty) {
      // Already loading more
      return;
    }

    final page = state.page;
    if (!state.hasMore && !refresh) return;

    final result = await _repository.getReviews(dramaId, page: page);

    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (response) {
        final newReviews = refresh
            ? (response.items ?? <ReviewModel>[])
            : [...state.reviews, ...(response.items ?? <ReviewModel>[])];

        state = state.copyWith(
          isLoading: false,
          reviews: newReviews,
          page: page + 1,
          hasMore: response.hasMore,
        );
      },
    );
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;
    state = state.copyWith(isLoading: true); // Mark as loading for pagination
    await getReviews();
  }

  Future<bool> createReview(int rating, String reviewText) async {
    final result = await _repository.create(dramaId, rating, reviewText);
    return result.fold((failure) => false, (review) {
      state = state.copyWith(reviews: [review, ...state.reviews]);
      return true;
    });
  }

  // Update and delete are typically done on individual items or finding them in list.
  // For simplicity, we can reload or update local list.
  Future<bool> updateReview(
    String reviewId,
    int rating,
    String reviewText,
  ) async {
    final result = await _repository.update(reviewId, rating, reviewText);
    return result.fold((failure) => false, (updatedReview) {
      final updatedList = state.reviews
          .map((r) => r.id == reviewId ? updatedReview : r)
          .toList();
      state = state.copyWith(reviews: updatedList);
      return true;
    });
  }

  Future<bool> deleteReview(String reviewId) async {
    final result = await _repository.delete(reviewId);
    return result.fold((failure) => false, (_) {
      final updatedList = state.reviews.where((r) => r.id != reviewId).toList();
      state = state.copyWith(reviews: updatedList);
      return true;
    });
  }
}

/// Review provider family
final reviewProvider =
    StateNotifierProvider.family<ReviewNotifier, ReviewState, String>(
      (ref, dramaId) => ReviewNotifier(dramaId, ref),
    );
