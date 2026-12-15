import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/core/database/app_database.dart';
import 'package:hidden_world/features/economy/domain/currency.dart';
import 'package:hidden_world/features/progress/data/progress_repository.dart';
import 'package:hidden_world/features/treasure_road/data/treasure_road_repository.dart';
import 'package:hidden_world/features/treasure_road/domain/treasure_road.dart';

void main() {
  late AppDatabase db;
  late DriftTreasureRoadRepository road;
  late DriftProgressRepository wallet;
  final now = DateTime(2026, 12, 15, 12);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    road = DriftTreasureRoadRepository(db);
    wallet = DriftProgressRepository(db);
  });
  tearDown(() => db.close());

  Future<void> steps(int n) async {
    for (var i = 0; i < n; i++) {
      await road.advance();
    }
  }

  test('a new player starts at the beginning', () async {
    expect(await road.watch().first, const RoadState());
  });

  test('the place on the road is saved', () async {
    await steps(4);
    final again = DriftTreasureRoadRepository(db);
    expect((await again.watch().first).step, 4);
  });

  test('a chest pays gold and free hints, once', () async {
    await steps(6);
    expect(await road.openNext(at: now), TreasureRoad.rewardFor(0, 0));
    expect(await road.openNext(at: now), TreasureRoad.rewardFor(0, 1));
    expect(await road.openNext(at: now), isNull);
    expect(await db.balanceOf(Currency.gold), 40 + 80);
    expect(await db.balanceOf(Currency.hint), 1);
  });

  test('falling keeps chests already reached', () async {
    await steps(5);
    await road.fall();
    final state = await road.watch().first;
    expect(state.step, 3);
    expect(state.ready, [0]);
  });

  test('the big chest starts the next round', () async {
    await steps(10);
    for (var i = 0; i < 3; i++) {
      await road.openNext(at: now);
    }
    expect(await road.watch().first, const RoadState(round: 1));
    expect(await db.balanceOf(Currency.hint), 1 + 3);
  });

  test('a free hint is used before any gold', () async {
    await steps(6);
    await road.openNext(at: now);
    await road.openNext(at: now);
    expect(await wallet.trySpendFreeHint(at: now), isTrue);
    expect(await wallet.trySpendFreeHint(at: now), isFalse);
    expect(await db.balanceOf(Currency.hint), 0);
  });
}
