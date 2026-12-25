/// How hard a level is. It follows from the level's place in the game, so
/// the climb is the same for everyone: every fifth level is a step up, and
/// every tenth a bigger one.
enum LevelDifficulty {
  normal('Normal', minObjects: 15, goldMultiplier: 1, searchSeconds: 45),
  challenging(
    'Zorlu',
    minObjects: 21,
    goldMultiplier: 1.5,
    searchSeconds: 30,
  ),
  hard('Usta', minObjects: 25, goldMultiplier: 2, searchSeconds: 25);

  const LevelDifficulty(
    this.label, {
    required this.minObjects,
    required this.goldMultiplier,
    required this.searchSeconds,
  });

  /// Name shown to the player.
  final String label;

  /// Fewest objects a level of this difficulty may have to find.
  final int minObjects;

  /// The level's gold reward is multiplied by this.
  final double goldMultiplier;

  /// Seconds the player has to find something, from the start or the last
  /// find, before a life is lost.
  final int searchSeconds;

  /// The difficulty of the level played [number]th (from 1) in the game.
  static LevelDifficulty forNumber(int number) {
    if (number % 10 == 0) return hard;
    if (number % 5 == 0) return challenging;
    return normal;
  }
}
