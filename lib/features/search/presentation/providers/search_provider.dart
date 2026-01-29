import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../shared/models/drama_model.dart';
import '../../../home/data/datasources/drama_remote_datasource.dart';
import '../../../../shared/providers/dio_provider.dart';

/// Search query provider
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Search results provider
final searchResultsProvider = FutureProvider<List<DramaModel>>((ref) async {
  final query = ref.watch(searchQueryProvider);

  if (query.isEmpty || query.length < 2) {
    return [];
  }

  final dioClient = ref.watch(dioClientProvider);
  final dataSource = DramaRemoteDataSource(dioClient);

  final response = await dataSource.getDramas(search: query, limit: 20);

  return response.items ?? [];
});

/// Recent searches provider (stored locally)
final recentSearchesProvider = StateProvider<List<String>>((ref) => []);
