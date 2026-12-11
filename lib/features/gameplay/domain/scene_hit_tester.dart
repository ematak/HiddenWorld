import 'dart:math' as math;

import '../../level/domain/level.dart';

/// A point in scene pixel space: (0, 0) is the image's top-left corner.
typedef ScenePoint = ({double x, double y});

/// Finds which hidden object, if any, lies under a tap on the scene.
///
/// Works in scene pixels (not normalized units) so the touch tolerance is a
/// true distance even when the scene is not square.
class SceneHitTester {
  SceneHitTester(Level level)
    : _shapes = [
        for (final object in level.objects)
          _ObjectShape(object, [
            for (final p in object.hitArea)
              (x: p.x * level.scene.width, y: p.y * level.scene.height),
          ]),
      ];

  final List<_ObjectShape> _shapes;

  /// Returns the object at [point], considering only objects that pass
  /// [where].
  ///
  /// An object whose polygon contains the point wins; when several do (small
  /// objects drawn over bigger ones) the smallest wins. Otherwise the nearest
  /// object whose outline is within [tolerance] pixels is returned, so a
  /// finger landing just beside a small object still counts.
  HiddenObject? objectAt(
    ScenePoint point, {
    required double tolerance,
    bool Function(HiddenObject object)? where,
  }) {
    _ObjectShape? inside;
    _ObjectShape? nearest;
    var nearestDistance = double.infinity;

    for (final shape in _shapes) {
      if (where != null && !where(shape.object)) continue;

      if (polygonContains(shape.polygon, point)) {
        if (inside == null || shape.area < inside.area) inside = shape;
      } else if (inside == null) {
        final distance = distanceToPolygon(shape.polygon, point);
        if (distance <= tolerance && distance < nearestDistance) {
          nearest = shape;
          nearestDistance = distance;
        }
      }
    }
    return (inside ?? nearest)?.object;
  }
}

class _ObjectShape {
  _ObjectShape(this.object, this.polygon) : area = polygonArea(polygon);

  final HiddenObject object;
  final List<ScenePoint> polygon;
  final double area;
}

/// Even-odd ray casting; works for concave polygons.
bool polygonContains(List<ScenePoint> polygon, ScenePoint p) {
  var inside = false;
  for (var i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
    final a = polygon[i];
    final b = polygon[j];
    final crosses =
        (a.y > p.y) != (b.y > p.y) &&
        p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x;
    if (crosses) inside = !inside;
  }
  return inside;
}

/// Shortest distance from [p] to the polygon's outline.
double distanceToPolygon(List<ScenePoint> polygon, ScenePoint p) {
  var best = double.infinity;
  for (var i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
    best = math.min(best, _distanceToSegment(p, polygon[j], polygon[i]));
  }
  return best;
}

/// Shoelace formula.
double polygonArea(List<ScenePoint> polygon) {
  var sum = 0.0;
  for (var i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
    sum += polygon[j].x * polygon[i].y - polygon[i].x * polygon[j].y;
  }
  return sum.abs() / 2;
}

double _distanceToSegment(ScenePoint p, ScenePoint a, ScenePoint b) {
  final dx = b.x - a.x;
  final dy = b.y - a.y;
  final lengthSquared = dx * dx + dy * dy;
  final t = lengthSquared == 0
      ? 0.0
      : (((p.x - a.x) * dx + (p.y - a.y) * dy) / lengthSquared).clamp(0.0, 1.0);
  final cx = a.x + t * dx - p.x;
  final cy = a.y + t * dy - p.y;
  return math.sqrt(cx * cx + cy * cy);
}
