import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/camera.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/game.dart';
import 'package:flutter/animation.dart' show Curves;

import '../../level/domain/level.dart';
import '../domain/game_session.dart';
import '../domain/scene_hit_tester.dart';
import 'scene_camera_limits.dart';
import 'scene_effects.dart';

/// Decides what a tap at [point] did. Supplied by the Flutter side, which
/// owns the game rules; the game only draws.
typedef SceneTapHandler = TapOutcome Function(
  ScenePoint point, {
  required double tolerance,
});

/// Renders a level's scene and handles camera movement and tap feedback.
///
/// The world's coordinate system is the scene image's pixels. Gestures come
/// from the Flutter widget around the game ([panBy], [zoomBy], [tapAt]), so
/// tap-versus-pan disambiguation is Flutter's tested gesture arena.
class HiddenObjectGame extends FlameGame {
  HiddenObjectGame({
    required this.level,
    required this.sceneImage,
    required this.onSceneTap,
  });

  final Level level;
  final ui.Image sceneImage;
  final SceneTapHandler onSceneTap;

  /// How far (logical pixels on screen) a tap may land outside an object and
  /// still hit it: about a fingertip's radius.
  static const double touchTolerance = 20;

  late final Vector2 _sceneSize = Vector2(
    level.scene.width.toDouble(),
    level.scene.height.toDouble(),
  );
  SceneCameraLimits? _limits;

  Viewfinder get _viewfinder => camera.viewfinder;

  double get zoom => _viewfinder.zoom;

  Vector2 get cameraCenter => _viewfinder.position.clone();

  @override
  Future<void> onLoad() async {
    // The image is drawn at the scene's declared size, so hit areas stay
    // correct even if a lower-resolution image ships for small devices.
    await world.add(
      SpriteComponent(sprite: Sprite(sceneImage), size: _sceneSize),
    );
    _viewfinder.anchor = Anchor.center;
    _viewfinder.position = _sceneSize / 2;
    _fitToViewport(resetZoom: true);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) _fitToViewport(resetZoom: false);
  }

  void _fitToViewport({required bool resetZoom}) {
    final limits = SceneCameraLimits(
      sceneSize: _sceneSize,
      viewportSize: size.clone(),
    );
    _limits = limits;
    _viewfinder.zoom = resetZoom
        ? limits.minZoom
        : limits.clampZoom(_viewfinder.zoom);
    _clampPosition();
  }

  void _clampPosition() {
    final limits = _limits;
    if (limits == null) return;
    _viewfinder.position = limits.clampCenter(
      _viewfinder.position,
      _viewfinder.zoom,
    );
  }

  /// Moves the view by a finger drag of [screenDelta] logical pixels.
  void panBy(Vector2 screenDelta) {
    _viewfinder.position = _viewfinder.position - screenDelta / zoom;
    _clampPosition();
  }

  /// Zooms by [factor], keeping the scene point under [screenFocus] still,
  /// as a pinch is expected to.
  void zoomBy(double factor, Vector2 screenFocus) {
    final limits = _limits;
    if (limits == null) return;
    final before = camera.globalToLocal(screenFocus);
    _viewfinder.zoom = limits.clampZoom(zoom * factor);
    final after = camera.globalToLocal(screenFocus);
    _viewfinder.position = _viewfinder.position + (before - after);
    _clampPosition();
  }

  /// Handles a tap at [screenPoint]: asks the rules what it hit and shows
  /// the matching feedback.
  TapOutcome tapAt(Vector2 screenPoint) {
    final scene = camera.globalToLocal(screenPoint);
    final outcome = onSceneTap((
      x: scene.x,
      y: scene.y,
    ), tolerance: touchTolerance / zoom);

    // Keep feedback a constant size on screen whatever the zoom.
    final screenUnit = 1 / zoom;
    switch (outcome) {
      case ObjectFound(:final object):
        _removeHints(object.id);
        final polygon = _scenePolygon(object);
        world.addAll([
          FoundMarker(polygon, strokeWidth: 3 * screenUnit),
          FoundBurst(center: _centroid(polygon), radius: 28 * screenUnit),
        ]);
      case Miss():
        world.add(MissMarker(center: scene, radius: 18 * screenUnit));
      case AlreadyFound() || SessionOver():
        break;
    }
    return outcome;
  }

  /// Points the player at [object]: glides the camera over it and rings it.
  void showHint(HiddenObject object) {
    final polygon = _scenePolygon(object);
    final center = _centroid(polygon);
    final reach = polygon
        .map((p) => center.distanceTo(Vector2(p.x, p.y)))
        .reduce(math.max);
    final screenUnit = 1 / zoom;
    _removeHints(object.id);
    world.add(
      HintMarker(
        objectId: object.id,
        center: center,
        // Never smaller than a fingertip on screen.
        radius: math.max(reach * 1.3, 32 * screenUnit),
        strokeWidth: 4 * screenUnit,
      ),
    );

    final limits = _limits;
    if (limits == null) return;
    _viewfinder.children.whereType<MoveEffect>().toList().forEach(
      (effect) => effect.removeFromParent(),
    );
    _viewfinder.add(
      MoveEffect.to(
        limits.clampCenter(center, zoom),
        EffectController(duration: 0.4, curve: Curves.easeInOut),
      ),
    );
  }

  void _removeHints(String objectId) {
    for (final marker in world.children.whereType<HintMarker>().toList()) {
      if (marker.objectId == objectId) marker.removeFromParent();
    }
  }

  List<ScenePoint> _scenePolygon(HiddenObject object) => [
    for (final p in object.hitArea)
      (x: p.x * _sceneSize.x, y: p.y * _sceneSize.y),
  ];

  static Vector2 _centroid(List<ScenePoint> polygon) {
    final sum = Vector2.zero();
    for (final p in polygon) {
      sum.add(Vector2(p.x, p.y));
    }
    return sum / polygon.length.toDouble();
  }
}
