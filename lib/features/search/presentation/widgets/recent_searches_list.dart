import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/search_provider.dart';

class RecentSearchesList extends ConsumerWidget {
  final List<String> recentSearches;
  final Function(String) onSearchTap;

  const RecentSearchesList({
    super.key,
    required this.recentSearches,
    required this.onSearchTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (recentSearches.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Iconsax.search_normal,
              size: 64,
              color: Colors.white.withValues(alpha: 0.1),
            ),
            const SizedBox(height: 16),
            Text(
              'Search your favorite dramas',
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Searches',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
              TextButton(
                onPressed: () {
                  ref.read(recentSearchesProvider.notifier).state = [];
                },
                child: Text(
                  'Clear All',
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: recentSearches.length,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              final search = recentSearches[index];
              return ListTile(
                leading: const Icon(
                  Iconsax.clock,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                title: Text(
                  search,
                  style: GoogleFonts.plusJakartaSans(color: Colors.white),
                ),
                trailing: IconButton(
                  icon: const Icon(
                    Iconsax.close_circle,
                    color: AppColors.textSecondary,
                    size: 18,
                  ),
                  onPressed: () {
                    final updated = [...recentSearches]..removeAt(index);
                    ref.read(recentSearchesProvider.notifier).state = updated;
                  },
                ),
                onTap: () => onSearchTap(search),
              );
            },
          ),
        ),
      ],
    );
  }
}
