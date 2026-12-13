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
import 'scene_ambience.dart';
import 'scene_camera_limits.dart';
import 'scene_effects.dart';

/// Decides what a tap at [point] did. Supplied by the Flutter side, which
/// owns the game rules; the game only draws.
/// Hands a found object's layer, and where it is on screen (in the
/// game widget's coordinates), to the Flutter side to animate.
typedef ObjectCollectedHandler = void Function(
  String objectId,
  ui.Image image,
  ui.Rect screenRect,
);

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
    this.objectSprites = const {},
    this.onObjectCollected,
  });

  /// When set, a found layer is lifted out of the scene at once and handed
  /// over here (to fly to the list); otherwise it vanishes in place.
  final ObjectCollectedHandler? onObjectCollected;

  final Level level;
  final ui.Image sceneImage;

  /// Ids of the objects still drawn as their own layer.
  Iterable<String> get layeredObjectIds => _layers.keys;
  final SceneTapHandler onSceneTap;

  /// Decoded layers of the objects that have one, by object id. Such an
  /// object is drawn over the scene and leaves it once found.
  final Map<String, ui.Image> objectSprites;

  final Map<String, ObjectLayer> _layers = {};

  /// How far (logical pixels on screen) a tap may land outside an object and
  /// still hit it: about a fingertip's radius.
  static const double touchTolerance = 20;

  late final Vector2 _sceneSize = Vector2(
    level.scene.width.toDouble(),
    level.scene.height.toDouble(),
  );
  SceneCameraLimits? _limits;

  /// Shows in the thin bars beside a scene that does not fill the view:
  /// the dark wood of the panels round it.
  @override
  ui.Color backgroundColor() => const ui.Color(0xFF3A2414);

  Viewfinder get _viewfinder => camera.viewfinder;

  double get zoom => _viewfinder.zoom;

  Vector2 get cameraCenter => _viewfinder.position.clone();

  @override
  Future<void> onLoad() async {
    // The image is drawn at the scene's declared size, so hit areas stay
    // correct even if a lower-resolution image ships for small devices.
    final mirrored = level.scene.mirrored;
    final scene = SpriteComponent(
      sprite: Sprite(sceneImage),
      size: _sceneSize,
      paint: smoothPaint(),
    );
    if (mirrored) scene.flipHorizontallyAroundCenter();
    await world.add(scene);
    // Scenery objects are drawn like the others, but never found.
    final layered = [...level.objects, ...level.decor].where(
      (object) => object.sprite != null && objectSprites[object.id] != null,
    );
    for (final object in layered) {
      final sprite = object.sprite!;
      _layers[object.id] = ObjectLayer(
        image: objectSprites[object.id]!,
        position: Vector2(
          sprite.left * _sceneSize.x,
          sprite.top * _sceneSize.y,
        ),
        size: Vector2(
          sprite.width * _sceneSize.x,
          sprite.height * _sceneSize.y,
        ),
        // Over the scene and its glows, under the feedback markers.
        priority: ambiencePriority + 1 + sprite.layer,
        mirrored: mirrored,
      );
    }
    await world.addAll(_layers.values);
    final effects = level.effects;
    if (effects != null) await world.addAll(ambienceFor(effects, _sceneSize));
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
      case ObjectFound(
        :final object,
        :final combo,
        :final points,
        :final timeBonus,
      ):
        _removeHints(object.id);
        final polygon = _scenePolygon(object);
        final center = _centroid(polygon);
        final layer = _layers.remove(object.id);
        final bonus = timeBonus.inSeconds;
        world.addAll([
          // A layered object leaves the scene; one painted into the
          // picture keeps an outline instead.
          if (layer == null) FoundMarker(polygon, strokeWidth: 3 * screenUnit),
          FoundBurst(center: center, radius: 28 * screenUnit),
          SparkleBurst(center: center, unit: screenUnit),
          ScorePopup(
            center: center,
            unit: screenUnit,
            bounds: camera.visibleWorldRect,
            lines: [
              if (combo > 1) 'Kombo x$combo',
              '+$points',
              if (bonus > 0) '+$bonus sn',
            ],
          ),
        ]);
        if (layer != null) _collect(object.id, layer);
      case Miss():
        world.add(MissMarker(center: scene, radius: 18 * screenUnit));
      case AlreadyFound() || SessionOver():
        break;
    }
    return outcome;
  }

  void _collect(String objectId, ObjectLayer layer) {
    final handler = onObjectCollected;
    if (handler == null) {
      layer.vanish();
      return;
    }
    final topLeft = camera.localToGlobal(layer.position - layer.size / 2);
    final bottomRight = camera.localToGlobal(layer.position + layer.size / 2);
    layer.removeFromParent();
    handler(
      objectId,
      objectSprites[objectId]!,
      ui.Rect.fromPoints(topLeft.toOffset(), bottomRight.toOffset()),
    );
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
