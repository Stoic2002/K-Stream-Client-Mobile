import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/drama_card.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../providers/drama_provider.dart';

/// Drama grid with pagination
class DramaGrid extends ConsumerWidget {
  final int? itemCountLimit;
  final bool disableScroll;

  const DramaGrid({super.key, this.itemCountLimit, this.disableScroll = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dramaListProvider);

    if (state.error != null && state.dramas.isEmpty) {
      return SliverFillRemaining(
        child: CustomErrorWidget(
          message: state.error!,
          onRetry: () => ref.read(dramaListProvider.notifier).refresh(),
        ),
      );
    }

    if (state.isLoading && state.dramas.isEmpty) {
      return SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.65, // Adjusted for new card height
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) => const DramaCardShimmer(),
            childCount: 6,
          ),
        ),
      );
    }

    if (state.dramas.isEmpty) {
      return SliverFillRemaining(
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
            Text(
              'Try changing filters',
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.53, // Adjusted from 0.5 to 0.65 for cleaner look
          crossAxisSpacing: 16,
          mainAxisSpacing: 24, // More breathing room
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final effectiveDramas = itemCountLimit != null
                ? state.dramas.take(itemCountLimit!).toList()
                : state.dramas;

            // Load more when reaching end (only if not limited)
            if (itemCountLimit == null &&
                index == state.dramas.length - 4 &&
                state.hasMore) {
              ref.read(dramaListProvider.notifier).loadMore();
            }

            // Show loader at end (only if not limited)
            if (itemCountLimit == null && index >= state.dramas.length) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
              );
            }

            // Handle index out of bounds if limited
            if (index >= effectiveDramas.length) return const SizedBox.shrink();

            final drama = effectiveDramas[index];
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
          childCount: itemCountLimit != null
              ? (state.dramas.length > itemCountLimit!
                    ? itemCountLimit
                    : state.dramas.length)
              : state.dramas.length +
                    (state.hasMore && state.isLoading ? 1 : 0),
        ),
      ),
    );
  }
}
