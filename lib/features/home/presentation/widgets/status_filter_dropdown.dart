import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/drama_provider.dart';

/// Status filter dropdown - Web3 style
class StatusFilterDropdown extends ConsumerWidget {
  const StatusFilterDropdown({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedStatus = ref.watch(selectedStatusProvider);

    return PopupMenuButton<String?>(
      initialValue: selectedStatus,
      onSelected: (value) {
        ref.read(selectedStatusProvider.notifier).state = value;
        ref.read(dramaListProvider.notifier).refresh();
      },
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
      color: const Color(0xFF1E293B), // Slate-800
      elevation: 8,
      itemBuilder: (context) => [
        PopupMenuItem(
          value: null,
          child: Text(
            'All',
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontSize: 13,
            ),
          ),
        ),
        PopupMenuItem(
          value: 'ongoing',
          child: Text(
            'Ongoing',
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontSize: 13,
            ),
          ),
        ),
        PopupMenuItem(
          value: 'completed',
          child: Text(
            'Completed',
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontSize: 13,
            ),
          ),
        ),
      ],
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
              selectedStatus == null
                  ? 'Filter: All'
                  : selectedStatus == 'ongoing'
                  ? 'Ongoing'
                  : 'Completed',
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
