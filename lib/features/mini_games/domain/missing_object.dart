import 'dart:math' as math;

import 'mini_games.dart';

/// One question of the missing object: [shown] pictures to remember, then
/// the same less [missing]; the player picks it among [choices].
class MissingQuestion {
  const MissingQuestion({
    required this.shown,
    required this.missing,
    required this.choices,
  });

  final List<String> shown;
  final String missing;
  final List<String> choices;

  /// What is shown again: [shown] without [missing].
  List<String> get rest => [
    for (final picture in shown)
      if (picture != missing) picture,
  ];
}

/// The rules of the missing object: each right answer shows one picture
/// more, for less time.
abstract final class MissingObject {
  static const int firstCount = 3;
  static const int mostCount = 8;

  /// Pictures shown at [level] (from 0).
  static int countAt(int level) => math.min(firstCount + level, mostCount);

  /// How long the pictures show at [level].
  static Duration lookAt(int level) =>
      Duration(milliseconds: math.max(1500, 3500 - 250 * level));

  /// A question of [level] from [pool], which must hold some more pictures
  /// than [countAt] plus three.
  static MissingQuestion question(
    List<String> pool,
    int level,
    math.Random random,
  ) {
    final pictures = [...pool]..shuffle(random);
    final count = countAt(level);
    final shown = pictures.take(count).toList();
    final missing = shown[random.nextInt(shown.length)];
    final others = pictures.skip(count).take(3);
    final choices = [missing, ...others]..shuffle(random);
    return MissingQuestion(shown: shown, missing: missing, choices: choices);
  }

  /// Right answers that end a round with all the gold.
  static const int best = 8;

  /// The reward for [right] answers in a row.
  static Prize prizeFor(int right) => Prize(gold: 30 + 10 * math.min(right, 7));

  static int starsFor(int right) => right >= 6
      ? 3
      : right >= 3
      ? 2
      : 1;
}
