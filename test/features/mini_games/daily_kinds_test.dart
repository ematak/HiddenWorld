import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/core/providers/clock_provider.dart';
import 'package:hidden_world/features/audio/application/game_feedback.dart';
import 'package:hidden_world/features/journey/application/journey_providers.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';
import 'package:hidden_world/features/mini_games/application/mini_games_providers.dart';
import 'package:hidden_world/features/mini_games/domain/daily_program.dart';
import 'package:hidden_world/features/mini_games/domain/mini_games.dart';
import 'package:hidden_world/features/mini_games/presentation/daily_puzzle_screen.dart';
import 'package:hidden_world/features/mini_games/presentation/mini_games_screen.dart';
import 'package:hidden_world/features/mini_games/presentation/mini_play_screen.dart';
import 'package:hidden_world/features/monetization/application/monetization_providers.dart';
import 'package:hidden_world/features/plays/presentation/differences_screen.dart';
import 'package:hidden_world/features/plays/presentation/play_shell.dart';
import 'package:hidden_world/features/plays/presentation/relic_tiles_screen.dart';
import 'package:hidden_world/features/plays/presentation/swap_puzzle_screen.dart';
import 'package:hidden_world/features/progress/application/progress_providers.dart';
import 'package:hidden_world/features/progress/domain/level_progress.dart';
import 'package:hidden_world/features/settings/application/settings_providers.dart';
import 'package:hidden_world/features/treasure_road/application/treasure_road_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_audio_and_settings.dart';
import '../../helpers/fake_monetization.dart';
import '../../helpers/fake_progress_repository.dart';
import '../../helpers/fake_treasure_road_repository.dart';

/// Where to write pictures of the screens; empty writes none.
final String _shots = Platform.environment['HW_SHOTS'] ?? '';

/// Three places, as far as a player gets in some days.
const _finished = [
  't04a', 't04b_puzzle', 't04c', 't04a_differences', //
  't05b', 't05a_puzzle', 't05b_differences',
  't01a', 't01a_puzzle', 't01a_differences',
];

/// The first day from 15 December 2026 with [kind] as its puzzle.
DateTime _dayOf(LevelKind kind) {
  var day = DateTime(2026, 12, 15, 10);
  while (DailyProgram.of(dayNumber(day)).puzzle != kind) {
    day = DateTime(day.year, day.month, day.day + 1, 10);
  }
  return day;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // What one test began to load does not reach the next.
  setUp(rootBundle.clear);
  final page = GlobalKey();
  late FakeProgressRepository wallet;

  ProviderContainer container(DateTime now, List<String> finished) {
    final container = ProviderContainer(
      overrides: [
        progressRepositoryProvider.overrideWithValue(
          wallet = FakeProgressRepository(
            progress: {
              for (final id in finished)
                id: LevelProgress(levelId: id, bestStars: 2, completions: 1),
            },
          ),
        ),
        clockProvider.overrideWithValue(() => now),
        treasureRoadRepositoryProvider.overrideWithValue(
          FakeTreasureRoadRepository(),
        ),
        audioPlayerProvider.overrideWithValue(FakeAudioPlayer()),
        adServiceProvider.overrideWithValue(FakeAdService()),
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<void> open(
    WidgetTester tester,
    Widget screen,
    DateTime now, {
    List<String> finished = _finished,
    String name = '',
  }) async {
    tester.view.physicalSize = const Size(393, 851);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (_shots.isNotEmpty) {
      await tester.runAsync(
        () => (FontLoader(
          'Nunito',
        )..addFont(rootBundle.load('assets/fonts/Nunito.ttf'))).load(),
      );
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container(now, finished),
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
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump(const Duration(milliseconds: 60));
      if (i > 6 && find.text('Başla').evaluate().isNotEmpty) break;
    }
    if (find.text('Başla').evaluate().isNotEmpty) {
      await tester.tap(find.text('Başla'));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
    }
    if (_shots.isEmpty || name.isEmpty) return;
    await tester.runAsync(() async {
      final image =
          await (page.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary)
              .toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_shots/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  /// Ends the play on the screen as if it had been played, with 3 stars.
  Future<void> finish(WidgetTester tester) async {
    final special = tester.widget<PlayShell>(find.byType(PlayShell)).special!;
    special.onEnd?.call(stars: 3);
    await special.pay?.call(stars: 3);
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  for (final (kind, screen) in [
    (LevelKind.puzzle, SwapPuzzleScreen),
    (LevelKind.differences, DifferencesScreen),
    (LevelKind.tiles, RelicTilesScreen),
  ]) {
    testWidgets('the daily puzzle as ${kind.name} pays and keeps the streak', (
      tester,
    ) async {
      final now = _dayOf(kind);
      await open(
        tester,
        const DailyPuzzleScreen(),
        now,
        name: 'daily_${kind.name}',
      );
      expect(find.byType(screen), findsOneWidget);
      expect(tester.takeException(), isNull);
      await finish(tester);
      expect(wallet.gold, dailyPuzzlePrize.gold + Streak.prizeFor(1).gold);
      expect((await MiniGamesStatus.load(wallet, now)).streak, 1);
    });
  }

  for (final game in [MiniGame.puzzle, MiniGame.tiles]) {
    testWidgets('${game.title}: a play pays and the next one is offered', (
      tester,
    ) async {
      await open(
        tester,
        MiniPlayScreen(game: game, random: math.Random(4)),
        DateTime(2026, 12, 15, 10),
        name: 'mini_${game.name}',
      );
      expect(tester.takeException(), isNull);
      if (game == MiniGame.puzzle) {
        expect(find.textContaining('/ 12'), findsOneWidget);
      }
      await finish(tester);
      expect(wallet.gold, game == MiniGame.puzzle ? 150 : 180);
      expect(find.text('Sıradaki Bölüm'), findsOneWidget);
    });
  }

  testWidgets('the corner shows the games and the place of the day', (
    tester,
  ) async {
    final now = _dayOf(LevelKind.differences);
    await open(tester, const MiniGamesScreen(), now, name: 'corner');
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Farkı Bul:'), findsOneWidget);
    expect(find.textContaining('Bugünün Yeri:'), findsOneWidget);
    for (final game in DailyProgram.of(dayNumber(now)).games) {
      expect(find.text(game.title), findsOneWidget);
    }
    expect(find.text('Yarın'), findsOneWidget);
  });

  test('a year of days for a player who has been to three places', () async {
    final games = container(DateTime(2026, 12, 15), _finished);
    final first = dayNumber(DateTime(2026, 12, 15));
    String? before;
    String? placeBefore;
    for (var day = first; day < first + 60; day++) {
      // Watched, as the screen does.
      final watched = [
        games.listen(dailyPlayProvider(day), (_, _) {}),
        games.listen(dayPlaceProvider(day), (_, _) {}),
      ];
      final play = await games.read(dailyPlayProvider(day).future);
      expect(play.level.scene.asset, isNot(before), reason: 'day $day');
      // The tiles matter there, not the picture behind them.
      before = play.kind == LevelKind.tiles ? null : play.level.scene.asset;
      final place = await games.read(dayPlaceProvider(day).future);
      expect(place!.title, isNot(placeBefore));
      placeBefore = place.title;
      expect(place.levels.any(_finished.contains), isTrue);
      for (final watch in watched) {
        watch.close();
      }
    }
  });

  test('a new player gets no place of the day and no strange scene', () async {
    final games = container(DateTime(2026, 12, 15), const []);
    final day = dayNumber(_dayOf(LevelKind.differences));
    // Watched, as the screen does.
    games
      ..listen(dayPlaceProvider(day), (_, _) {})
      ..listen(dailyPlayProvider(day), (_, _) {});
    expect(await games.read(dayPlaceProvider(day).future), isNull);
    final play = await games.read(dailyPlayProvider(day).future);
    expect(play.kind, DailyProgram.of(day).spare);
    expect(play.pictures, isNull);
    final catalog = await games.read(journeyProvider.future);
    expect(catalog.places, isNotEmpty);
  });
}
