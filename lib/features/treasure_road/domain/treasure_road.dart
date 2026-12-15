import 'dart:math' as math;

/// The treasure road: each finished level is one step along it; chests
/// wait on some steps, the big one at the end. Giving up a level (out of
/// lives, not going on with an ad) drops the player back to the last chest
/// reached. Opening the big chest starts the next, richer round.
abstract final class TreasureRoad {
  /// Steps in one round.
  static const int length = 10;

  /// The steps with a chest, in order; the last one is the big chest.
  static const List<int> chestSteps = [3, 6, 10];

  /// Rounds after which the chests stop growing.
  static const int _growthRounds = 5;

  /// What chest [chest] (an index into [chestSteps]) holds in [round]
  /// (counted from 0). Each round adds a share, up to [_growthRounds].
  static ChestReward rewardFor(int round, int chest) {
    final r = math.min(round, _growthRounds);
    return switch (chest) {
      0 => ChestReward(gold: 40 + 10 * r),
      1 => ChestReward(gold: 80 + 20 * r, hints: 1),
      _ => ChestReward(gold: 200 + 50 * r, hints: 3),
    };
  }

  /// The kind of chest [chest] is, for its picture.
  static ChestKind kindOf(int chest) => switch (chest) {
    0 => ChestKind.wooden,
    1 => ChestKind.silver,
    _ => ChestKind.golden,
  };
}

enum ChestKind { wooden, silver, golden }

/// The contents of one chest.
class ChestReward {
  const ChestReward({required this.gold, this.hints = 0});

  final int gold;

  /// Free hints, used before gold is.
  final int hints;

  @override
  bool operator ==(Object other) =>
      other is ChestReward && other.gold == gold && other.hints == hints;

  @override
  int get hashCode => Object.hash(gold, hints);

  @override
  String toString() => 'ChestReward(gold: $gold, hints: $hints)';
}

/// Where the player is on the road.
class RoadState {
  const RoadState({this.round = 0, this.step = 0, this.opened = const {}});

  /// Rounds completed so far: the big chest opened this many times.
  final int round;

  /// Steps taken in this round, from 0 to [TreasureRoad.length].
  final int step;

  /// Indexes (into [TreasureRoad.chestSteps]) of the chests opened in this
  /// round.
  final Set<int> opened;

  /// One finished level further; the road waits at the end until the big
  /// chest is opened.
  RoadState advanced() => step >= TreasureRoad.length
      ? this
      : RoadState(round: round, step: step + 1, opened: opened);

  /// The step of the last chest reached, or 0: where giving up drops to.
  int get checkpoint =>
      TreasureRoad.chestSteps.lastWhere((s) => s <= step, orElse: () => 0);

  /// Steps that giving up now would lose.
  int get atStake => step - checkpoint;

  /// Back to the last chest reached; chests reached stay reached.
  RoadState fallen() =>
      RoadState(round: round, step: checkpoint, opened: opened);

  /// Chests reached and not yet opened, in order.
  List<int> get ready => [
    for (var i = 0; i < TreasureRoad.chestSteps.length; i++)
      if (TreasureRoad.chestSteps[i] <= step && !opened.contains(i)) i,
  ];

  /// After opening [chest]: the big one starts the next round.
  RoadState openedChest(int chest) {
    if (chest == TreasureRoad.chestSteps.length - 1) {
      return RoadState(round: round + 1);
    }
    return RoadState(round: round, step: step, opened: {...opened, chest});
  }

  @override
  bool operator ==(Object other) =>
      other is RoadState &&
      other.round == round &&
      other.step == step &&
      other.opened.length == opened.length &&
      other.opened.containsAll(opened);

  @override
  int get hashCode => Object.hash(round, step, Object.hashAllUnordered(opened));

  @override
  String toString() => 'RoadState(round: $round, step: $step, opened: $opened)';
}
