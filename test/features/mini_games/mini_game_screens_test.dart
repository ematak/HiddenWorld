import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/core/providers/clock_provider.dart';
import 'package:hidden_world/features/audio/application/game_feedback.dart';
import 'package:hidden_world/features/gameplay/application/scene_image_provider.dart';
import 'package:hidden_world/features/level/application/level_providers.dart';
import 'package:hidden_world/features/level/domain/level.dart';
import 'package:hidden_world/features/mini_games/application/mini_games_providers.dart';
import 'package:hidden_world/features/mini_games/domain/memory_game.dart';
import 'package:hidden_world/features/mini_games/domain/mini_games.dart';
import 'package:hidden_world/features/mini_games/presentation/daily_puzzle_screen.dart';
import 'package:hidden_world/features/mini_games/presentation/memory_game_screen.dart';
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
  testWidgets('memory cards: a game played well pays 100 gold once', (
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
    expect(find.text('+100'), findsOneWidget);
    expect(wallet.gold, 100);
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
    expect(wallet.gold, 80);
  });

  testWidgets('daily puzzle: the first finish pays and starts the streak', (
    tester,
  ) async {
    final clock = ManualClock(DateTime(2026, 12, 15, 10));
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
    final clock = ManualClock(DateTime(2026, 12, 15, 10));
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
}
