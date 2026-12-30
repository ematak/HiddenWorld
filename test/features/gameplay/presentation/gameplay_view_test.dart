import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/core/widgets/star_rating.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/flying_object.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/scene_view.dart';
import 'package:hidden_world/features/level/domain/level.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';
import 'package:hidden_world/features/progress/domain/level_progress.dart';
import 'package:hidden_world/features/treasure_road/domain/treasure_road.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_progress_repository.dart';
import '../../../helpers/fake_treasure_road_repository.dart';
import '../../../helpers/gameplay_harness.dart';
import '../../../helpers/level_fixtures.dart';

void main() {
  late FakeProgressRepository repository;
  late FakeTreasureRoadRepository road;

  /// Each reading of the clock is 10 seconds after the previous one.
  DateTime Function() steppingClock() {
    var now = DateTime(2026, 1, 1, 12);
    return () => now = now.add(const Duration(seconds: 10));
  }

  Future<void> pump(
    WidgetTester tester, {
    Level? of,
    LevelCatalog? catalog,
    RoadState roadAt = const RoadState(),
    Map<String, LevelProgress>? progress,
  }) async {
    road = FakeTreasureRoadRepository(state: roadAt);
    repository = await pumpGameplay(
      tester,
      level: of ?? testLevel(),
      clock: steppingClock(),
      catalog: catalog,
      road: road,
      progress: progress,
    );
  }

  Future<void> tap(WidgetTester tester, ({double x, double y}) at) =>
      tapScene(tester, at.x, at.y);

  testWidgets('shows progress and the objects to find', (tester) async {
    await pump(tester);

    expect(find.text('0 / 2'), findsOneWidget);
    expect(find.text('Fincan'), findsOneWidget);
    expect(find.text('Object key'), findsOneWidget);
  });

  testWidgets('tapping an object finds it and ticks it off', (tester) async {
    await pump(tester);

    await tap(tester, onCup);

    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  testWidgets('tapping empty space is a miss', (tester) async {
    await pump(tester);

    await tap(tester, onNothing);

    expect(find.text('0 / 2'), findsOneWidget);
    expect(sessionOf(tester).misses, 1);
  });

  testWidgets('three misses end the play and offer another go', (tester) async {
    await pump(tester);
    expect(find.bySemanticsLabel('Can: 3 / 3'), findsOneWidget);

    for (var i = 0; i < 2; i++) {
      await tap(tester, onNothing);
    }
    expect(find.bySemanticsLabel('Can: 1 / 3'), findsOneWidget);
    expect(find.text('Canın Bitti!'), findsNothing);

    await tap(tester, onNothing);

    expect(sessionOf(tester).isOutOfLives, isTrue);
    expect(find.text('Canın Bitti!'), findsOneWidget);
    expect(find.text('Baştan Başla'), findsOneWidget);
    expect(find.text('Haritaya Dön'), findsOneWidget);
  });

  group('treasure road', () {
    Future<void> loseAllLives(WidgetTester tester) async {
      for (var i = 0; i < 3; i++) {
        await tap(tester, onNothing);
      }
    }

    testWidgets('finishing a level is one step along it', (tester) async {
      await pump(tester, roadAt: const RoadState(step: 1));

      await tap(tester, onCup);
      await tap(tester, onKey);

      expect(road.state.step, 2);
    });

    testWidgets('a chest the finish reaches opens by itself', (tester) async {
      await pump(tester, roadAt: const RoadState(step: 2));

      await tap(tester, onCup);
      await tap(tester, onKey);
      expect(find.text('Tahta Sandık'), findsNothing);

      // Once the result has been seen.
      await pumpFrames(tester, 80);
      expect(find.text('Tahta Sandık'), findsOneWidget);
      expect(find.text('Topla'), findsOneWidget);
      expect(road.state.ready, isEmpty);
    });

    testWidgets('leaving at once still opens the chest first', (tester) async {
      await pump(tester, roadAt: const RoadState(step: 2));

      await tap(tester, onCup);
      await tap(tester, onKey);
      await tester.tap(find.text('Haritaya Dön'));
      await pumpFrames(tester, 30);
      expect(find.text('Tahta Sandık'), findsOneWidget);
      expect(find.text('Ana ekran'), findsNothing);

      await tester.tap(find.text('Topla'));
      await pumpFrames(tester, 10);
      expect(find.text('Ana ekran'), findsOneWidget);
      expect(road.state.ready, isEmpty);
    });

    testWidgets('out of lives, the steps at stake are named', (tester) async {
      await pump(tester, roadAt: const RoadState(step: 5));
      await loseAllLives(tester);

      expect(
        find.textContaining("Hazine Yolu'nda 2 adım geri"),
        findsOneWidget,
      );
    });

    testWidgets('starting over drops back to the last chest', (tester) async {
      await pump(tester, roadAt: const RoadState(step: 5));
      await loseAllLives(tester);

      await tester.tap(find.text('Baştan Başla'));
      await pumpFrames(tester);

      expect(road.state.step, 3);
    });

    testWidgets('leaving for home drops back too', (tester) async {
      await pump(tester, roadAt: const RoadState(step: 8));
      await loseAllLives(tester);

      await tester.tap(find.text('Haritaya Dön'));
      await pumpFrames(tester);

      expect(road.state.step, 6);
    });

    testWidgets('right on a chest, nothing is at stake', (tester) async {
      await pump(tester, roadAt: const RoadState(step: 3));
      await loseAllLives(tester);

      expect(find.textContaining('Hazine Yolu'), findsNothing);
    });
  });

  testWidgets('dragging the scene is not a tap', (tester) async {
    await pump(tester);

    await tester.drag(find.byType(SceneView), const Offset(-150, 0));
    await pumpFrames(tester);

    expect(sessionOf(tester).misses, 0);
    expect(find.text('0 / 2'), findsOneWidget);
  });

  testWidgets('classic mode has no countdown', (tester) async {
    await pump(tester);

    expect(find.byIcon(Icons.timer_outlined), findsNothing);
  });

  testWidgets('finishing saves the result and shows stars, gold and time', (
    tester,
  ) async {
    await pump(tester);

    await tap(tester, onNothing);
    await tap(tester, onCup);
    await tap(tester, onKey);

    expect(find.text('Harikasın!'), findsOneWidget);
    expect(repository.recorded, [
      const LevelReward(
        // One wrong tap costs a star.
        stars: 2,
        gold: 40,
        isFirstClear: true,
        isNewBest: true,
      ),
    ]);
    expect(tester.widget<StarRating>(find.byType(StarRating)).stars, 2);
    expect(find.text('+40 altın'), findsOneWidget);
    // Start + 3 taps, 10 s apart on the test clock.
    expect(find.textContaining('Süre: 0:30'), findsOneWidget);
    expect(find.textContaining('Hatalı dokunuş: 1'), findsOneWidget);
  });

  testWidgets('taps are ignored once the level is over', (tester) async {
    await pump(
      tester,
      of: testLevel(
        objects: [testObject('cup', left: 0.4, top: 0.4, size: 0.2)],
      ),
    );

    await tap(tester, onCup);
    expect(find.text('Harikasın!'), findsOneWidget);

    final view = tester.widget<SceneView>(find.byType(SceneView));
    expect(view.acceptTaps, isFalse);
    expect(repository.recorded, hasLength(1));
  });

  testWidgets('the last level only leads home', (tester) async {
    await pump(tester);
    await tap(tester, onCup);
    await tap(tester, onKey);

    expect(find.text('Sonraki Bölüm'), findsNothing);
    expect(find.text('Haritaya Dön'), findsOneWidget);
    expect(find.text('Tekrar oyna'), findsNothing);
  });

  testWidgets('a finished level offers the next one', (tester) async {
    await pump(
      tester,
      catalog: const LevelCatalog(
        worlds: [
          WorldEntry(
            id: testWorldId,
            title: 'Test World',
            levels: [
              LevelEntry(id: testLevelId, title: 'First', asset: 'a.json'),
              LevelEntry(id: 'lvl_two', title: 'Second', asset: 'b.json'),
            ],
          ),
        ],
      ),
    );
    await tap(tester, onCup);
    await tap(tester, onKey);

    expect(find.text('Sonraki Bölüm'), findsOneWidget);
    expect(find.text('Haritaya Dön'), findsOneWidget);
    // A finished level is not played again.
    expect(find.text('Tekrar oyna'), findsNothing);
    await tester.tap(find.text('Sonraki Bölüm'));
    await pumpFrames(tester);
    expect(find.text('Bölüm lvl_two'), findsOneWidget);
  });

  testWidgets('an old level played again leads on to where the player is', (
    tester,
  ) async {
    await pump(
      tester,
      progress: {
        for (final id in [testLevelId, 'lvl_two'])
          id: LevelProgress(levelId: id, bestStars: 3, completions: 1),
      },
      catalog: const LevelCatalog(
        worlds: [
          WorldEntry(
            id: testWorldId,
            title: 'Test World',
            levels: [
              LevelEntry(id: testLevelId, title: 'First', asset: 'a.json'),
              LevelEntry(id: 'lvl_two', title: 'Second', asset: 'b.json'),
              LevelEntry(id: 'lvl_three', title: 'Third', asset: 'c.json'),
            ],
          ),
        ],
      ),
    );
    await tap(tester, onCup);
    await tap(tester, onKey);
    await tester.tap(find.text('Sonraki Bölüm'));
    await pumpFrames(tester);
    expect(find.text('Bölüm lvl_three'), findsOneWidget);
  });

  testWidgets('a fifth level is marked as a harder one', (tester) async {
    LevelCatalog fifth(String id) => LevelCatalog(
      worlds: [
        WorldEntry(
          id: testWorldId,
          title: 'Test World',
          levels: [
            for (var i = 1; i <= 5; i++)
              LevelEntry(
                id: i == 5 ? id : 'lvl_$i',
                title: 'Level $i',
                asset: '$i.json',
              ),
          ],
        ),
      ],
    );

    await pump(tester, catalog: fifth(testLevelId));
    expect(find.text('Zorlu'), findsOneWidget);
  });

  testWidgets('a normal level carries no difficulty mark', (tester) async {
    await pump(
      tester,
      catalog: const LevelCatalog(
        worlds: [
          WorldEntry(
            id: testWorldId,
            title: 'Test World',
            levels: [
              LevelEntry(id: testLevelId, title: 'First', asset: 'a.json'),
            ],
          ),
        ],
      ),
    );
    expect(find.text('Zorlu bölüm'), findsNothing);
    expect(find.textContaining('bölüm'), findsNothing);
  });

  testWidgets('the finish card leaves out a combo that never was', (
    tester,
  ) async {
    await pump(tester);

    await tap(tester, onCup);
    await tap(tester, onKey);

    // The stepping clock puts finds 10 s or more apart.
    expect(find.text('Harikasın!'), findsOneWidget);
    expect(find.textContaining('kombo'), findsNothing);
  });

  testWidgets('a found layer flies to its card, which is ticked on landing', (
    tester,
  ) async {
    final level = testLevel();
    final cup = level.objects.first.copyWith(
      sprite: const ObjectSprite(
        asset: 'cup.png',
        left: 0.4,
        top: 0.4,
        width: 0.2,
        height: 0.2,
      ),
    );
    repository = await pumpGameplay(
      tester,
      level: level.copyWith(objects: [cup, level.objects.last]),
      clock: steppingClock(),
      objectSprites: {'cup': testSceneImage()},
    );

    await tester.tapAt(sceneToScreen(tester, onCup.x, onCup.y));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(FlyingObject), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsNothing);

    await pumpFrames(tester, 16); // 800 ms: it has landed

    expect(find.byType(FlyingObject), findsNothing);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });
}
