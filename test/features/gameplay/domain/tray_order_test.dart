import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/gameplay/domain/tray_order.dart';
import 'package:hidden_world/features/level/domain/level.dart';

import '../../../helpers/level_fixtures.dart';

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

  double meanStep(List<HiddenObject> order) {
    math.Point<double> centre(HiddenObject o) => math.Point(
      o.hitArea.map((p) => p.x).reduce((a, b) => a + b) /
          o.hitArea.length *
          testSceneWidth,
      o.hitArea.map((p) => p.y).reduce((a, b) => a + b) /
          o.hitArea.length *
          testSceneHeight,
    );
    var total = 0.0;
    for (var i = 1; i < order.length; i++) {
      total += centre(order[i - 1]).distanceTo(centre(order[i]));
    }
    return total / (order.length - 1);
  }

  test('lists every object once', () {
    final order = trayOrder(level, math.Random(1));

    expect(
      order.map((o) => o.id).toSet(),
      level.objects.map((o) => o.id).toSet(),
    );
    expect(order, hasLength(level.objects.length));
  });

  test('neighbours in the scene are far apart in the list', () {
    for (var seed = 0; seed < 20; seed++) {
      final order = trayOrder(level, math.Random(seed));
      expect(
        meanStep(order),
        greaterThan(meanStep(level.objects) * 1.5),
        reason: 'seed $seed',
      );
    }
  });

  test('the same seed gives the same order, another seed another', () {
    List<String> ids(int seed) =>
        trayOrder(level, math.Random(seed)).map((o) => o.id).toList();

    expect(ids(7), ids(7));
    expect(ids(7), isNot(ids(8)));
  });
}
