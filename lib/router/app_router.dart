import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/models/video_model.dart';
import '../features/auth/login_page.dart';
import '../features/auth/register_page.dart';
import '../features/favorite/favorite_page.dart';
import '../features/home/home_page.dart';
import '../features/notice/notice_page.dart';
import '../features/profile/profile_page.dart';
import '../features/ranking/ranking_page.dart';
import '../features/shell/main_shell_page.dart';
import '../features/video_detail/video_detail_page.dart';

/// Declarative [GoRouter] configuration for all 8 screens.
///
/// Uses [StatefulShellRoute.indexedStack] to preserve scroll positions and tab
/// state across the 4 primary tabs, while detail/notice/auth routes push on top
/// of the root navigator without the bottom navigation bar.
abstract final class AppRouter {
  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  static GoRouter create() {
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: '/home',
      routes: <RouteBase>[
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return MainShellPage(navigationShell: navigationShell);
          },
          branches: <StatefulShellBranch>[
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: '/home',
                  name: 'home',
                  builder: (_, __) => const HomePage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: '/ranking',
                  name: 'ranking',
                  builder: (_, __) => const RankingPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: '/favorite',
                  name: 'favorite',
                  builder: (_, __) => const FavoritePage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: '/profile',
                  name: 'profile',
                  builder: (_, __) => const ProfilePage(),
                ),
              ],
            ),
          ],
        ),
        // Root-level full-screen routes (hide bottom navigation bar).
        GoRoute(
          path: '/video/:vid',
          name: 'videoDetail',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) {
            final vid = state.pathParameters['vid'] ?? '';
            final extra = state.extra;
            return VideoDetailPage(
              vid: vid,
              initialVideo: extra is VideoModel ? extra : null,
            );
          },
        ),
        GoRoute(
          path: '/notice',
          name: 'notice',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, __) => const NoticePage(),
        ),
        GoRoute(
          path: '/login',
          name: 'login',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, __) => const LoginPage(),
        ),
        GoRoute(
          path: '/register',
          name: 'register',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, __) => const RegisterPage(),
        ),
      ],
    );
  }
}
