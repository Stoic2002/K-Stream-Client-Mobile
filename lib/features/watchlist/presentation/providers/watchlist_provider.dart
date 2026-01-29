import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/models/drama_model.dart';
import '../../../../shared/providers/dio_provider.dart';
import '../../data/datasources/watchlist_remote_datasource.dart';
import '../../data/repositories/watchlist_repository.dart';

/// Watchlist data source provider
final watchlistDataSourceProvider = Provider<WatchlistRemoteDataSource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return WatchlistRemoteDataSource(dioClient);
});

/// Watchlist repository provider
final watchlistRepositoryProvider = Provider<WatchlistRepository>((ref) {
  final dataSource = ref.watch(watchlistDataSourceProvider);
  return WatchlistRepository(dataSource);
});

/// Watchlist state
class WatchlistState {
  final List<DramaModel> dramas;
  final bool isLoading;
  final String? error;

  const WatchlistState({
    this.dramas = const [],
    this.isLoading = false,
    this.error,
  });

  WatchlistState copyWith({
    List<DramaModel>? dramas,
    bool? isLoading,
    String? error,
  }) {
    return WatchlistState(
      dramas: dramas ?? this.dramas,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Watchlist notifier
class WatchlistNotifier extends Notifier<WatchlistState> {
  @override
  WatchlistState build() {
    // Auto-fetch on build
    Future.microtask(() => fetchWatchlist());
    return const WatchlistState(isLoading: true);
  }

  WatchlistRepository get _repository => ref.read(watchlistRepositoryProvider);

  /// Fetch watchlist
  Future<void> fetchWatchlist() async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.getWatchlist();
    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (dramas) {
        state = state.copyWith(isLoading: false, dramas: dramas);
      },
    );
  }

  /// Add to watchlist
  Future<bool> addToWatchlist(DramaModel drama) async {
    final result = await _repository.addToWatchlist(drama.id);
    return result.fold((failure) => false, (_) {
      // Optimistically update
      state = state.copyWith(dramas: [...state.dramas, drama]);
      return true;
    });
  }

  /// Remove from watchlist
  Future<bool> removeFromWatchlist(String dramaId) async {
    final result = await _repository.removeFromWatchlist(dramaId);
    return result.fold((failure) => false, (_) {
      // Optimistically update
      state = state.copyWith(
        dramas: state.dramas.where((d) => d.id != dramaId).toList(),
      );
      return true;
    });
  }

  /// Check if in watchlist
  bool isInWatchlist(String dramaId) {
    return state.dramas.any((d) => d.id == dramaId);
  }
}

/// Watchlist provider
final watchlistProvider = NotifierProvider<WatchlistNotifier, WatchlistState>(
  WatchlistNotifier.new,
);
