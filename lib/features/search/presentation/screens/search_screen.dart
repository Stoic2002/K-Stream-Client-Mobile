import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../providers/search_provider.dart';
import '../widgets/recent_searches_list.dart';
import '../widgets/search_result_card.dart';

/// Search screen - Web3 Pro
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    if (query != _searchController.text) {
      _searchController.text = query;
    }
    ref.read(searchQueryProvider.notifier).state = query;
  }

  void _addToRecentSearches(String query) {
    if (query.isEmpty) return;

    final recentSearches = ref.read(recentSearchesProvider);
    final updatedSearches = [
      query,
      ...recentSearches.where((s) => s != query),
    ].take(10).toList();

    ref.read(recentSearchesProvider.notifier).state = updatedSearches;
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(searchQueryProvider.notifier).state = '';
  }

  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(searchQueryProvider);
    final searchResults = ref.watch(searchResultsProvider);
    final recentSearches = ref.watch(recentSearchesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: _buildSearchField(),
        titleSpacing: 16,
        automaticallyImplyLeading: false,
      ),
      body: searchQuery.isEmpty
          ? RecentSearchesList(
              recentSearches: recentSearches,
              onSearchTap: _onSearch,
            )
          : searchResults.when(
              loading: () => const _LoadingResults(),
              error: (error, stack) => Center(
                child: Text(
                  'Failed to search: $error',
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              data: (dramas) => dramas.isEmpty
                  ? _buildEmptyResults(searchQuery)
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: dramas.length,
                      physics: const BouncingScrollPhysics(),
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        return SearchResultCard(drama: dramas[index]);
                      },
                    ),
            ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      height: 48,
      margin: const EdgeInsets.only(right: 0),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _focusNode,
        onChanged: (val) => ref.read(searchQueryProvider.notifier).state = val,
        onSubmitted: _addToRecentSearches,
        style: GoogleFonts.plusJakartaSans(fontSize: 15, color: Colors.white),
        decoration: InputDecoration(
          hintText: 'Search K-Dramas...',
          hintStyle: GoogleFonts.plusJakartaSans(
            color: AppColors.textSecondary,
          ),
          prefixIcon: const Icon(
            Iconsax.search_normal,
            color: AppColors.textSecondary,
            size: 20,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Iconsax.close_circle,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  onPressed: _clearSearch,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildEmptyResults(String query) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Iconsax.search_status,
            size: 64,
            color: Colors.white.withValues(alpha: 0.1),
          ),
          const SizedBox(height: 16),
          Text(
            'No results for "$query"',
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textSecondary,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Loading shimmer for results
class _LoadingResults extends StatelessWidget {
  const _LoadingResults();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) => LoadingShimmer.rectangle(
        width: double.infinity,
        height: 134,
        borderRadius: 16,
      ),
    );
  }
}
