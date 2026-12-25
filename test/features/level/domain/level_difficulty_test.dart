import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';
import 'package:hidden_world/features/level/domain/level_difficulty.dart';

void main() {
  test('every fifth level is challenging and every tenth hard', () {
    final difficulties = [
      for (var n = 1; n <= 20; n++) LevelDifficulty.forNumber(n),
    ];
    expect(
      [
        for (var i = 0; i < difficulties.length; i++)
          if (difficulties[i] != LevelDifficulty.normal)
            (i + 1, difficulties[i]),
      ],
      [
        (5, LevelDifficulty.challenging),
        (10, LevelDifficulty.hard),
        (15, LevelDifficulty.challenging),
        (20, LevelDifficulty.hard),
      ],
    );
  });

  test('levels are counted across worlds', () {
    LevelEntry entry(String id) =>
        LevelEntry(id: id, title: id, asset: '$id.json');
    final catalog = LevelCatalog(
      worlds: [
        WorldEntry(
          id: 'a',
          title: 'A',
          levels: [for (var i = 1; i <= 3; i++) entry('a$i')],
        ),
        WorldEntry(
          id: 'b',
          title: 'B',
          levels: [for (var i = 1; i <= 3; i++) entry('b$i')],
        ),
      ],
    );

    expect(catalog.numberOf('a1'), 1);
    expect(catalog.numberOf('b2'), 5);
    expect(catalog.numberOf('zz'), isNull);
    expect(catalog.difficultyOf('b2'), LevelDifficulty.challenging);
    expect(catalog.difficultyOf('b3'), LevelDifficulty.normal);
    expect(catalog.difficultyOf('zz'), LevelDifficulty.normal);
  });

  test('the time to find something follows the level\'s place', () {
    final catalog = LevelCatalog(
      worlds: [
        WorldEntry(
          id: 'w',
          title: 'W',
          levels: [
            for (var i = 1; i <= 70; i++)
              LevelEntry(id: 'l$i', title: 'l$i', asset: 'l$i.json'),
          ],
        ),
      ],
    );

    // The first two are calm.
    expect(catalog.searchSecondsOf('l1'), isNull);
    expect(catalog.searchSecondsOf('l2'), isNull);
    expect(catalog.searchSecondsOf('l3'), 45);
    expect(catalog.searchSecondsOf('l5'), 30);
    expect(catalog.searchSecondsOf('l6'), 45);
    expect(catalog.searchSecondsOf('l10'), 25);
    // 35 is Zorlu and 70 Usta, but both are flashlight levels.
    expect(catalog.searchSecondsOf('l35'), isNull);
    expect(catalog.searchSecondsOf('l70'), isNull);
    expect(catalog.searchSecondsOf('unknown'), isNull);
  });
}
