import 'dart:async';
import 'dart:math' as math;

import 'package:hidden_world/features/economy/domain/currency.dart';
import 'package:hidden_world/features/economy/domain/gifts.dart';
import 'package:hidden_world/features/level/domain/level.dart';
import 'package:hidden_world/features/level/domain/level_difficulty.dart';
import 'package:hidden_world/features/progress/data/progress_repository.dart';
import 'package:hidden_world/features/progress/domain/level_progress.dart';
import 'package:hidden_world/features/progress/domain/reward_rules.dart';

/// In-memory [ProgressRepository] for widget tests, which run in fake time
/// where a real database's timers would misbehave. Applies the real
/// [RewardRules], so rewards match production.
class FakeProgressRepository implements ProgressRepository {
  FakeProgressRepository({
    Map<String, LevelProgress>? progress,
    this.gold = 0,
    this.hints = 0,
  }) : progress = {...?progress};

  final Map<String, LevelProgress> progress;
  int gold;

  /// Free hints.
  int hints;
  final List<LevelReward> recorded = [];

  /// Reasons of successful spends, in order.
  final List<String> spent = [];

  final _changes = StreamController<void>.broadcast();
  static const _rules = RewardRules();

  @override
  Stream<Map<String, LevelProgress>> watchProgress() async* {
    yield Map.of(progress);
    yield* _changes.stream.map((_) => Map.of(progress));
  }

  @override
  Stream<int> watchBalance(Currency currency) async* {
    int balance() => currency == Currency.hint ? hints : gold;
    yield balance();
    yield* _changes.stream.map((_) => balance());
  }

  @override
  Future<bool> trySpendFreeHint({
    String? referenceId,
    required DateTime at,
  }) async {
    if (hints < 1) return false;
    hints--;
    spent.add('free_hint');
    _changes.add(null);
    return true;
  }

  @override
  Future<bool> tryBuyHints(
    int count, {
    required int price,
    String? referenceId,
    required DateTime at,
  }) async {
    if (gold < price) return false;
    gold -= price;
    hints += count;
    spent.add('hint_pack');
    _changes.add(null);
    return true;
  }

  /// Pays a chest's contents, as the road repository does.
  void pay({int gold = 0, int hints = 0}) {
    this.gold += gold;
    this.hints += hints;
    _changes.add(null);
  }

  @override
  Future<LevelReward> recordCompletion({
    required Level level,
    required int misses,
    int? stars,
    int score = 0,
    required Duration elapsed,
    required DateTime completedAt,
    LevelDifficulty difficulty = LevelDifficulty.normal,
    Duration? timeLeft,
    Duration? timeLimit,
  }) async {
    final previous = progress[level.id];
    final scores = [for (final p in progress.values) ?p.bestScore];
    final reward = _rules
        .rewardFor(
          misses: misses,
          stars: stars,
          previous: previous,
          difficulty: difficulty,
          timeLeft: timeLeft,
          timeLimit: timeLimit,
        )
        .withScore(
          score,
          previousRecord: scores.isEmpty ? null : scores.reduce(math.max),
        );
    progress[level.id] = LevelProgress(
      levelId: level.id,
      bestStars: previous == null || reward.stars > previous.bestStars
          ? reward.stars
          : previous.bestStars,
      completions: (previous?.completions ?? 0) + 1,
      bestTime: elapsed,
      bestScore: math.max(score, previous?.bestScore ?? 0),
    );
    gold += reward.gold;
    recorded.add(reward);
    _changes.add(null);
    return reward;
  }

  @override
  Future<bool> trySpendGold(
    int amount, {
    required String reason,
    String? referenceId,
    required DateTime at,
  }) async {
    if (gold < amount) return false;
    gold -= amount;
    spent.add(reason);
    _changes.add(null);
    return true;
  }

  /// "reason/referenceId" of every gift paid.
  final Set<String> gifts = {};

  @override
  Future<bool> claimGift(Gift gift, {required DateTime at}) async {
    if (!gifts.add('${gift.reason}/${gift.referenceId}')) return false;
    gold += gift.gold;
    hints += gift.hints;
    // A real save takes a moment; the watchers are listening by then.
    for (var i = 0; i < 10; i++) {
      await null;
    }
    _changes.add(null);
    return true;
  }

  @override
  Stream<bool> watchGiftClaimed(Gift gift) async* {
    bool claimed() => gifts.contains('${gift.reason}/${gift.referenceId}');
    yield claimed();
    yield* _changes.stream.map((_) => claimed());
  }
}
