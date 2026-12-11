import 'dart:math' as math;

import 'package:flame/extensions.dart';

/// Zoom and pan limits that keep the scene filling the screen.
///
/// Pure math, separate from Flame components, so it is unit-testable.
class SceneCameraLimits {
  const SceneCameraLimits({
    required this.sceneSize,
    required this.viewportSize,
    this.maxZoomFactor = 4,
  });

  final Vector2 sceneSize;
  final Vector2 viewportSize;

  /// How far players can zoom in, relative to the fully zoomed-out view.
  final double maxZoomFactor;

  /// Fully zoomed out: the scene covers the whole viewport with no empty
  /// bars. Any part cropped by a different aspect ratio is reachable by
  /// panning.
  double get minZoom =>
      math.max(viewportSize.x / sceneSize.x, viewportSize.y / sceneSize.y);

  double get maxZoom => minZoom * maxZoomFactor;

  double clampZoom(double zoom) => zoom.clamp(minZoom, maxZoom);

  /// Keeps the camera centre where the view stays inside the scene.
  Vector2 clampCenter(Vector2 center, double zoom) {
    final halfVisible = viewportSize / (2 * zoom);
    return Vector2(
      _clampAxis(center.x, halfVisible.x, sceneSize.x),
      _clampAxis(center.y, halfVisible.y, sceneSize.y),
    );
  }

  static double _clampAxis(double value, double halfVisible, double length) {
    // The view is wider than the scene on this axis: centre it.
    if (halfVisible * 2 >= length) return length / 2;
    return value.clamp(halfVisible, length - halfVisible);
  }
}
