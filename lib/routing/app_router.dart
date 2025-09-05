import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/home/home_screen.dart';
import '../features/home/new_match/new_match_screen.dart';
import '../features/home/new_match/single_setup_page.dart';
import '../features/home/new_match/double_setup_page.dart';
import '../features/history/history_screen.dart';
import '../features/history/match_detail_screen.dart';
import '../features/players/players_screen.dart';
import '../features/players/edit_player_screen.dart';
import '../features/settings/settings_screen.dart';
import '../match/scoring/scoring_screen.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'new-match',
                    builder: (context, state) => const NewMatchScreen(),
                    routes: [
                      GoRoute(
                        path: 'single-setup',
                        builder: (context, state) {
                          final extra = state.extra as Map<String, dynamic>;
                          return SingleSetupPage(matchConfig: extra);
                        },
                      ),
                      GoRoute(
                        path: 'double-setup',
                        builder: (context, state) {
                          final extra = state.extra as Map<String, dynamic>;
                          return DoubleSetupPage(matchConfig: extra);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (context, state) => const HistoryScreen(),
                routes: [
                  GoRoute(
                    path: 'match/:id',
                    builder: (context, state) {
                      final matchId = int.parse(state.pathParameters['id']!);
                      return MatchDetailScreen(matchId: matchId);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/players',
                builder: (context, state) => const PlayersScreen(),
                routes: [
                  GoRoute(
                    path: 'edit/:id',
                    builder: (context, state) {
                      final playerId = state.pathParameters['id'] == 'new'
                          ? null
                          : int.parse(state.pathParameters['id']!);
                      return EditPlayerScreen(playerId: playerId);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/scoring',
        builder: (context, state) {
          final matchData = state.extra as Map<String, dynamic>;
          return ScoringScreen(matchData: matchData);
        },
      ),
    ],
  );
});

class MainScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainScaffold({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'ホーム',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: '以前の試合',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: '保存した選手',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: '設定',
          ),
        ],
      ),
    );
  }
}