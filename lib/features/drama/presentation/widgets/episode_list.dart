import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../providers/drama_detail_provider.dart';
import 'episode_tile.dart';

/// Episode list widget with season tabs
class EpisodeList extends ConsumerWidget {
  final String dramaId;
  final int? limit;

  const EpisodeList({super.key, required this.dramaId, this.limit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seasonsAsync = ref.watch(seasonsProvider(dramaId));

    return seasonsAsync.when(
      loading: () => const _LoadingEpisodes(),
      error: (error, stack) => Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Failed to load episodes',
          style: GoogleFonts.plusJakartaSans(color: AppColors.textSecondary),
        ),
      ),
      data: (seasons) {
        if (seasons.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'No episodes available',
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textSecondary,
              ),
            ),
          );
        }

        final selectedIndex = ref.watch(selectedSeasonIndexProvider(dramaId));
        final selectedSeason = seasons[selectedIndex];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Season tabs
            if (seasons.length > 1)
              SizedBox(
                height: 44,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 0,
                  ), // Align left
                  scrollDirection: Axis.horizontal,
                  itemCount: seasons.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final season = seasons[index];
                    final isSelected = index == selectedIndex;

                    return ChoiceChip(
                      label: Text('Season ${season.seasonNumber}'),
                      selected: isSelected,
                      onSelected: (selected) {
                        ref
                                .read(
                                  selectedSeasonIndexProvider(dramaId).notifier,
                                )
                                .state =
                            index;
                      },
                      backgroundColor: AppColors.surface,
                      selectedColor: AppColors.primary,
                      labelStyle: GoogleFonts.plusJakartaSans(
                        color: isSelected
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(99),
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                      showCheckmark: false,
                    );
                  },
                ),
              ),
            if (seasons.length > 1) const SizedBox(height: 16),

            // Episodes for selected season
            _SeasonEpisodes(seasonId: selectedSeason.id, limit: limit),
          ],
        );
      },
    );
  }
}

/// Episodes for a specific season
class _SeasonEpisodes extends ConsumerWidget {
  final String seasonId;
  final int? limit;

  const _SeasonEpisodes({required this.seasonId, this.limit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final episodesAsync = ref.watch(episodesProvider(seasonId));

    return episodesAsync.when(
      loading: () => const _LoadingEpisodes(),
      error: (error, stack) => Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Failed to load episodes',
          style: GoogleFonts.plusJakartaSans(color: AppColors.textSecondary),
        ),
      ),
      data: (episodes) {
        if (episodes.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'No episodes found',
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textSecondary,
              ),
            ),
          );
        }

        final effectiveEpisodes = limit != null
            ? episodes.take(limit!).toList()
            : episodes;

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: effectiveEpisodes.length,
          itemBuilder: (context, index) {
            final episode = effectiveEpisodes[index];
            return EpisodeTile(episode: episode);
          },
        );
      },
    );
  }
}

/// Loading shimmer for episodes
class _LoadingEpisodes extends StatelessWidget {
  const _LoadingEpisodes();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        3,
        (index) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: LoadingShimmer.rectangle(
            width: double.infinity,
            height: 94, // 70px content + padding
            borderRadius: 16,
          ),
        ),
      ),
    );
  }
}
