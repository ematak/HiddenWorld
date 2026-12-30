import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/golden_butterfly.dart';
import 'package:hidden_world/features/journey/domain/journey.dart';
import 'package:hidden_world/features/treasures/domain/treasure.dart';
import 'package:hidden_world/features/treasures/presentation/broken_picture.dart';

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  final journey = Journey.fromJson(_json('assets/levels/journey.json'));
  final treasures = Treasures.fromJson([
    _json('assets/levels/treasures.json'),
  ], journey);

  test('every place has a treasure with a piece and a clue per level', () {
    expect(treasures.all, hasLength(journey.home!.landmarks.length));
    expect(
      treasures.all.expand((t) => t.levels),
      orderedEquals(journey.levelIds),
    );
    for (final treasure in treasures.all) {
      expect(treasure.clues, hasLength(treasure.levels.length));
      expect(File(treasure.picture).existsSync(), isTrue);
    }
    expect(
      File(treasures.stories.single.medallion.picture).existsSync(),
      isTrue,
    );
    expect(File(GoldenButterfly.picture).existsSync(), isTrue);
  });

  test('a new finish finds its piece, a repeated one nothing', () {
    final first = treasures.all.first;
    final find = treasures.findAt(first.levels[0], {})!;
    expect(find.piece, 0);
    expect(find.pieces, {0});
    expect(find.clue, first.clues[0]);
    expect(find.completesTreasure, isFalse);
    expect(treasures.findAt(first.levels[0], {first.levels[0]}), isNull);
    expect(treasures.findAt('daily', {}), isNull);
  });

  test('the story keeps its order whichever piece is found first', () {
    final first = treasures.all.first;
    final find = treasures.findAt(first.levels.last, {})!;
    expect(find.piece, 5);
    expect(find.clue, first.clues.first);
    expect(find.completesTreasure, isFalse);
  });

  test('the last piece completes a treasure, the last level all', () {
    final first = treasures.all.first;
    final find = treasures.findAt(
      first.levels.last,
      first.levels.take(5).toSet(),
    )!;
    expect(find.completesTreasure, isTrue);
    expect(find.completesMedallion, isFalse);
    expect(find.slices, {0});
    expect(find.clue, first.clues.last);
    expect(first.prize(60).gold, 60 + Treasure.chestGold);

    final levels = journey.levelIds.toList();
    final end = treasures.findAt(
      levels.last,
      levels.toSet()..remove(levels.last),
    );
    expect(end!.completesMedallion, isTrue);
  });

  for (final count in [6, 11]) {
    test('$count pieces cover the picture and never overlap', () {
      final paths = [for (var i = 0; i < count; i++) piecePath(i, count, 100)];
      final random = math.Random(1);
      var bare = 0;
      for (var i = 0; i < 4000; i++) {
        final point = Offset(
          random.nextDouble() * 100,
          random.nextDouble() * 100,
        );
        final over = paths.where((path) => path.contains(point)).length;
        expect(over, lessThan(2), reason: '$point');
        if (over == 0) bare++;
      }
      // Only the cracks.
      expect(bare / 4000, lessThan(0.08));
    });
  }

  test('the butterfly comes, stays a moment and comes back', () {
    final rules = GoldenButterflyRules(random: math.Random(3));
    int ticks() {
      var count = 1;
      while (!rules.tick()) {
        count++;
      }
      return count;
    }

    expect(ticks(), GoldenButterflyRules.firstAfter);
    expect(rules.showing, isTrue);
    expect(ticks(), GoldenButterflyRules.stays);
    expect(rules.showing, isFalse);
    expect(ticks(), GoldenButterflyRules.gone);
    expect(rules.showing, isTrue);
  });

  test('the butterfly lies on nothing still hidden', () {
    final rules = GoldenButterflyRules(random: math.Random(3));
    // 25 objects, spread as in a level.
    final hidden = [
      for (var i = 0; i < 25; i++)
        Rect.fromLTWH(
          0.08 + (i % 5) * 0.19,
          0.08 + (i ~/ 5) * 0.19,
          0.05,
          0.04,
        ),
    ];
    for (var i = 0; i < 50; i++) {
      final spot = rules.place(hidden);
      expect(hidden.any((area) => area.inflate(0.02).contains(spot)), isFalse);
    }
  });
}
