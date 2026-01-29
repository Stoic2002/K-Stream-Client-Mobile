import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../shared/models/drama_model.dart';
import '../../../../shared/models/genre_model.dart';
import '../../../../shared/providers/dio_provider.dart';
import '../../data/datasources/drama_remote_datasource.dart';
import '../../data/repositories/drama_repository.dart';

/// Drama data source provider
final dramaDataSourceProvider = Provider<DramaRemoteDataSource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return DramaRemoteDataSource(dioClient);
});

/// Drama repository provider
final dramaRepositoryProvider = Provider<DramaRepository>((ref) {
  final dataSource = ref.watch(dramaDataSourceProvider);
  return DramaRepository(dataSource);
});

/// Genres provider
final genresProvider = FutureProvider<List<GenreModel>>((ref) async {
  final repository = ref.watch(dramaRepositoryProvider);
  final result = await repository.getGenres();
  return result.fold(
    (failure) => throw Exception(failure.message),
    (genres) => genres,
  );
});

/// Trending dramas provider
final trendingDramasProvider = FutureProvider<List<DramaModel>>((ref) async {
  final repository = ref.watch(dramaRepositoryProvider);
  final result = await repository.getTrendingDramas(limit: 10);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (dramas) => dramas,
  );
});

/// Selected genre filter
final selectedGenreProvider = StateProvider<String?>((ref) => null);

/// Selected status filter
final selectedStatusProvider = StateProvider<String?>((ref) => null);

/// Selected year filter
final selectedYearProvider = StateProvider<String?>((ref) => null);

/// Selected sort param (popular, rating, oldest, latest)
final selectedSortProvider = StateProvider<String?>((ref) => 'latest');

/// Drama list state
class DramaListState {
  final List<DramaModel> dramas;
  final bool isLoading;
  final bool hasMore;
  final int currentPage;
  final String? error;

  const DramaListState({
    this.dramas = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.currentPage = 1,
    this.error,
  });

  DramaListState copyWith({
    List<DramaModel>? dramas,
    bool? isLoading,
    bool? hasMore,
    int? currentPage,
    String? error,
  }) {
    return DramaListState(
      dramas: dramas ?? this.dramas,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      error: error,
    );
  }
}

/// Drama list notifier for pagination
class DramaListNotifier extends Notifier<DramaListState> {
  @override
  DramaListState build() {
    // Auto-fetch on build
    Future.microtask(() => fetchDramas(refresh: true));
    return const DramaListState(isLoading: true);
  }

  DramaRepository get _repository => ref.read(dramaRepositoryProvider);

  /// Fetch dramas with filters
  Future<void> fetchDramas({bool refresh = false}) async {
    final genreId = ref.read(selectedGenreProvider);
    final status = ref.read(selectedStatusProvider);
    final year = ref.read(selectedYearProvider);
    final sort = ref.read(selectedSortProvider);

    if (refresh) {
      state = state.copyWith(
        isLoading: true,
        currentPage: 1,
        dramas: [],
        hasMore: true,
        error: null,
      );
    } else if (state.isLoading || !state.hasMore) {
      return;
    } else {
      state = state.copyWith(isLoading: true);
    }

    final result = await _repository.getDramas(
      page: refresh ? 1 : state.currentPage,
      limit: 20,
      genreId: genreId,
      status: status,
      year: year,
      sort: sort,
    );

    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (response) {
        final items = response.items ?? [];
        state = state.copyWith(
          dramas: refresh ? items : [...state.dramas, ...items],
          isLoading: false,
          hasMore: response.hasMore,
          currentPage: response.page + 1,
        );
      },
    );
  }

  /// Load more dramas
  Future<void> loadMore() async {
    if (!state.isLoading && state.hasMore) {
      await fetchDramas();
    }
  }

  /// Refresh list
  Future<void> refresh() async {
    await fetchDramas(refresh: true);
  }
}

/// Drama list provider with filters
final dramaListProvider = NotifierProvider<DramaListNotifier, DramaListState>(
  DramaListNotifier.new,
);
