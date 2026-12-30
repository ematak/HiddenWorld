import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/audio/application/game_feedback.dart';
import 'package:hidden_world/features/audio/domain/sound.dart';
import 'package:hidden_world/features/gameplay/application/scene_image_provider.dart';
import 'package:hidden_world/features/gameplay/presentation/gameplay_screen.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/golden_butterfly.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/level_complete_overlay.dart';
import 'package:hidden_world/features/level/application/level_providers.dart';
import 'package:hidden_world/features/level/domain/level.dart';
import 'package:hidden_world/features/plays/presentation/play_shell.dart';
import 'package:hidden_world/features/progress/application/progress_providers.dart';
import 'package:hidden_world/features/progress/domain/level_progress.dart';
import 'package:hidden_world/features/settings/application/settings_providers.dart';
import 'package:hidden_world/features/treasure_road/application/treasure_road_providers.dart';
import 'package:hidden_world/features/treasures/application/treasure_providers.dart';
import 'package:hidden_world/features/treasures/domain/treasure.dart';
import 'package:hidden_world/features/treasures/presentation/museum_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_audio_and_settings.dart';
import '../../helpers/fake_progress_repository.dart';
import '../../helpers/fake_treasure_road_repository.dart';

/// Where to write pictures of the screens; empty writes none.
const _shots = String.fromEnvironment('SHOTS');

void main() {
  final page = GlobalKey();
  late FakeProgressRepository save;
  late ProviderContainer container;
  late Treasures treasures;

  setUp(rootBundle.clear);

  Future<void> settle(WidgetTester tester, [int times = 8]) async {
    for (var i = 0; i < times; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> shot(WidgetTester tester, String name) async {
    if (_shots.isEmpty) return;
    await tester.runAsync(() async {
      final image =
          await (page.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary)
              .toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_shots/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  /// A save with [finished] levels, and the treasures loaded.
  Future<void> prepare(
    WidgetTester tester,
    Iterable<String> Function(Treasures treasures) finished,
  ) async {
    tester.view.physicalSize = const Size(393, 820);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    save = FakeProgressRepository();
    container = ProviderContainer(
      overrides: [
        progressRepositoryProvider.overrideWithValue(save),
        treasureRoadRepositoryProvider.overrideWithValue(
          FakeTreasureRoadRepository(),
        ),
        audioPlayerProvider.overrideWithValue(FakeAudioPlayer()),
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
      ],
    );
    addTearDown(container.dispose);
    await tester.runAsync(() async {
      if (_shots.isNotEmpty) {
        await (FontLoader(
          'Nunito',
        )..addFont(rootBundle.load('assets/fonts/Nunito.ttf'))).load();
      }
      treasures = await container.read(treasuresProvider.future);
    });
    for (final id in finished(treasures)) {
      save.progress[id] = LevelProgress(
        levelId: id,
        bestStars: 3,
        completions: 1,
      );
    }
  }

  Future<void> show(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: RepaintBoundary(
          key: page,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(fontFamily: 'Nunito'),
            home: screen,
          ),
        ),
      ),
    );
    await settle(tester);
  }

  Widget ending(TreasureFind find) => Scaffold(
    body: LevelCompleteOverlay(
      misses: 0,
      elapsed: const Duration(minutes: 2),
      reward: Future.value(
        const LevelReward(
          stars: 3,
          gold: 60,
          isFirstClear: true,
          isNewBest: true,
        ),
      ),
      onExit: () {},
      onNext: () {},
      story: const LevelStory(intro: '', outro: 'Bir bilgi.'),
      find: find,
    ),
  );

  testWidgets('the end of a level shows the new piece before the way out', (
    tester,
  ) async {
    await prepare(tester, (_) => const []);
    final first = treasures.all.first;
    await show(
      tester,
      ending(treasures.findAt(first.levels[2], first.levels.take(2).toSet())!),
    );
    expect(find.text('Haritaya Dön'), findsNothing);
    await tester.tap(find.text('Devam'));
    await tester.pump(const Duration(milliseconds: 500));
    await shot(tester, 'piece_flying');
    await settle(tester);
    expect(find.text('Yeni Parça!'), findsOneWidget);
    expect(find.text('3 / 6 parça'), findsOneWidget);
    expect(find.text(first.clues[2]), findsOneWidget);
    expect(find.text('Haritaya Dön'), findsOneWidget);
    await shot(tester, 'piece');
    await tester.tap(find.text('Devam'));
    await settle(tester, 2);
    expect(find.text('Biliyor muydun?'), findsOneWidget);
    expect(find.text('Sonraki Bölüm'), findsOneWidget);
  });

  testWidgets('the very last piece makes the medallion whole', (tester) async {
    await prepare(tester, (_) => const []);
    final levels = treasures.all.expand((t) => t.levels).toList();
    final last = treasures.findAt(
      levels.last,
      levels.toSet()..remove(levels.last),
    )!;
    await show(tester, ending(last.paid(last.treasure.prize(60))));
    await tester.tap(find.text('Devam'));
    await settle(tester);
    expect(find.text('Eser Tamam!'), findsOneWidget);
    expect(find.text('+160 altın'), findsOneWidget);
    await shot(tester, 'treasure_whole');
    await tester.tap(find.text('Devam'));
    await settle(tester);
    expect(
      find.text(treasures.stories.single.medallion.ending),
      findsOneWidget,
    );
    await shot(tester, 'medallion');
  });

  testWidgets('the museum shows what is found, and tells of it', (
    tester,
  ) async {
    await prepare(
      tester,
      (t) => t.all.expand((treasure) => treasure.levels).take(15),
    );
    await show(tester, const MuseumScreen());
    expect(find.text('2 / 11 eser'), findsOneWidget);
    expect(find.text('Laleli Tabak'), findsOneWidget);
    expect(find.text('3 / 6 parça'), findsOneWidget);
    await shot(tester, 'museum');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await settle(tester);
    await shot(tester, 'museum_lower');
    expect(find.text('???'), findsWidgets);
    await tester.tap(find.text('Yarışçının Kalkanı'));
    await settle(tester);
    expect(find.textContaining('3. '), findsOneWidget);
    expect(find.textContaining('4. '), findsNothing);
    expect(find.text('Bu eser oyunumuz için hayal edildi.'), findsOneWidget);
    await shot(tester, 'museum_story');
  });

  testWidgets('the golden butterfly is caught once in a search', (
    tester,
  ) async {
    await prepare(tester, (t) => t.all.first.levels.take(4));
    const id = 't04d';
    late Level level;
    await tester.runAsync(() async {
      container
        ..listen(levelProvider(id), (_, _) {})
        ..listen(levelProgressProvider, (_, _) {});
      level = await container.read(levelProvider(id).future);
      container
        ..listen(sceneImageProvider(level.scene.asset), (_, _) {})
        ..listen(objectSpritesProvider(level), (_, _) {});
      await container.read(sceneImageProvider(level.scene.asset).future);
      await container.read(objectSpritesProvider(level).future);
    });
    await show(tester, const GameplayScreen(levelId: id));
    // The fifth level is no finale.
    expect(find.text('Final Bölümü'), findsNothing);
    await tester.tap(find.text('Başla'));
    await settle(tester, 2);
    expect(find.bySemanticsLabel('Altın kelebek'), findsNothing);
    for (var i = 0; i < GoldenButterflyRules.firstAfter + 1; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await settle(tester, 2);
    expect(find.bySemanticsLabel('Altın kelebek'), findsOneWidget);
    await shot(tester, 'butterfly');
    await tester.tap(find.bySemanticsLabel('Altın kelebek'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(save.gold, GoldenButterflyRules.gold);
    expect(find.textContaining('Altın Kelebek!'), findsOneWidget);
    await shot(tester, 'butterfly_caught');
    // No miss, and it does not come back.
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.bySemanticsLabel('Altın kelebek'), findsNothing);
    expect(save.gold, GoldenButterflyRules.gold);
  });

  testWidgets(
    'the last level of a place opens as a finale and pays its prize',
    (tester) async {
      const id = 't04a_differences';
      await prepare(tester, (t) => t.all.first.levels.take(5));
      await tester.runAsync(() async {
        container
          ..listen(levelProvider(id), (_, _) {})
          ..listen(levelProgressProvider, (_, _) {});
        final level = await container.read(levelProvider(id).future);
        container
          ..listen(sceneImageProvider(level.scene.asset), (_, _) {})
          ..listen(objectSpritesProvider(level), (_, _) {});
        await container.read(sceneImageProvider(level.scene.asset).future);
        await container.read(objectSpritesProvider(level).future);
      });
      await show(
        tester,
        PlayShell(
          levelId: id,
          rule: '',
          music: Music.search,
          builder: (_, parts) => Center(
            child: TextButton(
              onPressed: () => parts.onDone(stars: 3, misses: 0),
              child: const Text('Bitir'),
            ),
          ),
        ),
      );
      expect(find.text('Final Bölümü'), findsOneWidget);
      await shot(tester, 'finale');
      await tester.tap(find.text('Başla'));
      await settle(tester, 1);
      await tester.tap(find.text('Bitir'));
      await settle(tester);
      final paid = save.recorded.single.gold;
      // The level's gold twice, and the chest.
      expect(save.gold, 2 * paid + Treasure.chestGold);
      expect(save.hints, Treasure.chestHints);
      await tester.tap(find.text('Devam'));
      await settle(tester);
      expect(find.text('Eser Tamam!'), findsOneWidget);
      expect(find.text('+${paid + Treasure.chestGold} altın'), findsOneWidget);
      await shot(tester, 'finale_end');
    },
  );
}
