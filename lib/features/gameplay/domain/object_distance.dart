import 'dart:math' as math;

import '../../level/domain/level.dart';

/// Which of a level's objects are near each other in the scene: a table by
/// their places in [Level.objects].
class NearObjects {
  factory NearObjects(Level level) {
    final side = math.min(level.scene.width, level.scene.height).toDouble();
    final boxes = [
      for (final object in level.objects) _boxOf(object, level.scene),
    ];
    return NearObjects._([
      for (final a in boxes) [for (final b in boxes) _near(a, b, side)],
    ]);
  }

  const NearObjects._(this._table);

  /// Two objects are near when their middles are closer than this part of
  /// the scene's shorter side...
  static const double middles = 1 / 3;

  /// ...or when less than this part of it is free between them, which also
  /// catches large objects lying side by side.
  static const double gap = 1 / 8;

  final List<List<bool>> _table;

  bool call(int a, int b) => _table[a][b];

  static math.Rectangle<double> _boxOf(HiddenObject object, SceneImage scene) {
    final xs = [for (final p in object.hitArea) p.x * scene.width];
    final ys = [for (final p in object.hitArea) p.y * scene.height];
    return math.Rectangle.fromPoints(
      math.Point(xs.reduce(math.min), ys.reduce(math.min)),
      math.Point(xs.reduce(math.max), ys.reduce(math.max)),
    );
  }

  static bool _near(
    math.Rectangle<double> p,
    math.Rectangle<double> q,
    double side,
  ) {
    final dx = (p.left + p.width / 2) - (q.left + q.width / 2);
    final dy = (p.top + p.height / 2) - (q.top + q.height / 2);
    if (math.sqrt(dx * dx + dy * dy) < side * middles) return true;
    final freeX = math.max(0, dx.abs() - (p.width + q.width) / 2);
    final freeY = math.max(0, dy.abs() - (p.height + q.height) / 2);
    return math.sqrt(freeX * freeX + freeY * freeY) < side * gap;
  }
}
