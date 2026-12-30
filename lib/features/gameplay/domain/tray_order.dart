import 'dart:math' as math;

import '../../level/domain/level.dart';
import 'object_distance.dart';

/// The order the object strip lists a level's objects in: what is left to
/// find, then the [found] ones, in the order they were found.
///
/// Two objects near each other in the scene (see [NearObjects]) are never
/// next to each other in the list, or finding one would give the other
/// away. A find brings the two beside it together; when those are near each
/// other, as few objects as possible move, and the ones at the far end of
/// the list first. With so few left that no order will do, a found one
/// stays between the two.
///
/// The same [random] seed and finds give the same order, so it can be
/// worked out afresh on every build.
List<HiddenObject> trayOrder(
  Level level,
  math.Random random, {
  Iterable<String> found = const [],
}) {
  final objects = level.objects;
  final near = NearObjects(level);
  // Objects by their places in the level from here on.
  var left = _start(objects.length, near, random);
  final done = <int>[];
  for (final id in found) {
    final at = left.indexWhere((i) => objects[i].id == id);
    if (at == -1) continue;
    done.add(left.removeAt(at));
    left = _mended(left, near);
  }
  final order = <int>[];
  for (final i in left) {
    if (order.isNotEmpty && done.isNotEmpty && near(order.last, i)) {
      order.add(done.removeAt(0));
    }
    order.add(i);
  }
  return [for (final i in order.followedBy(done)) objects[i]];
}

/// Shuffles tried before the best of them is taken.
const _tries = 30;

List<int> _start(int count, NearObjects near, math.Random random) {
  var best = <int>[];
  var fewest = count + 1;
  for (var i = 0; i < _tries && fewest > 0; i++) {
    final order = _mended(
      List.generate(count, (i) => i)..shuffle(random),
      near,
    );
    final broken = _broken(order, near);
    if (broken < fewest) {
      best = order;
      fewest = broken;
    }
  }
  return best;
}

/// How many neighbours in [order] are near each other in the scene.
int _broken(List<int> order, NearObjects near) {
  var count = 0;
  for (var i = 1; i < order.length; i++) {
    if (near(order[i - 1], order[i])) count++;
  }
  return count;
}

/// [order] with near neighbours parted, one change at a time: an object
/// moved elsewhere or, when that does not help, a stretch turned round.
/// Among equally good changes the one farthest down the list is made, where
/// the player is not looking.
List<int> _mended(List<int> order, NearObjects near) {
  var current = order;
  var broken = _broken(current, near);
  while (broken > 0) {
    List<int>? better;
    var fewest = broken;
    var farthest = -1;
    void consider(List<int> changed, int from) {
      final count = _broken(changed, near);
      if (count < fewest ||
          (count == fewest && count < broken && from > farthest)) {
        better = changed;
        fewest = count;
        farthest = from;
      }
    }

    final n = current.length;
    for (var from = 0; from < n; from++) {
      for (var to = 0; to < n; to++) {
        if (from == to) continue;
        final changed = [...current];
        changed.insert(to, changed.removeAt(from));
        consider(changed, math.min(from, to));
      }
    }
    if (better == null) {
      for (var from = 0; from < n - 1; from++) {
        for (var to = from + 2; to <= n; to++) {
          consider([
            ...current.take(from),
            ...current.sublist(from, to).reversed,
            ...current.skip(to),
          ], from);
        }
      }
    }
    final next = better;
    if (next == null) return current;
    current = next;
    broken = fewest;
  }
  return current;
}
