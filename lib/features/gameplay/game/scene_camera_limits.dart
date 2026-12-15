import 'dart:math' as math;

import 'package:flame/extensions.dart';

/// Zoom and pan limits for the scene camera.
///
/// Pure math, separate from Flame components, so it is unit-testable.
class SceneCameraLimits {
  const SceneCameraLimits({
    required this.sceneSize,
    required this.viewportSize,
    this.maxZoomFactor = 3,
  });

  final Vector2 sceneSize;
  final Vector2 viewportSize;

  /// How far players can zoom in, relative to the fully zoomed-out view:
  /// about as far as the scene pictures stay sharp.
  final double maxZoomFactor;

  /// Fully zoomed out: the whole scene in view, on any screen. Bands left
  /// beside or above it show a blurred copy of the scene (SceneBackdrop),
  /// and nothing of the scene needs dragging into view.
  double get minZoom =>
      math.min(viewportSize.x / sceneSize.x, viewportSize.y / sceneSize.y);

  double get maxZoom => minZoom * maxZoomFactor;

  double clampZoom(double zoom) => zoom.clamp(minZoom, maxZoom);

  /// Keeps the camera centre where the view stays inside the scene.
  ///
  /// On an axis the whole scene fits in, it stays centred; fully zoomed
  /// out the scene does not move.
  Vector2 clampCenter(Vector2 center, double zoom) {
    final halfVisible = viewportSize / (2 * zoom);
    return Vector2(
      _clampAxis(center.x, halfVisible.x, sceneSize.x),
      _clampAxis(center.y, halfVisible.y, sceneSize.y),
    );
  }

  static double _clampAxis(double value, double halfVisible, double length) {
    // The view is wider than the scene on this axis: centre it.
    if (halfVisible * 2 >= length * (1 - 1e-6)) return length / 2;
    return value.clamp(halfVisible, length - halfVisible);
  }
}
