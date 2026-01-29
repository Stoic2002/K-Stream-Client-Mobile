import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/drama_provider.dart';

/// Sort filter dropdown - Web3 style
class SortFilterDropdown extends ConsumerWidget {
  const SortFilterDropdown({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedSort = ref.watch(selectedSortProvider);

    final sortOptions = {
      'latest': 'Latest',
      'oldest': 'Oldest',
      'popular': 'Popular',
      'rating': 'Top Rated',
    };

    return PopupMenuButton<String?>(
      initialValue: selectedSort,
      onSelected: (value) {
        if (value != null) {
          ref.read(selectedSortProvider.notifier).state = value;
          ref.read(dramaListProvider.notifier).refresh();
        }
      },
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
      color: const Color(0xFF1E293B), // Slate-800
      elevation: 8,
      itemBuilder: (context) => sortOptions.entries.map((entry) {
        return PopupMenuItem(
          value: entry.key,
          child: Text(
            entry.value,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontSize: 13,
            ),
          ),
        );
      }).toList(),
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
            Text(
              'Sort: ${sortOptions[selectedSort ?? 'latest'] ?? 'Latest'}',
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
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
  }
}
