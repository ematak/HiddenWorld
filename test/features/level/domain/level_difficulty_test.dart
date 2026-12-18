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

  test('Zorlu and Usta levels race a clock that grows with the list', () {
    expect(LevelDifficulty.normal.timeLimitFor(15), isNull);
    expect(LevelDifficulty.challenging.timeLimitFor(21), 252);
    expect(LevelDifficulty.hard.timeLimitFor(25), 250);
  });

  test('a flashlight level has no clock, even when Zorlu or Usta', () {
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

    expect(catalog.timeLimitOf('l4', 15), isNull);
    expect(catalog.timeLimitOf('l5', 21), 252);
    expect(catalog.timeLimitOf('l10', 25), 250);
    // 35 is Zorlu and 70 Usta, but both are flashlight levels.
    expect(catalog.timeLimitOf('l35', 21), isNull);
    expect(catalog.timeLimitOf('l70', 25), isNull);
    expect(catalog.timeLimitOf('unknown', 25), isNull);
  });
}
