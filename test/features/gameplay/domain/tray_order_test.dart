import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/gameplay/domain/object_distance.dart';
import 'package:hidden_world/features/gameplay/domain/tray_order.dart';

import '../../../helpers/level_fixtures.dart';
import '../../../helpers/side_by_side.dart';

void main() {
  // A 5 x 5 grid of objects, listed row by row: as drawn, neighbours in the
  // list are neighbours in the scene.
  final level = testLevel(
    objects: [
      for (var row = 0; row < 5; row++)
        for (var col = 0; col < 5; col++)
          testObject(
            'o$row$col',
            left: 0.05 + col * 0.18,
            top: 0.05 + row * 0.18,
            size: 0.05,
          ),
    ],
  );

  test('lists every object once', () {
    final order = trayOrder(level, math.Random(1));

    expect(
      order.map((o) => o.id).toSet(),
      level.objects.map((o) => o.id).toSet(),
    );
    expect(order, hasLength(level.objects.length));
  });

  test('no two objects near each other are ever side by side', () {
    final near = NearObjects(level);
    for (var seed = 0; seed < 10; seed++) {
      final ids = [for (final o in level.objects) o.id]
        ..shuffle(math.Random(seed));
      final found = <String>[];
      for (final id in ids) {
        final order = trayOrder(level, math.Random(seed), found: found);
        expect(order.map((o) => o.id).toSet(), ids.toSet());
        expect(sideBySide(level, near, order, found), isEmpty);
        found.add(id);
      }
    }
  });

  test('two near ones left at the end keep a found one between them', () {
    final three = testLevel(
      objects: [
        testObject('a', left: 0.1, top: 0.1, size: 0.05),
        testObject('b', left: 0.15, top: 0.1, size: 0.05),
        testObject('far', left: 0.9, top: 0.9, size: 0.05),
      ],
    );
    final order = trayOrder(three, math.Random(1), found: ['far']);
    expect(order[1].id, 'far');
  });

  test('a find away from near ones only takes its object out', () {
    var same = 0;
    for (var seed = 0; seed < 20; seed++) {
      List<String> ids(List<String> found) => trayOrder(
        level,
        math.Random(seed),
        found: found,
      ).map((o) => o.id).toList();
      final before = ids(const []);
      final after = ids([before[12]]);
      if (after.join() ==
          ([...before]
                ..remove(before[12])
                ..add(before[12]))
              .join()) {
        same++;
      }
    }
    expect(same, greaterThan(5));
  });

  test('the same seed gives the same order, another seed another', () {
    List<String> ids(int seed) =>
        trayOrder(level, math.Random(seed)).map((o) => o.id).toList();

    expect(ids(7), ids(7));
    expect(ids(7), isNot(ids(8)));
  });
}
