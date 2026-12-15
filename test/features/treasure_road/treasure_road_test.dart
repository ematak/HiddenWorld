import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/treasure_road/domain/treasure_road.dart';

RoadState at(int step, {Set<int> opened = const {}}) =>
    RoadState(step: step, opened: opened);

void main() {
  test('each finished level is one step; the road waits at its end', () {
    var state = const RoadState();
    for (var i = 0; i < 12; i++) {
      state = state.advanced();
    }
    expect(state.step, TreasureRoad.length);
  });

  test('giving up drops back to the last chest reached', () {
    expect(at(2).fallen().step, 0);
    expect(at(3).fallen().step, 3);
    expect(at(5).fallen().step, 3);
    expect(at(9).fallen().step, 6);
    expect(at(5).atStake, 2);
    expect(at(6).atStake, 0);
  });

  test('chests reached wait until opened, falling or not', () {
    expect(at(2).ready, isEmpty);
    expect(at(4).ready, [0]);
    expect(at(7).fallen().ready, [0, 1]);
    expect(at(7, opened: {0}).ready, [1]);
  });

  test('opening the big chest starts a richer round', () {
    final next = at(10, opened: {0, 1}).openedChest(2);
    expect(next, const RoadState(round: 1));
    expect(
      TreasureRoad.rewardFor(1, 0).gold,
      greaterThan(TreasureRoad.rewardFor(0, 0).gold),
    );
  });

  test('chests grow for five rounds, then stay', () {
    expect(TreasureRoad.rewardFor(5, 2), TreasureRoad.rewardFor(9, 2));
    expect(TreasureRoad.rewardFor(0, 0), const ChestReward(gold: 40));
    expect(TreasureRoad.rewardFor(0, 1), const ChestReward(gold: 80, hints: 1));
    expect(
      TreasureRoad.rewardFor(0, 2),
      const ChestReward(gold: 200, hints: 3),
    );
  });
}
