import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../shared/providers/dio_provider.dart';
import '../../../../shared/models/history_model.dart';
import '../../data/datasources/history_remote_datasource.dart';
import '../../data/repositories/history_repository.dart';

// --- Providers ---

final historyRemoteDataSourceProvider = Provider<HistoryRemoteDataSource>((
  ref,
) {
  return HistoryRemoteDataSource(ref.watch(dioClientProvider));
});

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  return HistoryRepository(ref.watch(historyRemoteDataSourceProvider));
});

final watchHistoryProvider =
    StateNotifierProvider<WatchHistoryNotifier, AsyncValue<List<HistoryModel>>>(
      (ref) {
        return WatchHistoryNotifier(ref.watch(historyRepositoryProvider));
      },
    );

// --- Details Provider ---
// Provider to get progress of a specific episode
final episodeProgressProvider = FutureProvider.family<HistoryModel?, String>((
  ref,
  episodeId,
) async {
  final repository = ref.watch(historyRepositoryProvider);
  return repository.getProgress(episodeId);
});

// --- Notifier ---

class WatchHistoryNotifier
    extends StateNotifier<AsyncValue<List<HistoryModel>>> {
  final HistoryRepository _repository;
  int _page = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  WatchHistoryNotifier(this._repository) : super(const AsyncValue.loading()) {
    getHistory();
  }

  Future<void> getHistory({bool refresh = false}) async {
    if (refresh) {
      _page = 1;
      _hasMore = true;
      _isLoadingMore = false;
      state = const AsyncValue.loading();
    }

    if (!_hasMore && !refresh) return;
    if (_isLoadingMore) return;

    try {
      _isLoadingMore = true;

      final response = await _repository.getMine(page: _page, limit: 15);

      final newItems = response.items ?? [];
      _hasMore = response.hasMore;
      if (_hasMore) _page++;

      if (refresh || state.isLoading) {
        // Initial load or refresh
        state = AsyncValue.data(newItems);
      } else {
        // Loading more - append to existing data
        state.whenData((items) {
          state = AsyncValue.data([...items, ...newItems]);
        });
      }
    } catch (e, stack) {
      if (refresh || state.isLoading) {
        state = AsyncValue.error(e, stack);
      }
      // If loading more fails, we just silently fail
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> recordProgress(
    String episodeId,
    int seconds,
    bool isFinished,
  ) async {
    // Fire and forget (or handle error silently/log)
    await _repository.record(
      episodeId: episodeId,
      progressSeconds: seconds,
      isFinished: isFinished,
    );
    // Optionally we could invalidate specific providers if needed
    // ref.invalidate(episodeProgressProvider(episodeId)); // Can't access ref here easily without passing it
  }
}
