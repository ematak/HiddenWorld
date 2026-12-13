import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';

void main() {
  const catalog = LevelCatalog(
    worlds: [
      WorldEntry(
        id: 'w1',
        title: 'W1',
        levels: [
          LevelEntry(id: 'a', title: 'A', asset: 'a.json'),
          LevelEntry(id: 'b', title: 'B', asset: 'b.json'),
        ],
      ),
      WorldEntry(
        id: 'w2',
        title: 'W2',
        levels: [LevelEntry(id: 'c', title: 'C', asset: 'c.json')],
      ),
    ],
  );

  test('the next level is the following one in the same world', () {
    final next = catalog.levelAfter('a');
    expect(next?.world.id, 'w1');
    expect(next?.level.id, 'b');
  });

  test('after the last level of a world comes the next world', () {
    final next = catalog.levelAfter('b');
    expect(next?.world.id, 'w2');
    expect(next?.level.id, 'c');
  });

  test('the very last level and unknown ids have no next level', () {
    expect(catalog.levelAfter('c'), isNull);
    expect(catalog.levelAfter('missing'), isNull);
  });

  test('the level to play is the first one not finished', () {
    expect(catalog.nextToPlay({})?.level.id, 'a');
    expect(catalog.nextToPlay({})?.number, 1);
    final next = catalog.nextToPlay({'a', 'b'});
    expect(next?.level.id, 'c');
    expect(next?.number, 3);
  });

  test('nothing is left to play once every level is done', () {
    expect(catalog.nextToPlay({'a', 'b', 'c'}), isNull);
  });
}
