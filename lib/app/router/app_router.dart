import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/gameplay/domain/game_mode.dart';
import '../../features/gameplay/presentation/gameplay_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/world_map/presentation/level_select_screen.dart';
import 'app_routes.dart';

/// Routes are nested so the system back button walks
/// level -> level select -> home naturally.
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: AppRoutes.home,
        builder: (_, _) => const HomeScreen(),
        routes: [
          GoRoute(path: 'settings', builder: (_, _) => const SettingsScreen()),
          GoRoute(
            path: 'worlds/:worldId',
            builder: (_, state) =>
                LevelSelectScreen(worldId: state.pathParameters['worldId']!),
            routes: [
              GoRoute(
                path: 'levels/:levelId',
                builder: (_, state) => GameplayScreen(
                  levelId: state.pathParameters['levelId']!,
                  // An unknown mode (old link, typo) falls back to classic.
                  mode:
                      GameMode.fromId(state.uri.queryParameters['mode']) ??
                      GameMode.classic,
                ),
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
              child: const Text('Ana menü'),
            ),
          ],
        ),
      ),
    );
  }
}
