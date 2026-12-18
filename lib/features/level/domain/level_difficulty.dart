/// How hard a level is. It follows from the level's place in the game, so
/// the climb is the same for everyone: every fifth level is a step up, and
/// every tenth a bigger one.
enum LevelDifficulty {
  normal('Normal', minObjects: 15, goldMultiplier: 1),
  challenging(
    'Zorlu',
    minObjects: 21,
    goldMultiplier: 1.5,
    secondsPerObject: 12,
  ),
  hard('Usta', minObjects: 25, goldMultiplier: 2, secondsPerObject: 10);

  const LevelDifficulty(
    this.label, {
    required this.minObjects,
    required this.goldMultiplier,
    this.secondsPerObject,
  });

  /// Name shown to the player.
  final String label;

  /// Fewest objects a level of this difficulty may have to find.
  final int minObjects;

  /// The level's gold reward is multiplied by this.
  final double goldMultiplier;

  /// Clock time a level of this difficulty gives for each object to find;
  /// null when it is played without a clock.
  final int? secondsPerObject;

  /// Seconds on the clock for a level with [objects] to find; null when
  /// this difficulty has no clock.
  int? timeLimitFor(int objects) {
    final each = secondsPerObject;
    return each == null ? null : each * objects;
  }

  /// The difficulty of the level played [number]th (from 1) in the game.
  static LevelDifficulty forNumber(int number) {
    if (number % 10 == 0) return hard;
    if (number % 5 == 0) return challenging;
    return normal;
  }
}
