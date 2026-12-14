/// The player's saved record for one level. Only completed levels have one.
class LevelProgress {
  const LevelProgress({
    required this.levelId,
    required this.bestStars,
    required this.completions,
    this.bestTime,
    this.bestScore,
  });

  final String levelId;

  /// 1..3: a completed level always earns at least one star.
  final int bestStars;
  final int completions;
  final Duration? bestTime;

  /// The play's points; null for levels finished before points were kept.
  final int? bestScore;

  @override
  bool operator ==(Object other) =>
      other is LevelProgress &&
      other.levelId == levelId &&
      other.bestStars == bestStars &&
      other.completions == completions &&
      other.bestTime == bestTime &&
      other.bestScore == bestScore;

  @override
  int get hashCode =>
      Object.hash(levelId, bestStars, completions, bestTime, bestScore);

  @override
  String toString() =>
      'LevelProgress($levelId, stars: $bestStars, '
      'completions: $completions, bestTime: $bestTime, score: $bestScore)';
}

/// What finishing a level earned; shown on the level-complete screen.
class LevelReward {
  const LevelReward({
    required this.stars,
    required this.gold,
    required this.isFirstClear,
    required this.isNewBest,
    this.score = 0,
    this.previousRecord,
  });

  final int stars;
  final int gold;
  final bool isFirstClear;

  /// More stars than any earlier attempt (always true on a first clear).
  final bool isNewBest;

  /// The play's points.
  final int score;

  /// The most points any level scored before this play; null when none
  /// had points yet.
  final int? previousRecord;

  /// The play scored more than any level before it.
  bool get isNewRecord => score > 0 && score > (previousRecord ?? 0);

  /// The most points of any level, this one included.
  int get record => isNewRecord ? score : previousRecord ?? score;

  /// This reward for a play that scored [score], against [previousRecord].
  LevelReward withScore(int score, {int? previousRecord}) => LevelReward(
    stars: stars,
    gold: gold,
    isFirstClear: isFirstClear,
    isNewBest: isNewBest,
    score: score,
    previousRecord: previousRecord,
  );

  @override
  bool operator ==(Object other) =>
      other is LevelReward &&
      other.stars == stars &&
      other.gold == gold &&
      other.isFirstClear == isFirstClear &&
      other.isNewBest == isNewBest &&
      other.score == score &&
      other.previousRecord == previousRecord;

  @override
  int get hashCode =>
      Object.hash(stars, gold, isFirstClear, isNewBest, score, previousRecord);

  @override
  String toString() =>
      'LevelReward(stars: $stars, gold: $gold, '
      'firstClear: $isFirstClear, newBest: $isNewBest, '
      'score: $score, previousRecord: $previousRecord)';
}
