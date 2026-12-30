/// The player's saved record for one level. Only completed levels have one.
class LevelProgress {
  const LevelProgress({
    required this.levelId,
    required this.bestStars,
    required this.completions,
    this.bestTime,
  });

  final String levelId;

  /// 1..3: a completed level always earns at least one star.
  final int bestStars;
  final int completions;
  final Duration? bestTime;

  @override
  bool operator ==(Object other) =>
      other is LevelProgress &&
      other.levelId == levelId &&
      other.bestStars == bestStars &&
      other.completions == completions &&
      other.bestTime == bestTime;

  @override
  int get hashCode => Object.hash(levelId, bestStars, completions, bestTime);

  @override
  String toString() =>
      'LevelProgress($levelId, stars: $bestStars, '
      'completions: $completions, bestTime: $bestTime)';
}

/// What finishing a level earned; shown on the level-complete screen.
class LevelReward {
  const LevelReward({
    required this.stars,
    required this.gold,
    required this.isFirstClear,
    required this.isNewBest,
  });

  final int stars;
  final int gold;
  final bool isFirstClear;

  /// More stars than any earlier attempt (always true on a first clear).
  final bool isNewBest;

  @override
  bool operator ==(Object other) =>
      other is LevelReward &&
      other.stars == stars &&
      other.gold == gold &&
      other.isFirstClear == isFirstClear &&
      other.isNewBest == isNewBest;

  @override
  int get hashCode => Object.hash(stars, gold, isFirstClear, isNewBest);

  @override
  String toString() =>
      'LevelReward(stars: $stars, gold: $gold, '
      'firstClear: $isFirstClear, newBest: $isNewBest)';
}
