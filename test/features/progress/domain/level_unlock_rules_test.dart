import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';
import 'package:hidden_world/features/progress/domain/level_progress.dart';
import 'package:hidden_world/features/progress/domain/level_unlock_rules.dart';

void main() {
  const world = WorldEntry(
    id: 'w',
    title: 'W',
    levels: [
      LevelEntry(id: 'a', title: 'A', asset: 'a.json'),
      LevelEntry(id: 'b', title: 'B', asset: 'b.json'),
      LevelEntry(id: 'c', title: 'C', asset: 'c.json'),
    ],
  );
  const done = LevelProgress(levelId: 'a', bestStars: 1, completions: 1);

  test('only the first level is open for a new player', () {
    expect(isLevelUnlocked(world, 0, const {}), isTrue);
    expect(isLevelUnlocked(world, 1, const {}), isFalse);
    expect(isLevelUnlocked(world, 2, const {}), isFalse);
  });

  test('completing a level opens the next one only', () {
    final progress = {'a': done};
    expect(isLevelUnlocked(world, 1, progress), isTrue);
    expect(isLevelUnlocked(world, 2, progress), isFalse);
  });
}
