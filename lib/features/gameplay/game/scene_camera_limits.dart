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
    this.maxCrop = 0.1,
  });

  final Vector2 sceneSize;
  final Vector2 viewportSize;

  /// How far players can zoom in, relative to the fully zoomed-out view:
  /// about as far as the scene pictures stay sharp.
  final double maxZoomFactor;

  /// How much of the scene's height may be left off screen, fully zoomed
  /// out, so that the picture fills the screen from side to side.
  final double maxCrop;

  /// Fully zoomed out.
  ///
  /// On a screen relatively wider than the scene the picture fills the
  /// width, cropping at most [maxCrop] of its height (top and bottom, in
  /// reach by dragging); a still wider screen keeps narrower bands at the
  /// sides. On a relatively narrower screen the whole height fills it and
  /// a thin band of the sides is cropped, in reach by zooming in.
  double get minZoom {
    final fitHeight = viewportSize.y / sceneSize.y;
    final fitWidth = viewportSize.x / sceneSize.x;
    return math.max(fitHeight, math.min(fitWidth, fitHeight / (1 - maxCrop)));
  }

  double get maxZoom => minZoom * maxZoomFactor;

  double clampZoom(double zoom) => zoom.clamp(minZoom, maxZoom);

  /// Keeps the camera centre where the view stays inside the scene.
  ///
  /// On an axis the whole scene fits in, it stays centred; fully zoomed
  /// out only the cropped part, if any, can be dragged into view.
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
