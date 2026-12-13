import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/level/domain/level_difficulty.dart';
import 'package:hidden_world/features/progress/domain/level_progress.dart';
import 'package:hidden_world/features/progress/domain/reward_rules.dart';

void main() {
  const rules = RewardRules();

  LevelProgress previous(int stars) =>
      LevelProgress(levelId: 'l', bestStars: stars, completions: 1);

  test('stars drop as wrong taps add up', () {
    expect(rules.starsFor(misses: 0), 3);
    expect(rules.starsFor(misses: 2), 3);
    expect(rules.starsFor(misses: 3), 2);
    expect(rules.starsFor(misses: 5), 2);
    expect(rules.starsFor(misses: 6), 1);
    expect(rules.starsFor(misses: 100), 1);
  });

  test('a first clear pays the bonus plus gold per star', () {
    expect(
      rules.rewardFor(misses: 0),
      const LevelReward(
        stars: 3,
        gold: 50,
        isFirstClear: true,
        isNewBest: true,
      ),
    );
    expect(rules.rewardFor(misses: 10).gold, 30);
  });

  test('a replay without improvement pays the small replay amount', () {
    expect(
      rules.rewardFor(misses: 0, previous: previous(3)),
      const LevelReward(
        stars: 3,
        gold: 5,
        isFirstClear: false,
        isNewBest: false,
      ),
    );
    expect(rules.rewardFor(misses: 10, previous: previous(3)).gold, 5);
  });

  test('a replay pays extra for each star beyond the previous best', () {
    expect(
      rules.rewardFor(misses: 0, previous: previous(1)),
      const LevelReward(
        stars: 3,
        gold: 25,
        isFirstClear: false,
        isNewBest: true,
      ),
    );
  });

  test('timed plays earn stars for the time left, not for misses', () {
    const limit = Duration(seconds: 100);
    int stars(int secondsLeft) => rules.starsFor(
      misses: 50,
      timeLeft: Duration(seconds: secondsLeft),
      timeLimit: limit,
    );
    expect(stars(50), 3);
    expect(stars(49), 2);
    expect(stars(25), 2);
    expect(stars(24), 1);
    expect(stars(0), 1);
  });

  test('the timed star count flows into the reward', () {
    final reward = rules.rewardFor(
      misses: 0,
      timeLeft: const Duration(seconds: 10),
      timeLimit: const Duration(seconds: 100),
    );
    expect(reward.stars, 1);
    expect(reward.gold, rules.firstClearGold + rules.goldPerStarOnFirstClear);
  });

  test('harder levels pay more gold', () {
    const rules = RewardRules();
    final normal = rules.rewardFor(misses: 0).gold;
    expect(
      rules.rewardFor(misses: 0, difficulty: LevelDifficulty.challenging).gold,
      (normal * 1.5).round(),
    );
    expect(
      rules.rewardFor(misses: 0, difficulty: LevelDifficulty.hard).gold,
      normal * 2,
    );
  });
}
