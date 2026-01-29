import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/web3_popup.dart';
import '../providers/review_provider.dart';

class ReviewDialog extends ConsumerStatefulWidget {
  final String dramaId;
  final String? reviewId;
  final int? initialRating;
  final String? initialText;

  const ReviewDialog({
    super.key,
    required this.dramaId,
    this.reviewId,
    this.initialRating,
    this.initialText,
  });

  @override
  ConsumerState<ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends ConsumerState<ReviewDialog> {
  late int _rating;
  late TextEditingController _textController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _rating = widget.initialRating ?? 0;
    _textController = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a rating')));
      return;
    }
    if (_textController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please write a review')));
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final notifier = ref.read(reviewProvider(widget.dramaId).notifier);
      bool success;

      if (widget.reviewId != null) {
        success = await notifier.updateReview(
          widget.reviewId!,
          _rating,
          _textController.text.trim(),
        );
      } else {
        success = await notifier.createReview(
          _rating,
          _textController.text.trim(),
        );
      }

      if (mounted) {
        if (success) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.reviewId != null
                    ? 'Review updated successfully'
                    : 'Review submitted successfully',
                style: GoogleFonts.plusJakartaSans(),
              ),
              backgroundColor: const Color(0xFF10B981), // Emerald-500
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to submit review',
                style: GoogleFonts.plusJakartaSans(),
              ),
              backgroundColor: const Color(0xFFEF4444), // Red-500
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e', style: GoogleFonts.plusJakartaSans()),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Web3Popup(
      title: widget.reviewId != null ? 'Edit Review' : 'Write Review',
      child: Column(
        children: [
          // Rating
          Wrap(
            alignment: WrapAlignment.center,
            children: List.generate(10, (index) {
              final value = index + 1;
              return GestureDetector(
                onTap: () => setState(() => _rating = value),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Icon(
                    Icons.star_rounded,
                    color: value <= _rating
                        ? AppColors.primary
                        : AppColors.textSecondary.withValues(alpha: 0.3),
                    size: 28,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          Text(
            'Rating: $_rating/10',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 24),

          // Text Field
          TextField(
            controller: _textController,
            maxLines: 4,
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Share your thoughts about this drama...',
              hintStyle: GoogleFonts.plusJakartaSans(
                color: AppColors.textSecondary.withValues(alpha: 0.5),
              ),
              filled: true,
              fillColor: Colors.black.withValues(alpha: 0.2),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ],
      ),
      actions: [
        // Cancel Button
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: Text(
            'Cancel',
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // Submit Button
        GestureDetector(
          onTap: _isLoading ? null : _submit,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: _isLoading
                  ? AppColors.primary.withValues(alpha: 0.5)
                  : AppColors.primary,
              borderRadius: BorderRadius.circular(12),
              boxShadow: _isLoading
                  ? []
                  : [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    widget.reviewId != null ? 'Update' : 'Submit',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
