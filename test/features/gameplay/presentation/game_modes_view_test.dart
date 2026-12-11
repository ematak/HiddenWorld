import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/economy/domain/ledger_reason.dart';
import 'package:hidden_world/features/economy/domain/prices.dart';
import 'package:hidden_world/features/gameplay/domain/game_mode.dart';
import 'package:hidden_world/features/gameplay/game/scene_effects.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/scene_view.dart';
import 'package:hidden_world/features/level/domain/level.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/gameplay_harness.dart';
import '../../../helpers/level_fixtures.dart';

void main() {
  late ManualClock clock;

  setUp(() => clock = ManualClock());

  Future<void> tap(WidgetTester tester, ({double x, double y}) at) =>
      tapScene(tester, at.x, at.y);

  Future<void> advance(WidgetTester tester, Duration by) async {
    clock.advance(by);
    await pumpFrames(tester, 2);
  }

  bool acceptsTaps(WidgetTester tester) =>
      tester.widget<SceneView>(find.byType(SceneView)).acceptTaps;

  Iterable<HintMarker> hintMarkers(WidgetTester tester) => tester
      .widget<SceneView>(find.byType(SceneView))
      .game
      .world
      .children
      .whereType<HintMarker>();

  group('timed mode', () {
    // Two objects at 12 s each.
    const limit = '0:24';

    testWidgets('counts down from the level time limit', (tester) async {
      await pumpGameplay(
        tester,
        level: testLevel(),
        mode: GameMode.timed,
        clock: clock.call,
      );
      expect(find.text(limit), findsOneWidget);

      await advance(tester, const Duration(seconds: 4));
      expect(find.text('0:20'), findsOneWidget);
    });

    testWidgets('a wrong tap costs five seconds', (tester) async {
      await pumpGameplay(
        tester,
        level: testLevel(),
        mode: GameMode.timed,
        clock: clock.call,
      );

      await tap(tester, onNothing);

      expect(find.text('0:19'), findsOneWidget);
    });

    testWidgets('running out of time ends the level without a reward', (
      tester,
    ) async {
      final repository = await pumpGameplay(
        tester,
        level: testLevel(),
        mode: GameMode.timed,
        clock: clock.call,
      );
      await tap(tester, onCup);

      await advance(tester, const Duration(seconds: 25));

      expect(find.text('Süre doldu!'), findsOneWidget);
      expect(find.text('2 nesneden 1 tanesini buldun.'), findsOneWidget);
      expect(acceptsTaps(tester), isFalse);
      expect(repository.recorded, isEmpty);

      await tester.tap(find.text('Tekrar dene'));
      await pumpFrames(tester);
      expect(find.text('Süre doldu!'), findsNothing);
      expect(find.text('0 / 2'), findsOneWidget);
      expect(find.text(limit), findsOneWidget);
    });

    testWidgets('stars depend on the time left', (tester) async {
      final repository = await pumpGameplay(
        tester,
        level: testLevel(),
        mode: GameMode.timed,
        clock: clock.call,
      );

      // 9 of 24 seconds left: under half, over a quarter.
      await advance(tester, const Duration(seconds: 15));
      await tap(tester, onCup);
      await tap(tester, onKey);

      expect(find.text('Tebrikler!'), findsOneWidget);
      expect(repository.recorded.single.stars, 2);
    });
  });

  group('pause', () {
    testWidgets('stops the clock and blocks the scene', (tester) async {
      await pumpGameplay(
        tester,
        level: testLevel(),
        mode: GameMode.timed,
        clock: clock.call,
      );

      await tester.tap(find.byTooltip('Duraklat'));
      await pumpFrames(tester);
      expect(find.text('Duraklatıldı'), findsOneWidget);
      expect(acceptsTaps(tester), isFalse);

      // A long pause costs nothing.
      await advance(tester, const Duration(minutes: 5));
      await tester.tap(find.text('Devam et'));
      await pumpFrames(tester);

      expect(find.text('Duraklatıldı'), findsNothing);
      expect(find.text('0:24'), findsOneWidget);
      expect(acceptsTaps(tester), isTrue);
    });

    testWidgets('leaving the app pauses the game', (tester) async {
      await pumpGameplay(tester, level: testLevel(), clock: clock.call);

      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await pumpFrames(tester);
      expect(find.text('Duraklatıldı'), findsOneWidget);

      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await pumpFrames(tester);
      // Coming back keeps the pause until the player chooses to go on.
      expect(find.text('Duraklatıldı'), findsOneWidget);
    });
  });

  group('hints', () {
    testWidgets('a hint costs gold and rings the next object', (tester) async {
      final repository = await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        gold: 50,
      );

      await tester.tap(find.text('İpucu'));
      await pumpFrames(tester);

      expect(repository.spent, [LedgerReason.hint]);
      expect(repository.gold, 50 - Prices.hint);
      expect(sessionOf(tester).hintsUsed, 1);
      expect(hintMarkers(tester).map((m) => m.objectId), ['cup']);

      // Finding the object takes its ring away.
      await tap(tester, onCup);
      expect(hintMarkers(tester), isEmpty);
    });

    testWidgets('without enough gold nothing is charged', (tester) async {
      final repository = await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        gold: Prices.hint - 1,
      );

      await tester.tap(find.text('İpucu'));
      await pumpFrames(tester);

      expect(
        find.text('İpucu için ${Prices.hint} altın gerekiyor.'),
        findsOneWidget,
      );
      expect(repository.spent, isEmpty);
      expect(sessionOf(tester).hintsUsed, 0);
      expect(hintMarkers(tester), isEmpty);
    });
  });

  group('story mode', () {
    final storyLevel =
        testLevel(
          objects: [
            testObject(
              'cup',
              name: 'Fincan',
              left: 0.4,
              top: 0.4,
              size: 0.2,
            ).copyWith(clue: 'Çayın evi'),
            testObject('key', left: 0.2, top: 0.4, size: 0.1),
          ],
        ).copyWith(
          story: const LevelStory(
            intro: 'Kütüphanede bir sır saklı.',
            outro: 'Sır çözüldü.',
          ),
        );

    testWidgets('tells the story around a search by clues', (tester) async {
      final repository = await pumpGameplay(
        tester,
        level: storyLevel,
        mode: GameMode.story,
        clock: clock.call,
      );

      expect(find.text('Kütüphanede bir sır saklı.'), findsOneWidget);
      expect(acceptsTaps(tester), isFalse);
      // Objects are described by their clue, or their name without one.
      expect(find.text('Çayın evi'), findsOneWidget);
      expect(find.text('Object key'), findsOneWidget);

      // Reading the intro does not count as play time.
      await advance(tester, const Duration(minutes: 1));
      await tester.tap(find.text('Başla'));
      await pumpFrames(tester);
      expect(acceptsTaps(tester), isTrue);

      await advance(tester, const Duration(seconds: 7));
      await tap(tester, onCup);
      expect(find.text('Fincan'), findsOneWidget);
      await tap(tester, onKey);

      expect(find.text('Sır çözüldü.'), findsOneWidget);
      expect(find.textContaining('Süre: 0:07'), findsOneWidget);
      expect(repository.recorded, hasLength(1));
    });

    testWidgets('a level without a story plays like classic', (tester) async {
      await pumpGameplay(
        tester,
        level: testLevel(),
        mode: GameMode.story,
        clock: clock.call,
      );

      expect(find.text('Hikâye'), findsNothing);
      expect(acceptsTaps(tester), isTrue);
      expect(find.text('Fincan'), findsOneWidget);
    });
  });
}
