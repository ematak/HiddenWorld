import 'dart:math' as math;

import '../../level/domain/level_catalog.dart';
import 'mini_games.dart';

/// What the games corner offers on one day: another daily puzzle and other
/// small games than the day before.
///
/// Worked out from the date alone, so it needs no server and nothing saved,
/// and everybody has the same program.
class DailyProgram {
  const DailyProgram._({
    required this.puzzle,
    required this.spare,
    required this.games,
  });

  /// The program of [day], a [dayNumber].
  factory DailyProgram.of(int day) {
    // A device with its date far back still gets a program.
    final index = (day - _firstDay).abs();
    while (_days.length <= index) {
      _days.add(_next(_days.length));
    }
    return _days[index];
  }

  /// The kind of the daily puzzle.
  final LevelKind puzzle;

  /// What is played instead of "Farkı Bul" by a player who has not been to a
  /// place with two pictures yet. Null on other days.
  final LevelKind? spare;

  /// The small games of the day.
  final List<MiniGame> games;

  static const int gamesPerDay = 3;

  /// 1 January 2026, as a [dayNumber].
  static const int _firstDay = 20454;

  /// The days worked out so far: each depends on those before it.
  static final List<DailyProgram> _days = [];

  static DailyProgram _next(int index) {
    final random = math.Random(index * 7919 + 13);
    final before = index == 0 ? null : _days[index - 1];

    /// Those of [all] that were away the longest first; ties at random.
    List<T> rested<T>(Iterable<T> all, bool Function(DailyProgram, T) had) {
      int seen(T one) => _days.lastIndexWhere((day) => had(day, one));
      final mixed = [...all]..shuffle(random);
      final last = {for (final one in mixed) one: seen(one)};
      return mixed..sort((a, b) => last[a]!.compareTo(last[b]!));
    }

    T oneOf<T>(List<T> some) => some[random.nextInt(some.length)];

    final kinds = rested(
      LevelKind.values.where(
        (kind) => kind != before?.puzzle && kind != before?.spare,
      ),
      (day, kind) => day.puzzle == kind,
    );
    final puzzle = oneOf(kinds.take(2).toList());
    final spare = puzzle == LevelKind.differences
        ? oneOf([
            for (final kind in LevelKind.values)
              if (kind != puzzle && kind != before?.puzzle) kind,
          ])
        : null;
    final today = {puzzle, spare};
    final games = rested(
      MiniGame.values.where(
        (game) =>
            game != MiniGame.dailyPuzzle &&
            !(before?.games.contains(game) ?? false) &&
            !(game == MiniGame.puzzle && today.contains(LevelKind.puzzle)) &&
            !(game == MiniGame.tiles && today.contains(LevelKind.tiles)),
      ),
      (day, game) => day.games.contains(game),
    );
    return DailyProgram._(
      puzzle: puzzle,
      spare: spare,
      games: List.unmodifiable(
        (games.take(gamesPerDay + 1).toList()..shuffle(random)).take(
          gamesPerDay,
        ),
      ),
    );
  }
}
