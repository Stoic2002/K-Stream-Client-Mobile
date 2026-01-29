import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/review_provider.dart';
import 'review_card.dart';
import 'review_dialog.dart';

class ReviewSection extends ConsumerStatefulWidget {
  final String dramaId;

  const ReviewSection({super.key, required this.dramaId});

  @override
  ConsumerState<ReviewSection> createState() => _ReviewSectionState();
}

class _ReviewSectionState extends ConsumerState<ReviewSection> {
  @override
  Widget build(BuildContext context) {
    final reviewState = ref.watch(reviewProvider(widget.dramaId));
    final notifier = ref.read(reviewProvider(widget.dramaId).notifier);
    final authState = ref.watch(authNotifierProvider);
    final currentUser = authState.user;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Reviews',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            TextButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => ReviewDialog(dramaId: widget.dramaId),
                );
              },
              icon: const Icon(Iconsax.edit, size: 16),
              label: Text(
                'Write Review',
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
              ),
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // List
        if (reviewState.isLoading && reviewState.reviews.isEmpty)
          const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          )
        else if (reviewState.error != null && reviewState.reviews.isEmpty)
          CustomErrorWidget(
            message: reviewState.error!,
            onRetry: () => notifier.getReviews(refresh: true),
          )
        else if (reviewState.reviews.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Column(
                children: [
                  Icon(
                    Iconsax.message_text,
                    size: 48,
                    color: AppColors.textSecondary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No reviews yet',
                    style: GoogleFonts.plusJakartaSans(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Be the first to write a review!',
                    style: GoogleFonts.plusJakartaSans(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Column(
            children: [
              ...reviewState.reviews.map(
                (review) => ReviewCard(
                  review: review,
                  isMe: currentUser != null && review.userId == currentUser.id,
                  onEdit: () {
                    showDialog(
                      context: context,
                      builder: (context) => ReviewDialog(
                        dramaId: widget.dramaId,
                        reviewId: review.id,
                        initialRating: review.rating,
                        initialText: review.reviewText,
                      ),
                    );
                  },
                  onDelete: () {
                    // TODO: create a Web3 Delete Confirm Dialog
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: AppColors.surface,
                        title: Text(
                          'Delete Review?',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        content: Text(
                          'This action cannot be undone.',
                          style: GoogleFonts.plusJakartaSans(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              'Cancel',
                              style: GoogleFonts.plusJakartaSans(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              notifier.deleteReview(review.id);
                            },
                            child: Text(
                              'Delete',
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.red,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              if (reviewState.hasMore)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: reviewState.isLoading
                        ? const CircularProgressIndicator(
                            color: AppColors.primary,
                          )
                        : TextButton(
                            onPressed: () => notifier.loadMore(),
                            child: Text(
                              'Load More',
                              style: GoogleFonts.plusJakartaSans(
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
