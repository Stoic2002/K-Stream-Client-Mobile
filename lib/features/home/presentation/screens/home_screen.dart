import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../providers/drama_provider.dart';
import '../widgets/drama_grid.dart';
import '../widgets/trending_section.dart';
import '../widgets/genre_chips.dart';

/// Home screen - Web3 Pro Design
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(trendingDramasProvider);
          ref.invalidate(genresProvider);
          await ref.read(dramaListProvider.notifier).refresh();
        },
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Glassmorphic App Bar
            SliverAppBar(
              floating: true,
              pinned: true,
              backgroundColor: AppColors.background.withValues(alpha: 0.8),
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                background: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(color: Colors.transparent),
                ),
              ),
              title: Row(
                children: [
                  const AppLogo(size: 40),
                  const SizedBox(width: 12),
                  Text(
                    'K-Stream',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              // No actions (notification removed)
            ),

            // Trending Section
            const SliverToBoxAdapter(child: TrendingSection()),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // Genre chips
            const SliverToBoxAdapter(child: GenreChips()),

            // Section title with View All
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'All Dramas',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.push('/dramas'),
                      child: Text(
                        'View All',
                        style: GoogleFonts.plusJakartaSans(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Drama grid (Limited to 10 items)
            const DramaGrid(itemCountLimit: 10),

            // Bottom padding (space for glass nav)
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ),
      ),
    );
  }
}
