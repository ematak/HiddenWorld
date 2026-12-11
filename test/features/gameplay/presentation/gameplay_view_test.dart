import 'package:flame/extensions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/core/providers/clock_provider.dart';
import 'package:hidden_world/core/widgets/star_rating.dart';
import 'package:hidden_world/features/gameplay/application/game_session_notifier.dart';
import 'package:hidden_world/features/gameplay/presentation/gameplay_screen.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/scene_view.dart';
import 'package:hidden_world/features/level/domain/level.dart';
import 'package:hidden_world/features/progress/application/progress_providers.dart';
import 'package:hidden_world/features/progress/domain/level_progress.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_progress_repository.dart';
import '../../../helpers/level_fixtures.dart';

/// The game loop ticks forever, so pumpAndSettle never returns while a game
/// is on screen: pump a fixed number of frames instead.
Future<void> _pumpFrames(WidgetTester tester, [int frames = 5]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  final level = testLevel();
  late FakeProgressRepository repository;

  /// Each reading of the clock is 10 seconds after the previous one.
  DateTime Function() steppingClock() {
    var now = DateTime(2026, 1, 1, 12);
    return () => now = now.add(const Duration(seconds: 10));
  }

  Future<void> pumpGameplay(WidgetTester tester, {Level? of}) async {
    repository = FakeProgressRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          progressRepositoryProvider.overrideWithValue(repository),
          clockProvider.overrideWithValue(steppingClock()),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: GameplayView(
              level: of ?? level,
              sceneImage: testSceneImage(),
            ),
          ),
        ),
      ),
    );
    await _pumpFrames(tester);
  }

  /// Screen position of a scene point, through the live camera.
  Offset sceneToScreen(WidgetTester tester, double x, double y) {
    final game = tester.widget<SceneView>(find.byType(SceneView)).game;
    final local = game.camera.localToGlobal(Vector2(x, y));
    return tester.getTopLeft(find.byType(SceneView)) + local.toOffset();
  }

  Future<void> tapScene(WidgetTester tester, double x, double y) async {
    await tester.tapAt(sceneToScreen(tester, x, y));
    await _pumpFrames(tester);
  }

  int misses(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(GameplayView)))
          .read(gameSessionProvider(level))
          .misses;

  testWidgets('shows progress and the objects to find', (tester) async {
    await pumpGameplay(tester);

    expect(find.text('0 / 2'), findsOneWidget);
    expect(find.text('Fincan'), findsOneWidget);
    expect(find.text('Object key'), findsOneWidget);
  });

  testWidgets('tapping an object finds it and ticks it off', (tester) async {
    await pumpGameplay(tester);

    await tapScene(tester, 50, 25); // the cup

    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  testWidgets('tapping empty space is a miss', (tester) async {
    await pumpGameplay(tester);

    await tapScene(tester, 80, 10);

    expect(find.text('0 / 2'), findsOneWidget);
    expect(misses(tester), 1);
  });

  testWidgets('dragging the scene is not a tap', (tester) async {
    await pumpGameplay(tester);

    await tester.drag(find.byType(SceneView), const Offset(-150, 0));
    await _pumpFrames(tester);

    expect(misses(tester), 0);
    expect(find.text('0 / 2'), findsOneWidget);
  });

  testWidgets('finishing saves the result and shows stars, gold and time', (
    tester,
  ) async {
    await pumpGameplay(tester);

    await tapScene(tester, 80, 10); // one miss
    await tapScene(tester, 50, 25); // cup
    await tapScene(tester, 25, 22); // key

    expect(find.text('Tebrikler!'), findsOneWidget);
    expect(repository.recorded, [
      const LevelReward(
        stars: 3,
        gold: 50,
        isFirstClear: true,
        isNewBest: true,
      ),
    ]);
    expect(tester.widget<StarRating>(find.byType(StarRating)).stars, 3);
    expect(find.text('+50 altın'), findsOneWidget);
    // Start + 3 taps, 10 s apart on the test clock.
    expect(find.textContaining('Süre: 0:30'), findsOneWidget);
    expect(find.textContaining('Hatalı dokunuş: 1'), findsOneWidget);
  });

  testWidgets('replay resets the level and saves again on finishing', (
    tester,
  ) async {
    await pumpGameplay(tester);
    await tapScene(tester, 50, 25);
    await tapScene(tester, 25, 22);

    await tester.tap(find.text('Tekrar oyna'));
    await _pumpFrames(tester);

    expect(find.text('Tebrikler!'), findsNothing);
    expect(find.text('0 / 2'), findsOneWidget);
    expect(misses(tester), 0);

    await tapScene(tester, 50, 25);
    await tapScene(tester, 25, 22);
    expect(repository.recorded, hasLength(2));
    expect(repository.recorded.last.isFirstClear, isFalse);
    expect(find.text('+5 altın'), findsOneWidget);
  });

  testWidgets('taps are ignored once the level is over', (tester) async {
    await pumpGameplay(
      tester,
      of: testLevel(
        objects: [testObject('cup', left: 0.4, top: 0.4, size: 0.2)],
      ),
    );

    await tapScene(tester, 50, 25);
    expect(find.text('Tebrikler!'), findsOneWidget);

    final view = tester.widget<SceneView>(find.byType(SceneView));
    expect(view.acceptTaps, isFalse);
    expect(repository.recorded, hasLength(1));
  });
}
