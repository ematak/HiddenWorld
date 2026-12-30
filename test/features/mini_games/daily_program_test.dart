import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';
import 'package:hidden_world/features/mini_games/domain/daily_program.dart';
import 'package:hidden_world/features/mini_games/domain/mini_games.dart';

void main() {
  final first = dayNumber(DateTime(2027));
  final year = [for (var i = 0; i < 365; i++) DailyProgram.of(first + i)];

  test('no game two days in a row, all a year', () {
    for (var i = 1; i < year.length; i++) {
      final before = year[i - 1];
      final now = year[i];
      expect(now.games.toSet(), hasLength(DailyProgram.gamesPerDay));
      expect(now.games.toSet().intersection(before.games.toSet()), isEmpty);
      // Whichever of the two a player gets.
      expect(
        {now.puzzle, ?now.spare}.intersection({before.puzzle, ?before.spare}),
        isEmpty,
      );
    }
  });

  test('the daily puzzle is never also a small game', () {
    for (final day in year) {
      final kinds = {day.puzzle, day.spare};
      if (kinds.contains(LevelKind.puzzle)) {
        expect(day.games, isNot(contains(MiniGame.puzzle)));
      }
      if (kinds.contains(LevelKind.tiles)) {
        expect(day.games, isNot(contains(MiniGame.tiles)));
      }
      expect(day.games, isNot(contains(MiniGame.dailyPuzzle)));
      expect(day.spare != null, day.puzzle == LevelKind.differences);
      expect(day.spare, isNot(LevelKind.differences));
    }
  });

  test('every game has its turn', () {
    for (final kind in LevelKind.values) {
      expect(
        year.where((d) => d.puzzle == kind).length,
        inInclusiveRange(65, 120),
        reason: '$kind',
      );
    }
    for (final game in MiniGame.values) {
      if (game == MiniGame.dailyPuzzle) continue;
      expect(
        year.where((d) => d.games.contains(game)).length,
        inInclusiveRange(100, 170),
        reason: '$game',
      );
    }
    // Other company each time, not the same threes round and round.
    final threes = {
      for (final day in year)
        ([for (final g in day.games) g.key]..sort()).join(),
    };
    expect(threes.length, greaterThan(30));
  });

  test('the same all day long, and for a date long gone', () {
    expect(
      DailyProgram.of(dayNumber(DateTime(2027, 3, 4, 1))).games,
      DailyProgram.of(dayNumber(DateTime(2027, 3, 4, 23))).games,
    );
    expect(DailyProgram.of(100).games, hasLength(DailyProgram.gamesPerDay));
  });
}
