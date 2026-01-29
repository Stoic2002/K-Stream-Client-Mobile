import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../../../../routes/app_router.dart';
import '../../../../shared/providers/dio_provider.dart';

/// Splash screen - implemented to match the specific HTML/Tailwind reference
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _checkAuthAndNavigate();
  }

  void _setupAnimations() {
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.6, curve: Curves.easeOut),
      ),
    );

    // Progress bar fills up
    _progressAnimation = Tween<double>(begin: 0, end: 0.33).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 1.0, curve: Curves.easeInOut),
      ),
    );

    _controller.forward();
  }

  Future<void> _checkAuthAndNavigate() async {
    // Wait for animation + a bit more time to let user see screen
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    final dioClient = ref.read(dioClientProvider);
    final hasToken = await dioClient.hasToken();

    if (!mounted) return;

    if (hasToken) {
      context.go(AppRoutes.home);
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Decorative background elements (Abstract blobs)
          Positioned(
            top: -80,
            right: -80,
            child: Container(
              width: 256,
              height: 256,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.transparent,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.05),
                    blurRadius: 120,
                    spreadRadius: 40,
                  ),
                ],
              ),
            ),
          ),
          // We can simulate the blur-3xl using BoxShadow spread
          Positioned(
            top: -80,
            right: -80,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.transparent,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.05),
                    blurRadius: 100,
                    spreadRadius: 80,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -80,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.transparent,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.05),
                    blurRadius: 100,
                    spreadRadius: 80,
                  ),
                ],
              ),
            ),
          ),

          // Main Content
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App Logo Component
                  const AppLogo(size: 128),
                  const SizedBox(height: 32),

                  // Headline Text
                  Text(
                    'K-stream',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 36, // text-3xl to 4xl
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: -0.5, // tight
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Tagline
                  Text(
                    'STREAM THE FUTURE',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14, // text-sm
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary, // Slate-400
                      letterSpacing: 2.0, // tracking-widest
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Progress Bar Component (Bottom aligned)
          Positioned(
            bottom: 96, // bottom-24 (24 * 4 = 96)
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 320, // max-w-xs
                child: Column(
                  children: [
                    Text(
                      'Initializing secure connection...',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12, // text-xs
                        fontWeight: FontWeight.w500,
                        color: AppColors.textMuted, // Slate-500
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Progress Bar
                    Container(
                      height: 4, // h-1
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.surface, // bg-slate-800
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: AnimatedBuilder(
                        animation: _progressAnimation,
                        builder: (context, child) {
                          return FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: _progressAnimation.value,
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
