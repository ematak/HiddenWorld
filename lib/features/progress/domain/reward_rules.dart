import '../../level/domain/level_difficulty.dart';
import 'level_progress.dart';

/// Economy numbers for finishing a level, in one place so they can be tuned
/// (and later served by remote config) without touching game code.
///
/// Stars depend on wrong taps, except in the timed mode, where wrong taps
/// already cost time and stars depend on the time left. A play has three
/// lives, so a finish has at most two wrong taps: each one costs a star.
class RewardRules {
  const RewardRules({
    this.maxMissesForThreeStars = 0,
    this.maxMissesForTwoStars = 1,
    this.firstClearGold = 20,
    this.goldPerStarOnFirstClear = 10,
    this.replayGold = 5,
    this.goldPerImprovedStar = 10,
    this.timeLeftForThreeStars = 0.5,
    this.timeLeftForTwoStars = 0.25,
  });

  final int maxMissesForThreeStars;
  final int maxMissesForTwoStars;

  /// Paid once, the first time a level is finished...
  final int firstClearGold;

  /// ...plus this much per star earned on that first clear.
  final int goldPerStarOnFirstClear;

  /// Paid for finishing a level again, so replays are worth a little but
  /// cannot be farmed.
  final int replayGold;

  /// Paid on a replay for each star above the previous best.
  final int goldPerImprovedStar;

  /// Timed mode: share of the time limit still left for 3 and 2 stars.
  final double timeLeftForThreeStars;
  final double timeLeftForTwoStars;

  /// Stars for a finish with [misses] wrong taps; in a timed play (with
  /// [timeLimit] set) for the [timeLeft] instead.
  int starsFor({required int misses, Duration? timeLeft, Duration? timeLimit}) {
    if (timeLimit != null && timeLimit > Duration.zero) {
      final left =
          (timeLeft ?? Duration.zero).inMicroseconds / timeLimit.inMicroseconds;
      if (left >= timeLeftForThreeStars) return 3;
      if (left >= timeLeftForTwoStars) return 2;
      return 1;
    }
    if (misses <= maxMissesForThreeStars) return 3;
    if (misses <= maxMissesForTwoStars) return 2;
    return 1;
  }

  /// The reward for finishing a level, given the level's [previous] record
  /// (null on a first clear). Harder levels pay more gold. [stars] is given
  /// by plays that count them their own way; see [starsFor] for the other
  /// arguments.
  LevelReward rewardFor({
    required int misses,
    int? stars,
    LevelProgress? previous,
    LevelDifficulty difficulty = LevelDifficulty.normal,
    Duration? timeLeft,
    Duration? timeLimit,
  }) {
    stars ??= starsFor(
      misses: misses,
      timeLeft: timeLeft,
      timeLimit: timeLimit,
    );
    if (previous == null) {
      return LevelReward(
        stars: stars,
        gold: _scaled(
          firstClearGold + stars * goldPerStarOnFirstClear,
          difficulty,
        ),
        isFirstClear: true,
        isNewBest: true,
      );
    }
    final improvedStars = stars - previous.bestStars;
    return LevelReward(
      stars: stars,
      gold: _scaled(
        replayGold +
            (improvedStars > 0 ? improvedStars : 0) * goldPerImprovedStar,
        difficulty,
      ),
      isFirstClear: false,
      isNewBest: improvedStars > 0,
    );
  }

  int _scaled(int gold, LevelDifficulty difficulty) =>
      (gold * difficulty.goldMultiplier).round();
}
