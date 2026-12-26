import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/audio/application/game_feedback.dart';
import 'package:hidden_world/features/audio/domain/sound.dart';
import 'package:hidden_world/features/gameplay/application/scene_image_provider.dart';
import 'package:hidden_world/features/level/application/level_providers.dart';
import 'package:hidden_world/features/level/data/level_repository.dart';
import 'package:hidden_world/features/monetization/application/monetization_providers.dart';
import 'package:hidden_world/features/plays/domain/differences.dart';
import 'package:hidden_world/features/plays/domain/relic_tiles.dart';
import 'package:hidden_world/features/plays/domain/swap_puzzle.dart';
import 'package:hidden_world/features/plays/presentation/differences_screen.dart';
import 'package:hidden_world/features/plays/presentation/play_shell.dart';
import 'package:hidden_world/features/plays/presentation/relic_tiles_screen.dart';
import 'package:hidden_world/features/plays/presentation/relics.dart';
import 'package:hidden_world/features/plays/presentation/swap_puzzle_screen.dart';
import 'package:hidden_world/features/progress/application/progress_providers.dart';
import 'package:hidden_world/features/settings/application/settings_providers.dart';
import 'package:hidden_world/features/treasure_road/application/treasure_road_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_audio_and_settings.dart';
import '../../helpers/fake_monetization.dart';
import '../../helpers/fake_progress_repository.dart';
import '../../helpers/fake_treasure_road_repository.dart';

/// Where to write pictures of the screens; empty writes none.
const _shots = String.fromEnvironment('SHOTS');

void main() {
  final page = GlobalKey();
  late FakeAudioPlayer audio;
  late FakeAdService ads;
  late FakeProgressRepository progress;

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

  Future<void> settle(WidgetTester tester, [int times = 6]) async {
    for (var i = 0; i < times; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  /// Opens [screen] with the shipped level [levelId], past its first card.
  Future<void> open(WidgetTester tester, Widget screen, String levelId) async {
    tester.view.physicalSize = const Size(393, 820);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        progressRepositoryProvider.overrideWithValue(
          progress = FakeProgressRepository(),
        ),
        treasureRoadRepositoryProvider.overrideWithValue(
          FakeTreasureRoadRepository(),
        ),
        audioPlayerProvider.overrideWithValue(audio = FakeAudioPlayer()),
        adServiceProvider.overrideWithValue(ads = FakeAdService()),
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
      final level = await container.read(levelProvider(levelId).future);
      container
        ..listen(sceneImageProvider(level.scene.asset), (_, _) {})
        ..listen(objectSpritesProvider(level), (_, _) {})
        ..listen(levelProvider(levelId), (_, _) {});
      await container.read(sceneImageProvider(level.scene.asset).future);
      await container.read(objectSpritesProvider(level).future);
      if (screen is DifferencesScreen) {
        for (final asset in [
          screen.pictures.picture,
          screen.pictures.changed,
        ]) {
          container.listen(sceneImageProvider(asset), (_, _) {});
          await container.read(sceneImageProvider(asset).future);
        }
      }
      if (screen is RelicTilesScreen) {
        container.listen(relicArtProvider, (_, _) {});
        await container.read(relicArtProvider.future);
      }
    });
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
    await shot(tester, '${levelId}_1');
    await tester.tap(find.text('Başla'));
    await settle(tester);
    await shot(tester, '${levelId}_2');
  }

  testWidgets('differences: a hint marks one, a wrong tap costs a life', (
    tester,
  ) async {
    final catalog = await tester.runAsync(
      AssetLevelRepository(bundle: rootBundle).loadCatalog,
    );
    await open(
      tester,
      DifferencesScreen(
        levelId: 't02a',
        pictures: catalog!.levelById('t02a_differences')!.differences!,
        random: math.Random(3),
      ),
      't02a',
    );
    expect(find.text('0 / 10'), findsOneWidget);
    expect(find.bySemanticsLabel('Can: 5 / 5'), findsOneWidget);
    // One picture under the other, the same size.
    final top = tester.getRect(find.byType(InteractiveViewer).first);
    final bottom = tester.getRect(find.byType(InteractiveViewer).last);
    expect(top.height, closeTo(bottom.height, 0.01));
    expect(top.bottom, lessThan(bottom.top));
    expect(bottom.bottom, lessThanOrEqualTo(820));

    await tester.tap(find.byTooltip('İpucu'));
    await settle(tester);
    // Marked in both; a tap there finds it.
    expect(find.byType(PlayRing), findsNWidgets(2));
    await tester.tapAt(tester.getCenter(find.byType(PlayRing).first));
    await settle(tester);
    expect(find.text('1 / 10'), findsOneWidget);
    await shot(tester, 't02a_3');
    await tester.drag(
      find.byType(InteractiveViewer).first,
      const Offset(0, -700),
    );
    await settle(tester);
    await shot(tester, 't02a_4');

    // Paving stones, with nothing near them.
    await tester.tapAt(top.bottomCenter - const Offset(0, 8));
    await settle(tester);
    expect(find.bySemanticsLabel('Can: 4 / 5'), findsOneWidget);
    expect(DifferencesGame.lives, 5);
    for (var i = 0; i < 4; i++) {
      await tester.tapAt(top.bottomCenter - const Offset(0, 8));
      await tester.pump();
    }
    await settle(tester);
    expect(find.text('Canın Bitti!'), findsOneWidget);
    await tester.tap(find.text('Devam Et'));
    await settle(tester);
    expect(ads.rewardedShown, 1);
    expect(find.text('Canın Bitti!'), findsNothing);
    expect(find.bySemanticsLabel('Can: 1 / 5'), findsOneWidget);
  });

  testWidgets('puzzle: pieces dragged home make the picture', (tester) async {
    await open(
      tester,
      SwapPuzzleScreen(levelId: 't03a_puzzle', random: math.Random(4)),
      't03a_puzzle',
    );
    var puzzle = SwapPuzzle.deal(math.Random(4));
    final board = tester.getRect(find.bySemanticsLabel('Yapboz'));
    Offset middle(int place) =>
        board.topLeft +
        Offset(
          (place % puzzle.columns + 0.5) * board.width / puzzle.columns,
          (place ~/ puzzle.columns + 0.5) * board.height / puzzle.rows,
        );
    for (var place = 0; place < puzzle.pieces.length; place++) {
      final from = puzzle.pieces.indexOf(place);
      if (from == place) continue;
      if (place.isEven) {
        await tester.timedDragFrom(
          middle(from),
          middle(place) - middle(from),
          const Duration(milliseconds: 200),
        );
      } else {
        await tester.tapAt(middle(from));
        await tester.pump();
        await tester.tapAt(middle(place));
      }
      puzzle = puzzle.swap(from, place);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('${puzzle.homeCount} / 15'), findsOneWidget);
      if (place == 6) await shot(tester, 't03a_3');
    }
    await settle(tester, 24);
    expect(find.text('Harikasın!'), findsOneWidget);
    // Saved and paid like any other level.
    expect(progress.progress['t03a_puzzle']!.bestStars, 3);
    expect(progress.gold, greaterThan(0));
    await shot(tester, 't03a_4');
    await tester.tap(find.text('Devam'));
    await settle(tester);
    expect(find.text('Biliyor muydun?'), findsOneWidget);
    // What this visit tells, not the first one.
    expect(find.textContaining('Maktul'), findsOneWidget);
  });

  testWidgets('tiles: to the tray, back, in pairs away, and lost', (
    tester,
  ) async {
    await open(
      tester,
      RelicTilesScreen(levelId: 't04a', random: math.Random(2)),
      't04a',
    );
    // The same tiles as on the screen.
    var game = RelicTiles.hard(relics.keys.toList(), math.Random(2));
    final all = game.left;
    expect(find.text('Kalan: $all'), findsOneWidget);
    final table = tester.getRect(find.bySemanticsLabel('Taşlar'));
    final tray = tester.getRect(find.bySemanticsLabel('Kutucuklar: 0 / 4'));
    expect(tray.bottom, lessThanOrEqualTo(table.top));
    // The table is 7.7 tiles wide.
    final w = table.width / 7.7;
    Offset at(int tile) {
      final place = game.places[tile];
      return table.topLeft +
          Offset(
            w * (0.35 + place.x / 2 - place.layer * 0.15 + 0.5),
            w * (0.35 + place.y / 2 * 1.26 - place.layer * 0.15 + 0.63),
          );
    }

    List<int> free() => [
      for (var i = 0; i < all; i++)
        if (game.isFree(i)) i,
    ];
    Future<void> take(int tile) async {
      await tester.tapAt(at(tile));
      await tester.pump();
      game = game.take(tile);
      expect(find.text('Kalan: ${game.left}'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Kutucuklar: ${game.tray.length} / 4'),
        findsOneWidget,
      );
    }

    // One that is blocked, though its middle is seen.
    final blocked = [
      for (var i = 0; i < all; i++)
        if (!game.isFree(i) &&
            game
                .blockers(i)
                .every((b) => game.places[b].layer == game.places[i].layer))
          i,
    ].first;
    await tester.tapAt(at(blocked));
    await settle(tester);
    expect(find.bySemanticsLabel('Kutucuklar: 0 / 4'), findsOneWidget);

    // Slid away: what is below is seen, and it comes back untaken.
    final top = free().reduce(
      (a, b) => game.places[a].layer >= game.places[b].layer ? a : b,
    );
    final finger = await tester.startGesture(at(top));
    await finger.moveBy(const Offset(30, 20));
    await finger.moveBy(const Offset(40, 50));
    await tester.pump();
    await shot(tester, 't04a_6');
    // Even if the finger is back where it came down.
    await finger.moveTo(at(top));
    await finger.up();
    await settle(tester);
    expect(find.text('Kalan: $all'), findsOneWidget);
    expect(find.bySemanticsLabel('Kutucuklar: 0 / 4'), findsOneWidget);

    // Nothing is taken before the finger is up; a tremble is still a tap.
    final tremble = await tester.startGesture(at(free().first));
    await tremble.moveBy(const Offset(4, 3));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.bySemanticsLabel('Kutucuklar: 0 / 4'), findsOneWidget);
    await tremble.up();
    await tester.pump();
    game = game.take(free().first);
    expect(find.bySemanticsLabel('Kutucuklar: 1 / 4'), findsOneWidget);
    await settle(tester);
    await shot(tester, 't04a_3');
    await tester.tap(find.text('Geri Al (4)'));
    await settle(tester);
    game = game.undo();
    expect(find.text('Geri Al (3)'), findsOneWidget);
    expect(find.text('Karıştır (3)'), findsOneWidget);
    expect(find.bySemanticsLabel('Kutucuklar: 0 / 4'), findsOneWidget);

    await take(free().first);
    expect(audio.music, Music.mahjong);
    audio.played.clear();
    await tester.tap(find.byTooltip('İpucu'));
    await tester.pump();
    game = game.useHint();
    for (var i = 1; i <= 8; i++) {
      await tester.pump(const Duration(milliseconds: 90));
      if (i == 5) await shot(tester, 't04a_7');
      if (i == 7) await shot(tester, 't04a_4');
      if (i == 8) await shot(tester, 't04a_8');
    }
    await settle(tester);
    // Heard once, when they meet.
    expect(audio.played, [Sound.hint, Sound.match]);
    expect(find.text('Kalan: ${all - 2}'), findsOneWidget);
    await tester.tap(find.text('Karıştır (2)'));
    await settle(tester);
    expect(find.text('Karıştır (1)'), findsOneWidget);
    expect(find.text('Geri Al (1)'), findsOneWidget);
    expect(find.bySemanticsLabel('Kutucuklar: 0 / 4'), findsOneWidget);

    // Whatever is free, seen or not, in turn.
    Future<void> fill() async {
      for (var i = 0; i < 200; i++) {
        if (find.bySemanticsLabel('Kutucuklar: 4 / 4').evaluate().isNotEmpty) {
          break;
        }
        await tester.tapAt(at(i % all));
        await tester.pump();
        if (find.bySemanticsLabel('Kutucuklar: 3 / 4').evaluate().isNotEmpty) {
          await settle(tester, 2);
          await shot(tester, 't04a_5');
        }
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(find.bySemanticsLabel('Kutucuklar: 4 / 4'), findsOneWidget);
      await settle(tester, 12);
      expect(find.text('Kutucuklar Doldu'), findsOneWidget);
    }

    String left() => tester.widget<Text>(find.textContaining('Kalan: ')).data!;
    await fill();
    await shot(tester, 't04a_9');
    final before = left();

    // An ad not watched to the end changes nothing.
    ads.rewards = false;
    await tester.tap(find.text('Devam Et'));
    await settle(tester);
    expect(find.text('Kutucuklar Doldu'), findsOneWidget);
    ads.rewards = true;
    await tester.tap(find.text('Devam Et'));
    await settle(tester);
    expect(ads.rewardedShown, 2);
    expect(find.text('Kutucuklar Doldu'), findsNothing);
    expect(find.bySemanticsLabel('Kutucuklar: 0 / 4'), findsOneWidget);
    expect(left(), before);
    expect(find.text('Karıştır (1)'), findsOneWidget);

    // Once is enough.
    await fill();
    expect(find.text('Devam Et'), findsNothing);
    expect(find.text('Baştan Başla'), findsOneWidget);
  });
}
