import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../providers/drama_detail_provider.dart';
import '../widgets/episode_list.dart';
import '../../../review/presentation/widgets/review_section.dart';
import '../../../watchlist/presentation/widgets/add_to_watchlist_button.dart';

/// Drama detail screen - Refactored to "Cinematic Dark" Web3 Design
class DramaDetailScreen extends ConsumerStatefulWidget {
  final String dramaId;

  const DramaDetailScreen({super.key, required this.dramaId});

  @override
  ConsumerState<DramaDetailScreen> createState() => _DramaDetailScreenState();
}

class _DramaDetailScreenState extends ConsumerState<DramaDetailScreen> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final dramaAsync = ref.watch(dramaDetailProvider(widget.dramaId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: dramaAsync.when(
        loading: () => const _LoadingView(),
        error: (error, stack) => CustomErrorWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(dramaDetailProvider(widget.dramaId)),
        ),
        data: (drama) => CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Sticky App Bar with Hero Image
            SliverAppBar(
              expandedHeight: 450, // Matches h-[450px]
              pinned: true,
              backgroundColor: AppColors.background.withValues(alpha: 0.8),
              elevation: 0,
              leadingWidth: 70, // Adjust for custom button padding
              leading: Center(
                child: GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
              title: Text(
                'Drama Details',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              centerTitle: true,
              actions: const [],
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Hero Image
                    CachedNetworkImage(
                      imageUrl: drama.posterUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          Container(color: AppColors.surface),
                      errorWidget: (context, url, error) => Container(
                        color: AppColors.surface,
                        child: const Icon(Icons.movie_outlined, size: 48),
                      ),
                    ),
                    // Gradient Overlay
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            AppColors.background,
                            AppColors.background.withValues(alpha: 0.0),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.4, 1.0],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Main Content Body
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Headline Info
                    Text(
                      drama.title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 32, // text-4xl approx
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.1,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Meta Row: Rating, Year, Status
                    Row(
                      children: [
                        // Rating Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: AppColors.primary,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                (drama.rating ?? 0.0).toStringAsFixed(1),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Year
                        Text(
                          drama.year.toString(),
                          style: GoogleFonts.plusJakartaSans(
                            color: AppColors.textSecondary, // Slate-400
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '•',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        const SizedBox(width: 8),

                        // Status
                        Text(
                          drama.status == 'ongoing' ? 'Ongoing' : 'Completed',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: drama.status == 'ongoing'
                                ? const Color(0xFF34D399) // emerald-400
                                : const Color(0xFF60A5FA), // blue-400
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Genre Tags (Scrollable)
                    if (drama.genres?.isNotEmpty == true)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          children: drama.genres!.map((genre) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surface, // surface-dark
                                  borderRadius: BorderRadius.circular(
                                    999,
                                  ), // rounded-full
                                  border: Border.all(
                                    color: const Color(0xFF334155), // slate-700
                                  ),
                                ),
                                child: Text(
                                  genre.name,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12, // text-xs
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFCBD5E1), // slate-300
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    const SizedBox(height: 24),

                    // Primary Action Button (Add to Watchlist)
                    SizedBox(
                      height: 56, // h-14
                      width: double.infinity,
                      child: AddToWatchlistButton(drama: drama),
                    ),

                    const SizedBox(height: 24),

                    // Metadata Details / Synopsis
                    Container(
                      padding: const EdgeInsets.only(top: 24),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: Color(0xFF1E293B), // slate-800
                          ),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Label
                          SizedBox(
                            width: 100, // Roughly 30%
                            child: Text(
                              'Synopsis',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF64748B), // slate-500
                              ),
                            ),
                          ),
                          // Content
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  drama.synopsis,
                                  maxLines: _isExpanded ? 100 : 4,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    height: 1.6, // leading-relaxed
                                    color: const Color(0xFFCBD5E1), // slate-300
                                  ),
                                ),
                                const SizedBox(height: 4),
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _isExpanded = !_isExpanded;
                                    });
                                  },
                                  child: Text(
                                    _isExpanded ? 'Read Less' : 'Read More',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Episodes Section
                    EpisodesSection(dramaId: widget.dramaId),

                    const SizedBox(height: 24),

                    // Reviews Section using existing widget but wrapped
                    ReviewSection(dramaId: widget.dramaId),

                    const SizedBox(height: 100), // Bottom padding for nav
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EpisodesSection extends StatelessWidget {
  final String dramaId;
  const EpisodesSection({super.key, required this.dramaId});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Episodes',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              // View All logic could be here if needed
              TextButton(
                onPressed: () => context.push('/drama/$dramaId/episodes'),
                child: Text(
                  'View All',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
        EpisodeList(dramaId: dramaId, limit: 5),
      ],
    );
  }
}

/// Loading view matching new proportions
class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LoadingShimmer.rectangle(
            width: double.infinity,
            height: 450, // Updated height
            borderRadius: 0,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LoadingShimmer.rectangle(
                  width: 250,
                  height: 32,
                  borderRadius: 8,
                ),
                const SizedBox(height: 16),
                LoadingShimmer.rectangle(
                  width: 150,
                  height: 24,
                  borderRadius: 6,
                ),
                const SizedBox(height: 24),
                LoadingShimmer.rectangle(
                  width: double.infinity,
                  height: 56,
                  borderRadius: 12,
                ),
                const SizedBox(height: 32),
                ...List.generate(
                  3,
                  (index) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: LoadingShimmer.rectangle(
                      width: double.infinity,
                      height: 80,
                      borderRadius: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
