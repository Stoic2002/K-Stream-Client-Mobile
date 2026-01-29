import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/drama/presentation/screens/drama_detail_screen.dart';
import '../features/drama/presentation/screens/video_player_screen.dart';
import '../features/drama/presentation/screens/all_episodes_screen.dart';
import '../features/home/presentation/screens/all_dramas_screen.dart';
import '../features/history/presentation/screens/watch_history_screen.dart';
import '../features/profile/presentation/screens/edit_profile_screen.dart';
import '../shared/screens/main_screen.dart';

/// Route names
class AppRoutes {
  AppRoutes._();

  // Auth
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';

  // Main
  static const String home = '/home';
  static const String search = '/search';
  static const String watchlist = '/watchlist';
  static const String profile = '/profile';
  static const String allDramas = '/dramas';

  // Drama
  static const String dramaDetail = '/drama/:id';
  static const String videoPlayer = '/video/:id';

  // Profile sub-routes
  static const String watchHistory = '/profile/history';
  static const String myReviews = '/profile/reviews';
  static const String settings = '/profile/settings';
  static const String editProfile = '/profile/edit';
}

/// GoRouter configuration
class AppRouter {
  AppRouter._();

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter createRouter() {
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: AppRoutes.splash,
      debugLogDiagnostics: true,
      routes: [
        // Splash
        GoRoute(
          path: AppRoutes.splash,
          name: 'splash',
          builder: (context, state) => const SplashScreen(),
        ),

        // Auth routes
        GoRoute(
          path: AppRoutes.login,
          name: 'login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: AppRoutes.register,
          name: 'register',
          builder: (context, state) => const RegisterScreen(),
        ),

        // Main screen with bottom navigation
        GoRoute(
          path: AppRoutes.home,
          name: 'main',
          builder: (context, state) => const MainScreen(),
        ),

        // All Dramas
        GoRoute(
          path: AppRoutes.allDramas,
          name: 'allDramas',
          builder: (context, state) => const AllDramasScreen(),
        ),

        // Drama detail
        GoRoute(
          path: AppRoutes.dramaDetail,
          name: 'dramaDetail',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return DramaDetailScreen(dramaId: id);
          },
          routes: [
            GoRoute(
              path: 'episodes', // Relative path
              name: 'allEpisodes',
              builder: (context, state) {
                final id = state.pathParameters['id']!;
                return AllEpisodesScreen(dramaId: id);
              },
            ),
          ],
        ),

        // Video player
        GoRoute(
          path: AppRoutes.videoPlayer,
          name: 'videoPlayer',
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            return VideoPlayerScreen(episodeId: id);
          },
        ),

        // Profile sub-routes
        GoRoute(
          path: AppRoutes.watchHistory,
          name: 'watchHistory',
          builder: (context, state) => const WatchHistoryScreen(),
        ),
        GoRoute(
          path: AppRoutes.myReviews,
          name: 'myReviews',
          builder: (context, state) =>
              const _PlaceholderScreen(title: 'My Reviews'),
        ),
        GoRoute(
          path: AppRoutes.settings,
          name: 'settings',
          builder: (context, state) =>
              const _PlaceholderScreen(title: 'Settings'),
        ),
        GoRoute(
          path: AppRoutes.editProfile,
          name: 'editProfile',
          builder: (context, state) => const EditProfileScreen(),
        ),
      ],
    );
  }
}

/// Placeholder screen for routes (to be replaced with actual screens)
class _PlaceholderScreen extends StatelessWidget {
  final String title;

  const _PlaceholderScreen({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
      ),
    );
  }
}
