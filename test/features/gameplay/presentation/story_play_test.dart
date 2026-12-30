import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/level_complete_overlay.dart';
import 'package:hidden_world/features/level/data/level_repository.dart';
import 'package:hidden_world/features/level/domain/level.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';
import 'package:hidden_world/features/progress/domain/level_progress.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/gameplay_harness.dart';
import '../../../helpers/level_fixtures.dart';

class _OneLevel implements LevelRepository {
  _OneLevel(this.level);

  final Level level;

  @override
  Future<LevelCatalog> loadCatalog() => throw UnimplementedError();

  @override
  Future<Level> loadLevel(String levelId) async => level;
}

void main() {
  // Each test loads the shipped files in its own fake time.
  setUp(rootBundle.clear);

  const story = LevelStory(
    intro: 'Burası eski bir meydan.',
    outro: 'Taş çok uzaktan geldi.',
    outroTitle: 'Dikilitaş',
    era: 'MS 390',
    builder: 'Diktiren: I. Theodosius',
    teaser: 'Bu taş nereden geldi?',
  );

  testWidgets('a level with a story tells it before the search', (
    tester,
  ) async {
    final clock = ManualClock();
    await pumpGameplay(
      tester,
      level: testLevel().copyWith(story: story),
      clock: clock.call,
    );
    expect(find.text(story.intro), findsOneWidget);
    expect(find.text('MS 390'), findsOneWidget);
    expect(find.text('Diktiren: I. Theodosius'), findsOneWidget);
    // Nothing worth knowing is given away before the end.
    expect(find.text(story.outro), findsNothing);
    await tester.tap(find.text('Başla'));
    await pumpFrames(tester);
    expect(find.text(story.intro), findsNothing);
    expect(find.text('Çay Molası'), findsNothing);
  });

  testWidgets('a hurried level with a story also says its rule', (
    tester,
  ) async {
    final clock = ManualClock();
    await pumpGameplay(
      tester,
      level: testLevel().copyWith(story: story, searchSeconds: 30),
      clock: clock.call,
    );
    expect(find.text(story.intro), findsOneWidget);
    expect(find.textContaining('30 saniye boyunca'), findsOneWidget);
  });

  testWidgets('the end of a level makes curious about the next one', (
    tester,
  ) async {
    const nextId = 'next_level';
    final next = testLevel().copyWith(id: nextId, title: 'Gizli', story: story);
    await pumpGameplay(
      tester,
      level: testLevel(),
      clock: ManualClock().call,
      levels: _OneLevel(next),
      catalog: const LevelCatalog(
        worlds: [
          WorldEntry(
            id: testWorldId,
            title: 'Test World',
            levels: [
              LevelEntry(id: testLevelId, title: 'Test', asset: 't.json'),
              LevelEntry(id: nextId, title: 'Gizli', asset: 'n.json'),
            ],
          ),
        ],
      ),
    );
    expect(find.text(story.teaser!), findsNothing);
    await tapScene(tester, onCup.x, onCup.y);
    await tapScene(tester, onKey.x, onKey.y);
    await pumpFrames(tester, 20);
    // The result comes first, on a page of its own.
    expect(find.text(story.teaser!), findsNothing);
    await tester.tap(find.text('Devam'));
    await pumpFrames(tester);
    expect(find.text('Sıradaki durak'), findsOneWidget);
    expect(find.text('MS 390'), findsOneWidget);
    // On to it at once, or to the map.
    expect(find.text('Sonraki Bölüm'), findsOneWidget);
    expect(find.text('Haritaya Dön'), findsOneWidget);
    expect(find.text(story.teaser!), findsOneWidget);
    // Its name stays a surprise.
    expect(find.text('Gizli'), findsNothing);
    // Lets the chest timer run out.
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('the end of the last level tells what comes', (tester) async {
    // Its map and the words of what comes, as shipped.
    await pumpGameplay(
      tester,
      level: testLevel().copyWith(story: story),
      clock: ManualClock().call,
      catalog: testCatalog(),
    );
    await tester.tap(find.text('Başla'));
    await pumpFrames(tester);
    await tapScene(tester, onCup.x, onCup.y);
    await tapScene(tester, onKey.x, onKey.y);
    await pumpFrames(tester, 20);
    await tester.tap(find.text('Devam'));
    await pumpFrames(tester);
    expect(find.text('Yakında'), findsOneWidget);
    expect(find.textContaining('yakında kapılarını'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('the result shows the thing worth knowing, on a small phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: LevelCompleteOverlay(
              misses: 0,
              elapsed: const Duration(seconds: 70),
              reward: Completer<LevelReward>().future,
              onExit: () {},
              onNext: () {},
              story: story,
              nextStop: (era: 'MS 390', teaser: story.teaser!, scene: 'x.jpg'),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Biliyor muydun?'), findsNothing);
    await tester.tap(find.text('Devam'));
    await tester.pump();
    expect(find.text('Biliyor muydun?'), findsOneWidget);
    expect(find.text('Dikilitaş'), findsOneWidget);
    expect(find.text(story.outro), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
