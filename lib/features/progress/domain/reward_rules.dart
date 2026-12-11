import 'level_progress.dart';

/// Economy numbers for finishing a level, in one place so they can be tuned
/// (and later served by remote config) without touching game code.
///
/// Phase 2 has a single mode, so stars depend on wrong taps only; Phase 4
/// gives each game mode its own star rules.
class RewardRules {
  const RewardRules({
    this.maxMissesForThreeStars = 2,
    this.maxMissesForTwoStars = 5,
    this.firstClearGold = 20,
    this.goldPerStarOnFirstClear = 10,
    this.replayGold = 5,
    this.goldPerImprovedStar = 10,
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

  int starsFor({required int misses}) {
    if (misses <= maxMissesForThreeStars) return 3;
    if (misses <= maxMissesForTwoStars) return 2;
    return 1;
  }

  /// The reward for finishing a level with [misses] wrong taps, given the
  /// level's [previous] record (null on a first clear).
  LevelReward rewardFor({required int misses, LevelProgress? previous}) {
    final stars = starsFor(misses: misses);
    if (previous == null) {
      return LevelReward(
        stars: stars,
        gold: firstClearGold + stars * goldPerStarOnFirstClear,
        isFirstClear: true,
        isNewBest: true,
      );
    }
    final improvedStars = stars - previous.bestStars;
    return LevelReward(
      stars: stars,
      gold:
          replayGold +
          (improvedStars > 0 ? improvedStars : 0) * goldPerImprovedStar,
      isFirstClear: false,
      isNewBest: improvedStars > 0,
    );
  }
}
