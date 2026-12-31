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
import 'package:hidden_world/features/gameplay/presentation/widgets/search_ring.dart';
import 'package:hidden_world/features/level/application/level_providers.dart';
import 'package:hidden_world/features/level/data/level_repository.dart';
import 'package:hidden_world/features/monetization/application/monetization_providers.dart';
import 'package:hidden_world/features/plays/application/difference_pictures_provider.dart';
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
import 'package:hidden_world/features/treasures/application/treasure_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_audio_and_settings.dart';
import '../../helpers/fake_monetization.dart';
import '../../helpers/fake_progress_repository.dart';
import '../../helpers/fake_treasure_road_repository.dart';

/// Where to write pictures of the screens; empty writes none.
const _shots = String.fromEnvironment('SHOTS');

void main() {
  // Each test loads the shipped files in its own fake time.
  setUp(rootBundle.clear);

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
      await container.read(treasuresProvider.future);
      final level = await container.read(levelProvider(levelId).future);
      container
        ..listen(sceneImageProvider(level.scene.asset), (_, _) {})
        ..listen(objectSpritesProvider(level), (_, _) {})
        ..listen(levelProvider(levelId), (_, _) {});
      await container.read(sceneImageProvider(level.scene.asset).future);
      await container.read(objectSpritesProvider(level).future);
      if (screen is DifferencesScreen) {
        final two = differencePicturesProvider((
          level: level,
          differences: screen.pictures,
        ));
        container.listen(two, (_, _) {});
        await container.read(two.future);
      }
      if (screen is RelicTilesScreen) {
        container.listen(relicArtProvider(levelId), (_, _) {});
        await container.read(relicArtProvider(levelId).future);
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
    final paving = top.bottomLeft + Offset(top.width * 0.3, -8);
    await tester.tapAt(paving);
    await settle(tester);
    expect(find.bySemanticsLabel('Can: 4 / 5'), findsOneWidget);
    expect(DifferencesGame.lives, 5);
    for (var i = 0; i < 4; i++) {
      await tester.tapAt(paving);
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

  testWidgets('differences: the clock takes a life, a hint is offered', (
    tester,
  ) async {
    final catalog = await tester.runAsync(
      AssetLevelRepository(bundle: rootBundle).loadCatalog,
    );
    const id = 't05b_differences';
    await open(
      tester,
      DifferencesScreen(
        levelId: id,
        pictures: catalog!.levelById(id)!.differences!,
        random: math.Random(3),
      ),
      id,
    );
    Future<void> wait(int seconds) async {
      for (var i = 0; i < seconds * 4; i++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
    }

    final offer = find.text('Takıldın mı? İpucu al!');
    expect(offer, findsNothing);
    await wait(15);
    expect(offer, findsOneWidget);
    await shot(tester, 't05b_5');
    // The bubble gives the hint, and a hint ends the offer.
    await tester.tap(offer);
    await settle(tester, 2);
    expect(offer, findsNothing);
    expect(find.byType(PlayRing), findsNWidgets(2));
    expect(find.bySemanticsLabel('Can: 5 / 5'), findsOneWidget);
    await wait(30);
    expect(find.bySemanticsLabel('Can: 4 / 5'), findsOneWidget);

    // A find starts the clock again.
    await wait(20);
    await tester.tapAt(tester.getCenter(find.byType(PlayRing).first));
    await wait(35);
    expect(find.bySemanticsLabel('Can: 4 / 5'), findsOneWidget);
    await wait(45 * 4);
    expect(find.text('Canın Bitti!'), findsOneWidget);
    expect(offer, findsNothing);
  });

  testWidgets('out of hints, more are offered and the clock waits', (
    tester,
  ) async {
    final catalog = await tester.runAsync(
      AssetLevelRepository(bundle: rootBundle).loadCatalog,
    );
    const id = 't05b_differences';
    await open(
      tester,
      DifferencesScreen(
        levelId: id,
        pictures: catalog!.levelById(id)!.differences!,
        random: math.Random(3),
      ),
      id,
    );
    for (var i = 1; i <= 3; i++) {
      await tester.tap(find.byTooltip('İpucu'));
      await settle(tester);
      // A second tap shows the same one again and takes no hint.
      await tester.tap(find.byTooltip('İpucu'));
      await settle(tester);
      final marks = find.byWidgetPredicate(
        (w) => w is PlayRing && w.color == PlayRing.hintColor,
      );
      await tester.tapAt(tester.getCenter(marks.first));
      await settle(tester);
      expect(find.text('$i / 10'), findsOneWidget);
    }
    await tester.tap(find.byTooltip('İpucu'));
    await settle(tester);
    expect(find.bySemanticsLabel('Reklam izle: 1 ipucu'), findsOneWidget);
    // Longer than the clock gives: it does not run meanwhile.
    for (var i = 0; i < 50 * 4; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    expect(find.bySemanticsLabel('Can: 5 / 5'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Reklam izle: 1 ipucu'));
    await settle(tester);
    expect(ads.rewardedShown, 1);
    expect(
      find.byWidgetPredicate(
        (w) => w is PlayRing && w.color == PlayRing.hintColor,
      ),
      findsNWidgets(2),
    );
  });

  testWidgets('a hint is offered at the puzzle and the tiles, no clock', (
    tester,
  ) async {
    for (final (id, screen) in [
      (
        't03a_puzzle',
        SwapPuzzleScreen(levelId: 't03a_puzzle', random: math.Random(4)),
      ),
      (
        't05a_tiles',
        RelicTilesScreen(levelId: 't05a_tiles', random: math.Random(4)),
      ),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, screen, id);
      // The puzzle opens with its whole picture; no wait counts yet.
      if (screen is SwapPuzzleScreen) await settle(tester, 9);
      expect(find.byType(SearchRing), findsNothing);
      final offer = find.text('Takıldın mı? İpucu al!');
      for (var i = 0; i < 22; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(offer, findsNothing);
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(offer, findsOneWidget);
      await shot(tester, '${id}_offer');
      // Unheeded, it goes by itself.
      for (var i = 0; i < 9; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(offer, findsNothing);
    }
  });

  testWidgets('puzzle: pieces dragged home make the picture', (tester) async {
    await open(
      tester,
      SwapPuzzleScreen(levelId: 't03a_puzzle', random: math.Random(4)),
      't03a_puzzle',
    );
    // The whole picture first, then the pieces fly apart.
    await settle(tester, 14);
    await shot(tester, 't03a_puzzle_scattered');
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
      expect(find.text('${puzzle.homeCount} / 20'), findsOneWidget);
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
    // A piece of the place's treasure first.
    expect(find.text('Yeni Parça!'), findsOneWidget);
    await tester.tap(find.text('Devam'));
    await settle(tester);
    expect(find.text('Biliyor muydun?'), findsOneWidget);
    expect(find.text('Sonraki Bölüm'), findsOneWidget);
    // What this visit tells, not the first one.
    expect(find.textContaining('Maktul'), findsOneWidget);
  });

  testWidgets('puzzle: whole first, three looks, more for an ad', (
    tester,
  ) async {
    await open(
      tester,
      SwapPuzzleScreen(levelId: 't03a_puzzle', random: math.Random(4)),
      't03a_puzzle',
    );
    final board = tester.getRect(find.bySemanticsLabel('Yapboz'));
    Finder whole() => find.descendant(
      of: find.bySemanticsLabel('Yapboz'),
      matching: find.byType(RawImage),
    );
    Offset piece(int n) => tester.getTopLeft(
      find.byWidgetPredicate(
        (w) => w is AnimatedPositioned && w.key == ValueKey(n),
      ),
    );
    // Every piece at home, and too early for a look.
    expect(piece(0), board.topLeft);
    await tester.tap(find.text('Resme Bak (3)'));
    await tester.pump();
    expect(find.text('Resme Bak (3)'), findsOneWidget);
    await settle(tester, 14);
    expect(piece(0), isNot(board.topLeft));
    for (var left = 2; left >= 0; left--) {
      await tester.tap(find.textContaining('Resme Bak ('));
      await tester.pump();
      expect(whole(), findsOneWidget);
      expect(find.text('Resme Bak ($left)'), findsOneWidget);
      // Another tap meanwhile costs nothing.
      await tester.tap(find.textContaining('Resme Bak ('));
      await tester.pump(const Duration(milliseconds: 3100));
      expect(whole(), findsNothing);
    }
    expect(ads.rewardedShown, 0);
    ads.rewards = false;
    await tester.tap(find.text('Resme Bak'));
    await settle(tester, 2);
    expect(whole(), findsNothing);
    ads.rewards = true;
    await tester.tap(find.text('Resme Bak'));
    await settle(tester, 2);
    expect(ads.rewardedShown, 2);
    expect(whole(), findsOneWidget);
    expect(find.text('Resme Bak (2)'), findsOneWidget);
    await settle(tester, 14);
  });

  testWidgets('tiles: to the tray, back, in pairs away, and lost', (
    tester,
  ) async {
    await open(
      tester,
      RelicTilesScreen(levelId: 't04b_tiles', random: math.Random(2)),
      't04b_tiles',
    );
    final catalog = await tester.runAsync(
      AssetLevelRepository(bundle: rootBundle).loadCatalog,
    );
    final kinds = catalog!.levelById('t04b_tiles')!.tiles!.keys.toList();
    // The same tiles as on the screen.
    var game = RelicTiles.hard(
      kinds,
      catalog.turnOf('t04b_tiles'),
      math.Random(2),
    );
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
