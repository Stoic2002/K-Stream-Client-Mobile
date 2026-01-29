import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/drama_card.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../providers/drama_provider.dart';
import '../widgets/status_filter_dropdown.dart';
import '../widgets/year_filter_dropdown.dart';
import '../widgets/sort_filter_dropdown.dart';
import '../widgets/genre_filter_dropdown.dart';

class AllDramasScreen extends ConsumerStatefulWidget {
  const AllDramasScreen({super.key});

  @override
  ConsumerState<AllDramasScreen> createState() => _AllDramasScreenState();
}

class _AllDramasScreenState extends ConsumerState<AllDramasScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final state = ref.read(dramaListProvider);
      if (state.hasMore && !state.isLoading) {
        ref.read(dramaListProvider.notifier).loadMore();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dramaListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'All Dramas',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // Filter Bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                const SortFilterDropdown(),
                const SizedBox(width: 12),
                const GenreFilterDropdown(),
                const SizedBox(width: 12),
                const YearFilterDropdown(),
                const SizedBox(width: 12),
                const StatusFilterDropdown(),
              ],
            ),
          ),

          // Expanded Grid
          Expanded(child: _buildBody(state)),
        ],
      ),
    );
  }

  Widget _buildBody(DramaListState state) {
    if (state.error != null && state.dramas.isEmpty) {
      return CustomErrorWidget(
        message: state.error!,
        onRetry: () => ref.read(dramaListProvider.notifier).refresh(),
      );
    }

    if (state.isLoading && state.dramas.isEmpty) {
      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.65,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: 6,
        itemBuilder: (context, index) => const DramaCardShimmer(),
      );
    }

    if (state.dramas.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.movie_filter_outlined,
              size: 64,
              color: Colors.white.withValues(alpha: 0.2),
            ),
            const SizedBox(height: 16),
            Text(
              'No dramas found',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(dramaListProvider.notifier).refresh(),
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      child: GridView.builder(
        controller: _scrollController,
        physics:
            const AlwaysScrollableScrollPhysics(), // Ensure scroll even if empty
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.53,
          crossAxisSpacing: 16,
          mainAxisSpacing: 24,
        ),
        itemCount:
            state.dramas.length + (state.hasMore && state.isLoading ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= state.dramas.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            );
          }

          final drama = state.dramas[index];
          return DramaCard(
            id: drama.id,
            title: drama.title,
            posterUrl: drama.posterUrl,
            rating: drama.rating,
            year: drama.year.toString(),
            status: drama.status,
            onTap: () => context.push('/drama/${drama.id}'),
          );
        },
      ),
    );
  }
}
