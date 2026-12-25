import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/core/widgets/game_ui.dart';
import 'package:hidden_world/features/economy/domain/prices.dart';
import 'package:hidden_world/features/gameplay/game/scene_effects.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/hint_spotlight.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/hud_controls.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/scene_view.dart';
import 'package:hidden_world/features/monetization/presentation/store_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_monetization.dart';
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

  group('pause', () {
    testWidgets('stops the clock and blocks the scene', (tester) async {
      await pumpGameplay(tester, level: testLevel(), clock: clock.call);

      await tester.tap(find.byTooltip('Duraklat'));
      await pumpFrames(tester);
      expect(find.text('Çay Molası'), findsOneWidget);
      expect(acceptsTaps(tester), isFalse);

      // A long pause costs nothing.
      await advance(tester, const Duration(minutes: 5));
      await tester.tap(find.text('Devam Et'));
      await pumpFrames(tester);

      expect(find.text('Çay Molası'), findsNothing);
      expect(sessionOf(tester).activeTimeAt(clock.call()), Duration.zero);
      expect(acceptsTaps(tester), isTrue);
    });

    testWidgets('the game loop rests while paused', (tester) async {
      await pumpGameplay(tester, level: testLevel(), clock: clock.call);
      final game = tester.widget<SceneView>(find.byType(SceneView)).game;
      expect(game.paused, isFalse);

      await tester.tap(find.byTooltip('Duraklat'));
      await pumpFrames(tester);
      expect(game.paused, isTrue);

      await tester.tap(find.text('Devam Et'));
      await pumpFrames(tester);
      expect(game.paused, isFalse);
    });

    testWidgets('leaving the app pauses the game', (tester) async {
      await pumpGameplay(tester, level: testLevel(), clock: clock.call);

      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await pumpFrames(tester);
      expect(find.text('Çay Molası'), findsOneWidget);

      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await pumpFrames(tester);
      // Coming back keeps the pause until the player chooses to go on.
      expect(find.text('Çay Molası'), findsOneWidget);
    });
  });

  group('tour', () {
    testWidgets('the binoculars start and stop a tour of the scene', (
      tester,
    ) async {
      await pumpGameplay(tester, level: testLevel(), clock: clock.call);
      final game = tester.widget<SceneView>(find.byType(SceneView)).game;
      final start = game.zoom;

      await tester.tap(find.byTooltip('Sahneyi gez'));
      await pumpFrames(tester, 12);
      expect(game.touring.value, isTrue);
      expect(game.zoom, greaterThan(start));

      await tester.tap(find.byTooltip('Gezmeyi bitir'));
      await pumpFrames(tester, 20);
      expect(game.touring.value, isFalse);
      expect(game.zoom, closeTo(start, 1e-4));
      // Free: the tour is a way to look, not a hint.
      expect(sessionOf(tester).hintsUsed, 0);
    });
  });

  group('whole scene', () {
    testWidgets('its button shows only while zoomed in, and zooms out', (
      tester,
    ) async {
      await pumpGameplay(tester, level: testLevel(), clock: clock.call);
      final game = tester.widget<SceneView>(find.byType(SceneView)).game;
      final start = game.zoom;
      bool shown() => tester
          .widget<WholeSceneButton>(find.byType(WholeSceneButton))
          .visible;
      expect(shown(), isFalse);

      game.zoomBy(2, game.size / 2);
      await pumpFrames(tester, 12);
      expect(shown(), isTrue);

      await tester.tap(find.byTooltip('Tüm sahneyi göster'));
      await pumpFrames(tester, 20);
      expect(game.zoom, closeTo(start, 1e-4));
      expect(shown(), isFalse);
      // The tap was no miss.
      expect(sessionOf(tester).misses, 0);
    });
  });

  group('hints', () {
    testWidgets('a held hint is used and rings the next object', (
      tester,
    ) async {
      final repository = await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        gold: 50,
        freeHints: 2,
      );
      // The hints held, on the button's corner.
      expect(find.text('2'), findsOneWidget);

      await tester.tap(find.byTooltip('İpucu'));
      await pumpFrames(tester);

      expect(repository.spent, ['free_hint']);
      expect(repository.gold, 50);
      expect(find.text('1'), findsOneWidget);
      expect(sessionOf(tester).hintsUsed, 1);
      expect(hintMarkers(tester).map((m) => m.objectId), ['cup']);

      // Finding the object takes its ring away.
      await tap(tester, onCup);
      expect(hintMarkers(tester), isEmpty);
    });

    testWidgets('a hint opens the magnifier, which closes by itself', (
      tester,
    ) async {
      await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        freeHints: 3,
      );

      await tester.tap(find.byTooltip('İpucu'));
      await pumpFrames(tester);
      expect(find.byType(HintSpotlight), findsOneWidget);

      await tester.pump(HintSpotlight.defaultDuration);
      await pumpFrames(tester);
      expect(find.byType(HintSpotlight), findsNothing);
      // The ring stays a while after the magnifier.
      expect(hintMarkers(tester).map((m) => m.objectId), ['cup']);
    });

    testWidgets('the view zooms back out when the magnifier closes', (
      tester,
    ) async {
      await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        freeHints: 3,
      );
      final game = tester.widget<SceneView>(find.byType(SceneView)).game;
      final start = game.zoom;

      await tester.tap(find.byTooltip('İpucu'));
      await pumpFrames(tester, 12);
      expect(game.zoom, greaterThan(start));

      await tester.pump(HintSpotlight.defaultDuration);
      await pumpFrames(tester, 20);
      expect(game.zoom, closeTo(start, 1e-4));
    });

    testWidgets('finding the hinted object closes the magnifier', (
      tester,
    ) async {
      await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        freeHints: 3,
      );

      await tester.tap(find.byTooltip('İpucu'));
      await pumpFrames(tester);
      // Taps go through the magnifier to the object under it.
      await tap(tester, onCup);
      expect(find.byType(HintSpotlight), findsNothing);
      expect(sessionOf(tester).foundCount, 1);
    });

    testWidgets('asking again for the same object costs nothing', (
      tester,
    ) async {
      final repository = await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        freeHints: 3,
      );

      await tester.tap(find.byTooltip('İpucu'));
      await pumpFrames(tester);
      await tester.pump(HintSpotlight.defaultDuration);
      await tester.tap(find.byTooltip('İpucu'));
      await pumpFrames(tester);

      expect(repository.spent, ['free_hint']);
      expect(sessionOf(tester).hintsUsed, 1);
      expect(find.byType(HintSpotlight), findsOneWidget);
    });

    testWidgets('the badge is part of the button', (tester) async {
      final repository = await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        freeHints: 1,
      );

      // Top right: on the badge, off the round button.
      await tester.tapAt(
        tester.getTopRight(find.byType(HintButton)) + const Offset(-4, 4),
      );
      await pumpFrames(tester);

      expect(repository.spent, ['free_hint']);
    });

    testWidgets('with no hints a window offers more; closed, it gives none', (
      tester,
    ) async {
      final repository = await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        gold: 100,
      );
      expect(find.text('+'), findsOneWidget);

      await tester.tap(find.byTooltip('İpucu'));
      await pumpFrames(tester);
      expect(find.text('İpucun kalmadı'), findsOneWidget);
      // The play waits under the window.
      expect(sessionOf(tester).isPaused, isTrue);

      await tester.tap(find.text('Vazgeç'));
      await pumpFrames(tester);

      expect(find.text('İpucun kalmadı'), findsNothing);
      expect(repository.spent, isEmpty);
      expect(sessionOf(tester).hintsUsed, 0);
      expect(sessionOf(tester).isPaused, isFalse);
      expect(hintMarkers(tester), isEmpty);
    });

    testWidgets('one hint is bought with gold and used at once', (
      tester,
    ) async {
      final repository = await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        gold: Prices.hint,
      );

      await tester.tap(find.byTooltip('İpucu'));
      await pumpFrames(tester);
      await tester.tap(find.bySemanticsLabel('Altınla al: 1 ipucu'));
      await pumpFrames(tester);

      expect(repository.spent, ['hint']);
      expect(repository.gold, 0);
      expect(repository.hints, 0);
      expect(sessionOf(tester).hintsUsed, 1);
      expect(hintMarkers(tester).map((m) => m.objectId), ['cup']);
    });

    testWidgets('a pack is bought with gold and one of it used at once', (
      tester,
    ) async {
      final repository = await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        gold: 500,
      );

      await tester.tap(find.byTooltip('İpucu'));
      await pumpFrames(tester);
      await tester.tap(
        find.bySemanticsLabel('Paket al: ${Prices.hintPackSize} ipucu'),
      );
      await pumpFrames(tester);

      expect(repository.spent, ['hint_pack', 'free_hint']);
      expect(repository.gold, 500 - Prices.hintPack);
      expect(repository.hints, Prices.hintPackSize - 1);
      expect(find.text('${Prices.hintPackSize - 1}'), findsOneWidget);
      expect(sessionOf(tester).hintsUsed, 1);
      expect(hintMarkers(tester).map((m) => m.objectId), ['cup']);
    });

    testWidgets('without enough gold the pack cannot be chosen', (
      tester,
    ) async {
      final repository = await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        gold: Prices.hintPack - 1,
      );

      await tester.tap(find.byTooltip('İpucu'));
      await pumpFrames(tester);
      // Enough for one hint: no word of the store yet.
      expect(find.text('Mağazaya Git'), findsNothing);
      await tester.tap(
        find.bySemanticsLabel('Paket al: ${Prices.hintPackSize} ipucu'),
      );
      await pumpFrames(tester);

      expect(find.text('İpucun kalmadı'), findsOneWidget);
      expect(find.text('Mağazaya Git'), findsOneWidget);
      expect(repository.spent, isEmpty);
      expect(sessionOf(tester).hintsUsed, 0);
    });

    testWidgets('with too little gold the store opens over the level', (
      tester,
    ) async {
      await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        gold: Prices.hint - 1,
      );

      await tester.tap(find.byTooltip('İpucu'));
      await pumpFrames(tester);
      expect(find.textContaining('Altının yetmiyor'), findsOneWidget);
      await tester.tap(find.text('Mağazaya Git'));
      await pumpFrames(tester, 20);
      expect(find.byType(StoreScreen), findsOneWidget);

      // Back from the store: the window again, the level still under it.
      await tester.tap(find.byType(ArtBackButton));
      await pumpFrames(tester, 20);
      expect(find.byType(StoreScreen), findsNothing);
      expect(find.text('İpucun kalmadı'), findsOneWidget);
      expect(sessionOf(tester).isPaused, isTrue);
    });

    testWidgets('a watched ad gives one hint', (tester) async {
      final ads = FakeAdService();
      final repository = await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        ads: ads,
      );

      await tester.tap(find.byTooltip('İpucu'));
      await pumpFrames(tester);
      await tester.tap(find.bySemanticsLabel('Reklam izle: 1 ipucu'));
      await pumpFrames(tester);

      expect(ads.rewardedShown, 1);
      expect(repository.spent, isEmpty);
      expect(sessionOf(tester).hintsUsed, 1);
      expect(hintMarkers(tester).map((m) => m.objectId), ['cup']);
      // The game goes on after the ad.
      expect(acceptsTaps(tester), isTrue);
    });

    testWidgets('an ad closed early gives no hint', (tester) async {
      final ads = FakeAdService(rewards: false);
      await pumpGameplay(
        tester,
        level: testLevel(),
        clock: clock.call,
        ads: ads,
      );

      await tester.tap(find.byTooltip('İpucu'));
      await pumpFrames(tester);
      await tester.tap(find.bySemanticsLabel('Reklam izle: 1 ipucu'));
      await pumpFrames(tester);

      expect(ads.rewardedShown, 1);
      expect(sessionOf(tester).hintsUsed, 0);
      expect(hintMarkers(tester), isEmpty);
      expect(acceptsTaps(tester), isTrue);
    });
  });
}
