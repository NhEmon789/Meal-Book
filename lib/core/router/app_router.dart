import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/bazar/bazar_screen.dart';
import '../../features/duty/duty_screen.dart';
import '../../features/history/history_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/meals/meals_screen.dart';
import '../../features/members/members_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/summary/summary_screen.dart';
import 'app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/home', builder: (c, s) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/meals', builder: (c, s) => const MealsScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/bazar', builder: (c, s) => const BazarScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (c, s) => const HistoryScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: '/hisab', builder: (c, s) => const SummaryScreen()),
      GoRoute(path: '/settings', builder: (c, s) => const SettingsScreen()),
      GoRoute(path: '/members', builder: (c, s) => const MembersScreen()),
      GoRoute(path: '/duty', builder: (c, s) => const DutyScreen()),
      // পুরোনো অ্যাডমিন পেজ এখন সেটিংসে
      GoRoute(path: '/admin', redirect: (c, s) => '/settings'),
    ],
  );
});
