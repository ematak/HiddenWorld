import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/core/widgets/star_rating.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/scene_view.dart';
import 'package:hidden_world/features/level/domain/level.dart';
import 'package:hidden_world/features/progress/domain/level_progress.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_progress_repository.dart';
import '../../../helpers/gameplay_harness.dart';
import '../../../helpers/level_fixtures.dart';

void main() {
  late FakeProgressRepository repository;

  /// Each reading of the clock is 10 seconds after the previous one.
  DateTime Function() steppingClock() {
    var now = DateTime(2026, 1, 1, 12);
    return () => now = now.add(const Duration(seconds: 10));
  }

  Future<void> pump(WidgetTester tester, {Level? of}) async {
    repository = await pumpGameplay(
      tester,
      level: of ?? testLevel(),
      clock: steppingClock(),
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
    await pump(tester);
    await tap(tester, onCup);
    await tap(tester, onKey);

    await tester.tap(find.text('Tekrar oyna'));
    await pumpFrames(tester);

    expect(find.text('Tebrikler!'), findsNothing);
    expect(find.text('0 / 2'), findsOneWidget);
    expect(sessionOf(tester).misses, 0);

    await tap(tester, onCup);
    await tap(tester, onKey);
    expect(repository.recorded, hasLength(2));
    expect(repository.recorded.last.isFirstClear, isFalse);
    expect(find.text('+5 altın'), findsOneWidget);
  });

  testWidgets('taps are ignored once the level is over', (tester) async {
    await pump(
      tester,
      of: testLevel(
        objects: [testObject('cup', left: 0.4, top: 0.4, size: 0.2)],
      ),
    );

    await tap(tester, onCup);
    expect(find.text('Tebrikler!'), findsOneWidget);

    final view = tester.widget<SceneView>(find.byType(SceneView));
    expect(view.acceptTaps, isFalse);
    expect(repository.recorded, hasLength(1));
  });
}
