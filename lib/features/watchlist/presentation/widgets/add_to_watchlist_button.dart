import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/drama_model.dart';
import '../providers/watchlist_provider.dart';

class AddToWatchlistButton extends ConsumerWidget {
  final DramaModel drama;
  final bool compact;

  const AddToWatchlistButton({
    super.key,
    required this.drama,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watchlistState = ref.watch(watchlistProvider);
    // Also listen to specific status if needed, but provider check is synchronous on state
    // We might want to use the state directly to trigger rebuilds
    final isInList = watchlistState.dramas.any((d) => d.id == drama.id);

    return InkWell(
      onTap: () async {
        final notifier = ref.read(watchlistProvider.notifier);
        if (isInList) {
          await notifier.removeFromWatchlist(drama.id);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Dihapus dari watchlist'),
                duration: Duration(seconds: 1),
              ),
            );
          }
        } else {
          await notifier.addToWatchlist(drama);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Ditambahkan ke watchlist'),
                duration: Duration(seconds: 1),
              ),
            );
          }
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: compact
            ? const EdgeInsets.all(8)
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isInList ? AppColors.surface : AppColors.primary,
          borderRadius: BorderRadius.circular(12),
          border: isInList
              ? Border.all(
                  color: AppColors.textSecondary.withValues(alpha: 0.2),
                )
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isInList ? Iconsax.tick_circle : Iconsax.add,
              color: isInList ? AppColors.textPrimary : Colors.white,
              size: 20,
            ),
            if (!compact) ...[
              const SizedBox(width: 8),
              Text(
                isInList ? 'Watchlisted' : 'Watchlist',
                style: TextStyle(
                  color: isInList ? AppColors.textPrimary : Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
