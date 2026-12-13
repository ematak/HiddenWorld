import 'dart:math' as math;

import '../../level/domain/level.dart';

/// The order the object strip lists a level's objects in.
///
/// A level's objects come in the order they were drawn, so neighbours in the
/// list sit next to each other in the scene too, and finding one gives the
/// next away. Here each next object is one of the farthest from the one
/// before it, picked by [random] among the few farthest so every play
/// differs.
List<HiddenObject> trayOrder(Level level, math.Random random) {
  final width = level.scene.width.toDouble();
  final height = level.scene.height.toDouble();
  math.Point<double> centre(HiddenObject object) {
    var x = 0.0;
    var y = 0.0;
    for (final p in object.hitArea) {
      x += p.x;
      y += p.y;
    }
    final n = math.max(1, object.hitArea.length);
    return math.Point(x / n * width, y / n * height);
  }

  final left = [...level.objects]..shuffle(random);
  if (left.isEmpty) return left;
  final order = [left.removeAt(0)];
  while (left.isNotEmpty) {
    final last = centre(order.last);
    left.sort(
      (a, b) =>
          centre(b).distanceTo(last).compareTo(centre(a).distanceTo(last)),
    );
    final choices = math.min(_choices, math.max(1, left.length ~/ 3));
    order.add(left.removeAt(random.nextInt(choices)));
  }
  return order;
}

/// How many of the farthest objects the next one is picked from.
const _choices = 4;
