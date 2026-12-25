import 'dart:ui' as ui;

import 'package:flame/extensions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hidden_world/core/providers/clock_provider.dart';
import 'package:hidden_world/features/audio/application/game_feedback.dart';
import 'package:hidden_world/features/gameplay/application/game_session_notifier.dart';
import 'package:hidden_world/features/gameplay/domain/game_session.dart';
import 'package:hidden_world/features/gameplay/presentation/gameplay_screen.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/scene_view.dart';
import 'package:hidden_world/features/level/application/level_providers.dart';
import 'package:hidden_world/features/level/data/level_repository.dart';
import 'package:hidden_world/features/level/domain/level.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';
import 'package:hidden_world/features/monetization/application/monetization_providers.dart';
import 'package:hidden_world/features/monetization/domain/ad_service.dart';
import 'package:hidden_world/features/monetization/domain/interstitial_policy.dart';
import 'package:hidden_world/features/progress/application/progress_providers.dart';
import 'package:hidden_world/features/progress/domain/level_progress.dart';
import 'package:hidden_world/features/settings/application/settings_providers.dart';
import 'package:hidden_world/features/treasure_road/application/treasure_road_providers.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_audio_and_settings.dart';
import 'fake_progress_repository.dart';
import 'fake_treasure_road_repository.dart';
import 'level_fixtures.dart';

/// A clock that only moves when the test says so.
class ManualClock {
  ManualClock([DateTime? start]) : now = start ?? DateTime(2026, 1, 1, 12);

  DateTime now;

  DateTime call() => now;

  void advance(Duration by) => now = now.add(by);
}

/// The game loop ticks forever, so pumpAndSettle never returns while a game
/// is on screen: pump a fixed number of frames instead.
Future<void> pumpFrames(WidgetTester tester, [int frames = 5]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Shows [GameplayView] for [level] with an in-memory save holding [gold]
/// and the records of [progress]; returns that save so tests can inspect
/// it.
Future<FakeProgressRepository> pumpGameplay(
  WidgetTester tester, {
  required Level level,
  required DateTime Function() clock,
  int gold = 0,
  int freeHints = 0,
  Map<String, LevelProgress>? progress,
  FakeTreasureRoadRepository? road,
  FakeAudioPlayer? audio,
  FakeSettingsRepository? settings,
  LevelCatalog? catalog,
  LevelRepository? levels,
  Map<String, ui.Image> objectSprites = const {},
  AdService ads = const NoAdService(),
  InterstitialPolicy? interstitials,
}) async {
  final repository = FakeProgressRepository(
    gold: gold,
    hints: freeHints,
    progress: progress,
  );
  // The celebrations show their end at once when animations are turned
  // down, so a few frames show the whole result.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        progressRepositoryProvider.overrideWithValue(repository),
        treasureRoadRepositoryProvider.overrideWithValue(
          road ?? FakeTreasureRoadRepository(),
        ),
        clockProvider.overrideWithValue(clock),
        adServiceProvider.overrideWithValue(ads),
        if (interstitials != null)
          interstitialPolicyProvider.overrideWithValue(interstitials),
        audioPlayerProvider.overrideWithValue(audio ?? FakeAudioPlayer()),
        settingsRepositoryProvider.overrideWithValue(
          settings ?? FakeSettingsRepository(),
        ),
        if (levels != null) levelRepositoryProvider.overrideWithValue(levels),
        levelCatalogProvider.overrideWith(
          (ref) async => catalog ?? testCatalog(),
        ),
      ],
      // The real route shape, so leaving a finished level can be seen:
      // home shows "Ana ekran", another level "Bölüm <id>".
      child: MaterialApp.router(
        routerConfig: GoRouter(
          initialLocation: '/home/play/${level.id}',
          routes: [
            GoRoute(
              path: '/home',
              builder: (_, _) => const Text('Ana ekran'),
              routes: [
                GoRoute(
                  path: 'play/:levelId',
                  builder: (_, state) {
                    final id = state.pathParameters['levelId'];
                    if (id != level.id) return Text('Bölüm $id');
                    return Scaffold(
                      body: GameplayView(
                        level: level,
                        sceneImage: testSceneImage(),
                        objectSprites: objectSprites,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  await pumpFrames(tester);
  return repository;
}

/// Screen position of a scene point, through the live camera.
Offset sceneToScreen(WidgetTester tester, double x, double y) {
  final game = tester.widget<SceneView>(find.byType(SceneView)).game;
  final local = game.camera.localToGlobal(Vector2(x, y));
  return tester.getTopLeft(find.byType(SceneView)) + local.toOffset();
}

Future<void> tapScene(WidgetTester tester, double x, double y) async {
  await tester.tapAt(sceneToScreen(tester, x, y));
  await pumpFrames(tester);
}

/// The live session of the [GameplayView] on screen.
GameSession sessionOf(WidgetTester tester) {
  final view = tester.widget<GameplayView>(find.byType(GameplayView));
  return ProviderScope.containerOf(tester.element(find.byType(GameplayView)))
      .read(gameSessionProvider(view.level));
}

/// In the test level (100 x 50 px): the cup and the key.
const ({double x, double y}) onCup = (x: 50, y: 25);
const ({double x, double y}) onKey = (x: 25, y: 22);
const ({double x, double y}) onNothing = (x: 80, y: 10);
