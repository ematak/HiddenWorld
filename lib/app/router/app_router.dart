import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/home/presentation/home_screen.dart';
import '../../features/mini_games/domain/mini_games.dart';
import '../../features/mini_games/presentation/daily_puzzle_screen.dart';
import '../../features/mini_games/presentation/memory_game_screen.dart';
import '../../features/mini_games/presentation/mini_games_screen.dart';
import '../../features/mini_games/presentation/mini_play_screen.dart';
import '../../features/mini_games/presentation/missing_object_screen.dart';
import '../../features/mini_games/presentation/shadow_match_screen.dart';
import '../../features/mini_games/presentation/sudoku_screen.dart';
import '../../features/mini_games/presentation/treasure_hunt_screen.dart';
import '../../features/mini_games/presentation/word_game_screen.dart';
import '../../features/monetization/presentation/store_screen.dart';
import '../../features/plays/presentation/level_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/treasure_road/presentation/treasure_road_screen.dart';
import '../../features/treasures/presentation/museum_screen.dart';
import 'app_routes.dart';
import 'main_shell.dart';

/// The store, home and settings are tabs under one bar that stays put; a
/// level and the treasure road cover the whole screen, bar and all, and the
/// system back button walks from them back to home.
final appRouterProvider = Provider<GoRouter>((ref) {
  final root = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: root,
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainShell(shell: shell),
        branches: [
          // Built up front, so the first visit to a tab does not stall.
          StatefulShellBranch(
            preload: true,
            routes: [
              GoRoute(
                path: AppRoutes.store,
                builder: (_, _) => const StoreScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, _) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'road',
                    parentNavigatorKey: root,
                    builder: (_, _) => const TreasureRoadScreen(),
                  ),
                  GoRoute(
                    path: 'museum',
                    parentNavigatorKey: root,
                    builder: (_, _) => const MuseumScreen(),
                  ),
                  GoRoute(
                    path: 'games',
                    parentNavigatorKey: root,
                    builder: (_, _) => const MiniGamesScreen(),
                    routes: [
                      GoRoute(
                        path: 'daily',
                        parentNavigatorKey: root,
                        builder: (_, _) => const DailyPuzzleScreen(),
                      ),
                      GoRoute(
                        path: 'memory',
                        parentNavigatorKey: root,
                        builder: (_, _) => const MemoryGameScreen(),
                      ),
                      GoRoute(
                        path: 'words',
                        parentNavigatorKey: root,
                        builder: (_, _) => const WordGameScreen(),
                      ),
                      GoRoute(
                        path: 'sudoku',
                        parentNavigatorKey: root,
                        builder: (_, _) => const SudokuScreen(),
                      ),
                      GoRoute(
                        path: 'missing',
                        parentNavigatorKey: root,
                        builder: (_, _) => const MissingObjectScreen(),
                      ),
                      GoRoute(
                        path: 'treasure',
                        parentNavigatorKey: root,
                        builder: (_, _) => const TreasureHuntScreen(),
                      ),
                      GoRoute(
                        path: 'shadows',
                        parentNavigatorKey: root,
                        builder: (_, _) => const ShadowMatchScreen(),
                      ),
                      GoRoute(
                        path: 'puzzle',
                        parentNavigatorKey: root,
                        builder: (_, _) =>
                            const MiniPlayScreen(game: MiniGame.puzzle),
                      ),
                      GoRoute(
                        path: 'tiles',
                        parentNavigatorKey: root,
                        builder: (_, _) =>
                            const MiniPlayScreen(game: MiniGame.tiles),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'play/:levelId',
                    parentNavigatorKey: root,
                    builder: (_, state) {
                      final id = state.pathParameters['levelId']!;
                      // One level leads to the next: each a fresh screen.
                      return LevelScreen(key: ValueKey(id), levelId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            preload: true,
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (_, _) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (_, state) => _RouteNotFoundScreen(location: state.uri.path),
  );
  ref.onDispose(router.dispose);
  return router;
});

class _RouteNotFoundScreen extends StatelessWidget {
  const _RouteNotFoundScreen({required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sayfa bulunamadı')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(location),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Haritaya Dön'),
            ),
          ],
        ),
      ),
    );
  }
}
