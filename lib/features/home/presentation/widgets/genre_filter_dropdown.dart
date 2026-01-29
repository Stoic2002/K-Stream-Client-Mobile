import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/drama_provider.dart';

/// Genre filter dropdown - Web3 style
class GenreFilterDropdown extends ConsumerWidget {
  const GenreFilterDropdown({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedGenre = ref.watch(selectedGenreProvider);
    final genresAsync = ref.watch(genresProvider);

    return genresAsync.when(
      data: (genres) {
        if (genres.isEmpty) return const SizedBox.shrink();

        // Create a map for easy lookup of genre names
        final genreMap = {for (var g in genres) g.id: g.name};

        // Items list starts with "All Genres"
        final items = [
          PopupMenuItem<String?>(
            value: null,
            child: Text(
              'All Genres',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontSize: 13,
              ),
            ),
          ),
          ...genres.map(
            (genre) => PopupMenuItem<String?>(
              value: genre.id,
              child: Text(
                genre.name,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ];

        return PopupMenuButton<String?>(
          initialValue: selectedGenre,
          constraints: const BoxConstraints(maxHeight: 400),
          onSelected: (value) {
            ref.read(selectedGenreProvider.notifier).state = value;
            ref.read(dramaListProvider.notifier).refresh();
          },
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
          ),
          color: const Color(0xFF1E293B), // Slate-800
          elevation: 8,
          itemBuilder: (context) => items,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 120),
                  child: Text(
                    selectedGenre == null
                        ? 'Genre: All'
                        : 'Genre: ${genreMap[selectedGenre] ?? "Unknown"}',
                    style: GoogleFonts.plusJakartaSans(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppColors.textSecondary,
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
