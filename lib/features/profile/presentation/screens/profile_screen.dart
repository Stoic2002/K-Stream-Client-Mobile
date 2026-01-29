import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_menu.dart';

/// Profile screen - Web3 Pro Design
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch profile from backend when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authNotifierProvider.notifier).getProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final user = authState.user;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Scrollable Content
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(
              top: 80,
              bottom: 120,
            ), // Space for header & nav
            child: Column(
              children: [
                // Profile Header Section
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 24,
                  ),
                  child: ProfileHeader(user: user),
                ),

                // Menu Sections
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      // Account Settings
                      ProfileMenuSection(
                        title: 'Account Settings',
                        items: [
                          ProfileMenuItem(
                            icon: Icons.edit,
                            label: 'Edit Profile',
                            onTap: () => context.push('/profile/edit'),
                          ),
                          ProfileMenuItem(
                            icon: Icons.lock_outline,
                            label: 'Change Password',
                            onTap: () => _showComingSoon(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Activity
                      ProfileMenuSection(
                        title: 'Activity',
                        items: [
                          ProfileMenuItem(
                            icon: Icons.history,
                            label: 'Watch History',
                            onTap: () => context.push('/profile/history'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Information
                      ProfileMenuSection(
                        title: 'Information',
                        items: [
                          ProfileMenuItem(
                            icon: Icons.info_outline,
                            label: 'About App',
                            onTap: () => _showAboutDialog(context),
                          ),
                          ProfileMenuItem(
                            icon: Icons.privacy_tip_outlined,
                            label: 'Privacy Policy',
                            onTap: () => _showComingSoon(context),
                          ),
                          ProfileMenuItem(
                            icon: Icons.help_outline,
                            label: 'Help & Support',
                            onTap: () => _showComingSoon(context),
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Logout Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: OutlinedButton.icon(
                          onPressed: () => _showLogoutDialog(context, ref),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.red.withValues(alpha: 0.1),
                            side: BorderSide(
                              color: Colors.red.withValues(alpha: 0.2),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            splashFactory: InkRipple.splashFactory,
                          ),
                          icon: const Icon(Icons.logout, color: Colors.red),
                          label: Text(
                            'Logout',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Version Info
                      Text(
                        'K-STREAM v2.4.0 (WEB3-PRO)',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF475569), // Slate-600
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fitur segera hadir!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'K-Stream',
      applicationVersion: '2.4.0',
      applicationIcon: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.play_arrow_rounded, color: Colors.white),
      ),
      children: [const Text('Aplikasi streaming drama Korea Web3.')],
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          'Logout',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        content: Text(
          'Yakin ingin keluar dari akun?',
          style: GoogleFonts.plusJakartaSans(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Batal',
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(authNotifierProvider.notifier).logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
            child: Text(
              'Logout',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
