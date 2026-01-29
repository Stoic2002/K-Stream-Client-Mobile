import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../providers/drama_provider.dart';

/// Genre filter chips - Web3 Pro
class GenreChips extends ConsumerWidget {
  const GenreChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final genresAsync = ref.watch(genresProvider);
    final selectedGenre = ref.watch(selectedGenreProvider);

    return SizedBox(
      height: 40,
      child: genresAsync.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: 6,
          separatorBuilder: (_, index) => const SizedBox(width: 8),
          itemBuilder: (_, index) =>
              LoadingShimmer.rectangle(width: 80, height: 36, borderRadius: 20),
        ),
        error: (_, stackTrace) => const SizedBox(),
        data: (genres) => ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: genres.length + 1, // +1 for "All"
          separatorBuilder: (_, index) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            if (index == 0) {
              // "All" chip
              final isSelected = selectedGenre == null;
              return _buildChip(
                label: 'All',
                isSelected: isSelected,
                onTap: () {
                  ref.read(selectedGenreProvider.notifier).state = null;
                  ref.read(dramaListProvider.notifier).refresh();
                },
              );
            }

            final genre = genres[index - 1];
            final isSelected = selectedGenre == genre.id;

            return _buildChip(
              label: genre.name,
              isSelected: isSelected,
              onTap: () {
                ref.read(selectedGenreProvider.notifier).state = isSelected
                    ? null
                    : genre.id;
                ref.read(dramaListProvider.notifier).refresh();
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(999), // rounded-full
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : Colors.white.withValues(alpha: 0.1),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
