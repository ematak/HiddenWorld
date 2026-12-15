import 'dart:async';

import 'package:hidden_world/features/treasure_road/data/treasure_road_repository.dart';
import 'package:hidden_world/features/treasure_road/domain/treasure_road.dart';

import 'fake_progress_repository.dart';

/// In-memory [TreasureRoadRepository]; pays chests into [wallet] if given.
class FakeTreasureRoadRepository implements TreasureRoadRepository {
  FakeTreasureRoadRepository({this.state = const RoadState(), this.wallet});

  RoadState state;
  final FakeProgressRepository? wallet;
  final _changes = StreamController<void>.broadcast();

  void _set(RoadState next) {
    state = next;
    _changes.add(null);
  }

  @override
  Stream<RoadState> watch() async* {
    yield state;
    yield* _changes.stream.map((_) => state);
  }

  @override
  Future<void> advance() async => _set(state.advanced());

  @override
  Future<void> fall() async => _set(state.fallen());

  @override
  Future<ChestReward?> openNext({required DateTime at}) async {
    if (state.ready.isEmpty) return null;
    final chest = state.ready.first;
    final reward = TreasureRoad.rewardFor(state.round, chest);
    wallet?.pay(gold: reward.gold, hints: reward.hints);
    _set(state.openedChest(chest));
    return reward;
  }
}
