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

  /// Fully zoomed out: the scene's whole height fills the viewport, from
  /// its top edge to its bottom edge. A relatively wider viewport shows
  /// thin bands at the sides; a narrower one crops a thin band of the
  /// sides, which the player reaches by zooming in.
  double get minZoom => viewportSize.y / sceneSize.y;

  double get maxZoom => minZoom * maxZoomFactor;

  double clampZoom(double zoom) => zoom.clamp(minZoom, maxZoom);

  /// Keeps the camera centre where the view stays inside the scene.
  ///
  /// Fully zoomed out the scene stays centred: the picture never slides
  /// until the player zooms in.
  Vector2 clampCenter(Vector2 center, double zoom) {
    if (zoom <= minZoom * (1 + 1e-6)) return sceneSize / 2;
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
