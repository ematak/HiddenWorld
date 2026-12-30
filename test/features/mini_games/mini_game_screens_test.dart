import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/core/providers/clock_provider.dart';
import 'package:hidden_world/features/audio/application/game_feedback.dart';
import 'package:hidden_world/features/gameplay/application/scene_image_provider.dart';
import 'package:hidden_world/features/level/application/level_providers.dart';
import 'package:hidden_world/features/level/domain/level.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';
import 'package:hidden_world/features/mini_games/application/mini_games_providers.dart';
import 'package:hidden_world/features/mini_games/domain/daily_program.dart';
import 'package:hidden_world/features/mini_games/domain/memory_game.dart';
import 'package:hidden_world/features/mini_games/domain/mini_games.dart';
import 'package:hidden_world/features/mini_games/domain/missing_object.dart';
import 'package:hidden_world/features/mini_games/domain/picture_sudoku.dart';
import 'package:hidden_world/features/mini_games/domain/shadow_match.dart';
import 'package:hidden_world/features/mini_games/domain/treasure_hunt.dart';
import 'package:hidden_world/features/mini_games/presentation/daily_puzzle_screen.dart';
import 'package:hidden_world/features/mini_games/presentation/memory_game_screen.dart';
import 'package:hidden_world/features/mini_games/presentation/missing_object_screen.dart';
import 'package:hidden_world/features/mini_games/presentation/shadow_match_screen.dart';
import 'package:hidden_world/features/mini_games/presentation/sudoku_screen.dart';
import 'package:hidden_world/features/mini_games/presentation/treasure_hunt_screen.dart';
import 'package:hidden_world/features/mini_games/presentation/word_game_screen.dart';
import 'package:hidden_world/features/monetization/application/monetization_providers.dart';
import 'package:hidden_world/features/progress/application/progress_providers.dart';
import 'package:hidden_world/features/settings/application/settings_providers.dart';
import 'package:hidden_world/features/treasure_road/application/treasure_road_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_audio_and_settings.dart';
import '../../helpers/fake_monetization.dart';
import '../../helpers/fake_progress_repository.dart';
import '../../helpers/fake_treasure_road_repository.dart';
import '../../helpers/gameplay_harness.dart';
import '../../helpers/level_fixtures.dart';

/// Names whose letters are all different, so a letter's tile is plain.
const _names = ['Top', 'Kuş', 'Elma', 'Kale', 'Zil', 'Ayı', 'Dut', 'Yün'];

Level _pictureLevel() => testLevel(
  objects: [
    for (var i = 0; i < _names.length; i++)
      testObject(
        'o$i',
        name: _names[i],
        left: 0.05 + i * 0.1,
      ).copyWith(icon: 'icon_$i.png'),
  ],
);

/// Enough pictures for every game: twenty objects.
const _manyIcons = 20;

Level _manyPictures() => testLevel(
  objects: [
    for (var i = 0; i < _manyIcons; i++)
      testObject(
        'p$i',
        name: 'Nesne $i',
        left: 0.02 + i * 0.045,
      ).copyWith(icon: 'pic_$i.png'),
  ],
);

List<String> get _manyPool => [
  for (var i = 0; i < _manyIcons; i++) 'pic_$i.png',
];

/// A day whose daily puzzle is a search.
DateTime _searchDay() {
  var day = DateTime(2026, 12, 15, 10);
  while (DailyProgram.of(dayNumber(day)).puzzle != LevelKind.search) {
    day = DateTime(day.year, day.month, day.day + 1, 10);
  }
  return day;
}

Future<FakeProgressRepository> _pump(
  WidgetTester tester,
  Widget screen, {
  Level? level,
  DateTime Function()? clock,
}) async {
  final wallet = FakeProgressRepository();
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        levelRepositoryProvider.overrideWithValue(
          FakeLevelRepository(levels: [level ?? _pictureLevel()]),
        ),
        progressRepositoryProvider.overrideWithValue(wallet),
        treasureRoadRepositoryProvider.overrideWithValue(
          FakeTreasureRoadRepository(),
        ),
        sceneImageProvider.overrideWith((ref, asset) => testSceneImage()),
        audioPlayerProvider.overrideWithValue(FakeAudioPlayer()),
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
        adServiceProvider.overrideWithValue(FakeAdService()),
        if (clock != null) clockProvider.overrideWithValue(clock),
      ],
      child: MaterialApp(home: screen),
    ),
  );
  await pumpFrames(tester, 10);
  return wallet;
}

void main() {
  testWidgets('memory cards: a game played well pays 150 gold once', (
    tester,
  ) async {
    const seed = 7;
    final wallet = await _pump(
      tester,
      MemoryGameScreen(random: math.Random(seed)),
    );
    // The same deal as the screen's.
    final random = math.Random(seed);
    final pictures = [for (var i = 0; i < _names.length; i++) 'icon_$i.png']
      ..shuffle(random);
    final deck = MemoryGame.deal(
      pictures.take(MemoryGameScreen.pairs).toList(),
      random,
    ).cards;
    final cards = find.bySemanticsLabel(RegExp('^(Kapalı|Açık) kart'));
    expect(cards, findsNWidgets(deck.length));
    final done = <int>{};
    for (var place = 0; place < deck.length; place++) {
      if (done.contains(place)) continue;
      final pair = deck.lastIndexOf(deck[place]);
      await tester.tap(cards.at(place));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(cards.at(pair));
      await tester.pump(const Duration(milliseconds: 300));
      done.addAll({place, pair});
    }
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Hepsini eşleştirdin!'), findsOneWidget);
    expect(find.text('+150'), findsOneWidget);
    expect(wallet.gold, 150);
  });

  testWidgets('word game: a right word counts, a wrong one is cleared', (
    tester,
  ) async {
    final wallet = await _pump(tester, WordGameScreen(random: math.Random(3)));
    final tiles = find.bySemanticsLabel(RegExp('^Harf '));

    /// The name on the board: the one with exactly the letters shown.
    String shown() {
      final letters = {
        for (final element in tiles.evaluate())
          tester.getSemantics(find.byWidget(element.widget)).label.substring(5),
      };
      return _names
          .map(turkishUpper)
          .firstWhere(
            (name) =>
                name.length == letters.length &&
                name.split('').toSet().containsAll(letters),
          );
    }

    Future<void> spell(String word) async {
      for (final letter in word.split('')) {
        await tester.tap(find.bySemanticsLabel('Harf $letter'));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pump(const Duration(seconds: 1));
    }

    // Wrong first: backwards.
    final first = shown();
    await spell(first.split('').reversed.join());
    expect(shown(), first);
    expect(find.text('Kelime 1/5   ·   Doğru: 0'), findsOneWidget);

    for (var word = 0; word < 5; word++) {
      await spell(shown());
    }
    await tester.pumpAndSettle();
    expect(find.text('Hepsini bildin!'), findsOneWidget);
    expect(wallet.gold, 120);
  });

  testWidgets('daily puzzle: the first finish pays and starts the streak', (
    tester,
  ) async {
    final clock = ManualClock(_searchDay());
    final wallet = await _pump(
      tester,
      const DailyPuzzleScreen(),
      level: testLevel(),
      clock: clock.call,
    );
    // The clock of the daily puzzle.
    expect(find.text('2:00'), findsOneWidget);
    await tapScene(tester, onCup.x, onCup.y);
    await tapScene(tester, onKey.x, onKey.y);
    await pumpFrames(tester, 20);
    expect(wallet.gold, dailyPuzzlePrize.gold + Streak.prizeFor(1).gold);
    final status = await MiniGamesStatus.load(wallet, clock.now);
    expect(status.dailyDone, isTrue);
    expect(status.streak, 1);
  });

  testWidgets('daily puzzle: the clock runs out', (tester) async {
    final clock = ManualClock(_searchDay());
    final wallet = await _pump(
      tester,
      const DailyPuzzleScreen(),
      level: testLevel(),
      clock: clock.call,
    );
    clock.advance(const Duration(seconds: dailyPuzzleSeconds + 1));
    await pumpFrames(tester, 10);
    expect(find.text('Süre Doldu'), findsOneWidget);
    expect(wallet.gold, 0);
  });

  testWidgets('picture sudoku: a grid solved without mistakes pays 180', (
    tester,
  ) async {
    const seed = 5;
    final wallet = await _pump(
      tester,
      SudokuScreen(random: math.Random(seed)),
      level: _manyPictures(),
    );
    // The same puzzle as the screen's.
    final random = math.Random(seed);
    [..._manyPool].shuffle(random);
    final puzzle = PictureSudoku.generate(random);
    final empty = find.bySemanticsLabel('Boş kutu');
    expect(empty, findsNWidgets(puzzle.cells.where((c) => c == null).length));
    for (var cell = 0; cell < puzzle.cells.length; cell++) {
      if (puzzle.cells[cell] != null) continue;
      await tester.tap(empty.first);
      await tester.pump();
      await tester.tap(
        find.bySemanticsLabel('Resim ${puzzle.solution[cell] + 1}'),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Tabloyu tamamladın!'), findsOneWidget);
    expect(wallet.gold, PictureSudoku.prizeFor(3).gold);
  });

  testWidgets('picture sudoku: three wrong pictures end it with no gold', (
    tester,
  ) async {
    const seed = 5;
    final wallet = await _pump(
      tester,
      SudokuScreen(random: math.Random(seed)),
      level: _manyPictures(),
    );
    final random = math.Random(seed);
    [..._manyPool].shuffle(random);
    final puzzle = PictureSudoku.generate(random);
    final cell = puzzle.cells.indexOf(null);
    final wrong = (puzzle.solution[cell] + 1) % PictureSudoku.size;
    for (var i = 0; i < PictureSudoku.lives; i++) {
      await tester.tap(find.bySemanticsLabel('Boş kutu').first);
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Resim ${wrong + 1}'));
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pumpAndSettle();
    expect(find.text('Hata hakkın bitti'), findsOneWidget);
    expect(wallet.gold, 0);
  });

  testWidgets('missing object: two right then a wrong answer pays 75', (
    tester,
  ) async {
    const seed = 11;
    final wallet = await _pump(
      tester,
      MissingObjectScreen(random: math.Random(seed)),
      level: _manyPictures(),
    );
    final random = math.Random(seed);
    Future<void> answer(int level, {required bool right}) async {
      final question = MissingObject.question(_manyPool, level, random);
      await tester.pump(MissingObject.lookAt(level));
      await tester.pump(const Duration(milliseconds: 600));
      final pick = right
          ? question.missing
          : question.choices.firstWhere((c) => c != question.missing);
      await tester.tap(
        find
            .ancestor(
              of: find.image(AssetImage(pick)),
              matching: find.byType(GestureDetector),
            )
            .first,
      );
      await tester.pump(const Duration(milliseconds: 1200));
    }

    await answer(0, right: true);
    await answer(1, right: true);
    await answer(2, right: false);
    await tester.pumpAndSettle();
    expect(find.text('Tur bitti!'), findsOneWidget);
    expect(find.text('2 soruyu bildin.'), findsOneWidget);
    expect(wallet.gold, MissingObject.prizeFor(2).gold);
  });

  testWidgets('treasure hunt: found on the second tap pays 165', (
    tester,
  ) async {
    const seed = 2;
    final level = _manyPictures();
    final wallet = await _pump(
      tester,
      TreasureHuntScreen(random: math.Random(seed)),
      level: level,
    );
    final random = math.Random(seed)..nextInt(1);
    final scene = level.scene;
    final hunt = TreasureHunt.hide(random, aspect: scene.height / scene.width);
    final field = tester.getRect(find.bySemanticsLabel('Hazine sahnesi'));
    // A corner first: far from the treasure.
    await tester.tapAt(field.topLeft + const Offset(2, 2));
    await tester.pump();
    expect(find.text('Kalan: ${TreasureHunt.tapsAllowed - 1}'), findsOneWidget);
    await tester.tapAt(
      field.topLeft +
          Offset(hunt.spotX * field.width, hunt.spotY * field.height),
    );
    await tester.pump();
    expect(find.text('Buldun!'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Hazineyi buldun!'), findsOneWidget);
    expect(wallet.gold, TreasureHunt.prizeFor(found: true, taps: 2).gold);
  });

  testWidgets('shadow match: three rounds with one mistake pay 120', (
    tester,
  ) async {
    final wallet = await _pump(
      tester,
      ShadowMatchScreen(random: math.Random(4)),
      level: _manyPictures(),
    );
    Finder piece(String picture) => find.byWidgetPredicate(
      (w) => w is Draggable<String> && w.data == picture,
    );
    Future<void> dragTo(String picture, String shadow) async {
      final from = tester.getCenter(piece(picture));
      final to = tester.getCenter(find.byKey(ValueKey('shadow:$shadow')));
      final gesture = await tester.startGesture(from);
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.moveTo(Offset.lerp(from, to, 0.5)!);
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.moveTo(to);
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 100));
    }

    List<String> pieces() => [
      for (final element
          in find.byWidgetPredicate((w) => w is Draggable<String>).evaluate())
        (element.widget as Draggable<String>).data!,
    ];

    for (var round = 0; round < 3; round++) {
      final round0 = pieces();
      if (round == 0) {
        await dragTo(round0[0], round0[1]);
        await tester.pump(const Duration(seconds: 1));
      }
      for (final picture in round0) {
        await dragTo(picture, picture);
      }
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pumpAndSettle();
    expect(find.text('Hepsini eşleştirdin!'), findsOneWidget);
    expect(wallet.gold, ShadowMatch.prizeFor(1).gold);
  });
}
