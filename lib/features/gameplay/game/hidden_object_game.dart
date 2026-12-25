import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/camera.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/animation.dart' show Curves;
import 'package:flutter/foundation.dart' show ValueNotifier;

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

  /// Clear: beside a scene that does not fill the view, the widget behind
  /// the game shows (a blurred copy of the scene).
  @override
  ui.Color backgroundColor() => const ui.Color(0x00000000);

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
    _takeOver();
    _viewfinder.position = _viewfinder.position - screenDelta / zoom;
    _clampPosition();
  }

  /// Zooms by [factor], keeping the scene point under [screenFocus] still,
  /// as a pinch is expected to.
  void zoomBy(double factor, Vector2 screenFocus) {
    final limits = _limits;
    if (limits == null) return;
    _takeOver();
    final before = camera.globalToLocal(screenFocus);
    _viewfinder.zoom = limits.clampZoom(zoom * factor);
    final after = camera.globalToLocal(screenFocus);
    _viewfinder.position = _viewfinder.position + (before - after);
    _clampPosition();
  }

  /// Handles a tap at [screenPoint]: asks the rules what it hit and shows
  /// the matching feedback. A tap beside the picture (on the bands a wide
  /// screen shows) is no tap at all: null, never a miss.
  TapOutcome? tapAt(Vector2 screenPoint) {
    final scene = camera.globalToLocal(screenPoint);
    if (scene.x < 0 ||
        scene.y < 0 ||
        scene.x > _sceneSize.x ||
        scene.y > _sceneSize.y) {
      return null;
    }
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
        world.add(MissMarker(center: scene, radius: 16 * screenUnit));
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

  /// How much closer than fully zoomed out a hint brings the view, at
  /// least: fully zoomed out the camera cannot move, and the object is
  /// small.
  static const double hintZoomFactor = 1.6;

  /// How long the camera takes to reach a hinted object, in seconds.
  static const double hintGlideSeconds = 0.5;

  /// How long the camera takes to go back after a hint, in seconds.
  static const double returnSeconds = 0.6;

  /// How much closer than fully zoomed out the tour shows the scene.
  static const double tourZoomFactor = 2.2;

  /// The tour's stops, as fractions of the scene: along the top, down,
  /// back across the middle, down, along the bottom; a slow look round.
  static const List<(double, double)> tourStops = [
    (0, 0),
    (1, 0),
    (1, 0.5),
    (0, 0.5),
    (0, 1),
    (1, 1),
  ];

  /// Seconds for the tour's first move in, for each move across the
  /// scene, for each move down and for the stop at each corner: slow
  /// enough to look as it passes.
  static const double tourInSeconds = 1.2;
  static const double tourAcrossSeconds = 3.6;
  static const double tourDownSeconds = 2.0;
  static const double tourHoldSeconds = 0.6;

  /// True while the camera tours the scene by itself.
  final ValueNotifier<bool> touring = ValueNotifier(false);

  /// True while the player has the scene closer than whole. False during
  /// the camera's own moves: a hint and the tour go back by themselves.
  final ValueNotifier<bool> zoomedIn = ValueNotifier(false);

  /// Camera moves still to make, the current one first.
  final List<_CameraLeg> _legs = [];

  /// The view before a hint took the camera, to go back to after it.
  _View? _beforeHint;

  /// The view the tour started from, to go back to at its end.
  _View? _tourStart;

  _View get _view => (position: _viewfinder.position.clone(), zoom: zoom);

  /// The player moved the camera: every automatic move stops, and the view
  /// stays where the player put it.
  void _takeOver() {
    _legs.clear();
    _beforeHint = null;
    _tourStart = null;
    touring.value = false;
  }

  @override
  void update(double dt) {
    super.update(dt);
    final limits = _limits;
    // A hair over: a pinch rarely ends on exactly the smallest zoom.
    zoomedIn.value =
        limits != null &&
        _legs.isEmpty &&
        _beforeHint == null &&
        zoom > limits.minZoom * 1.02;
    if (_legs.isEmpty) return;
    final leg = _legs.first;
    leg.from ??= _view;
    leg.age += dt;
    final from = leg.from!;
    final t = Curves.easeInOut.transform(
      leg.seconds <= 0 ? 1 : (leg.age / leg.seconds).clamp(0.0, 1.0),
    );
    _viewfinder.zoom = ui.lerpDouble(from.zoom, leg.to.zoom, t)!;
    _viewfinder.position =
        from.position + (leg.to.position - from.position) * t;
    _clampPosition();
    if (t < 1) return;
    _legs.removeAt(0);
    if (_legs.isEmpty && touring.value) {
      touring.value = false;
      _tourStart = null;
    }
  }

  /// Points the player at [object]: zooms in and glides the camera over it,
  /// and rings it. Returns where it is in the scene and how far it reaches
  /// from there, for the magnifier drawn over it. The ring shows after
  /// [ringDelay] seconds. [endHint] takes the camera back.
  ({ScenePoint center, double reach}) showHint(
    HiddenObject object, {
    double ringDelay = 0,
  }) {
    final polygon = _scenePolygon(object);
    final center = _centroid(polygon);
    final reach = polygon
        .map((p) => center.distanceTo(Vector2(p.x, p.y)))
        .reduce(math.max);
    final limits = _limits;
    // Back to where the player was: before the tour, if one was running;
    // before the first hint, if one is still showing.
    final back = _tourStart ?? _beforeHint ?? _view;
    _tourStart = null;
    touring.value = false;
    final toZoom = limits == null
        ? zoom
        : limits.clampZoom(
            math.max(back.zoom, limits.minZoom * hintZoomFactor),
          );
    // Sized for the view the player comes back to, where the ring is seen
    // once the magnifier has gone.
    final screenUnit = 1 / back.zoom;
    _removeHints(object.id);
    world.add(
      HintMarker(
        objectId: object.id,
        center: center,
        // Never smaller than a fingertip on screen.
        radius: math.max(reach * 1.3, 32 * screenUnit),
        strokeWidth: 4 * screenUnit,
        delay: ringDelay,
      ),
    );
    _legs.clear();
    if (limits != null) {
      _beforeHint = back;
      _legs.add(
        _CameraLeg(
          to: (position: limits.clampCenter(center, toZoom), zoom: toZoom),
          seconds: hintGlideSeconds,
        ),
      );
    }
    return (center: (x: center.x, y: center.y), reach: reach);
  }

  /// The hint is over: the camera glides back to the view before it,
  /// unless the player has moved it since.
  void endHint() {
    final back = _beforeHint;
    if (back == null) return;
    _beforeHint = null;
    _legs
      ..clear()
      ..add(_CameraLeg(to: back, seconds: returnSeconds));
  }

  /// Starts the camera's look round the scene, or stops it and goes back.
  void toggleTour() => touring.value ? stopTour() : startTour();

  /// Zooms in a little and glides the camera round the whole scene, then
  /// back to where it started. Moving the camera by hand stops it.
  void startTour() {
    final limits = _limits;
    if (limits == null) return;
    final start = _beforeHint ?? _view;
    _beforeHint = null;
    final tourZoom = limits.clampZoom(
      math.max(start.zoom, limits.minZoom * tourZoomFactor),
    );
    _View at((double, double) stop) => (
      position: limits.clampCenter(
        Vector2(stop.$1 * _sceneSize.x, stop.$2 * _sceneSize.y),
        tourZoom,
      ),
      zoom: tourZoom,
    );
    _legs
      ..clear()
      ..add(_CameraLeg(to: at(tourStops.first), seconds: tourInSeconds))
      ..add(_CameraLeg(to: at(tourStops.first), seconds: tourHoldSeconds));
    for (var i = 1; i < tourStops.length; i++) {
      final across = tourStops[i].$2 == tourStops[i - 1].$2;
      _legs
        ..add(
          _CameraLeg(
            to: at(tourStops[i]),
            seconds: across ? tourAcrossSeconds : tourDownSeconds,
          ),
        )
        ..add(_CameraLeg(to: at(tourStops[i]), seconds: tourHoldSeconds));
    }
    _legs.add(_CameraLeg(to: start, seconds: tourInSeconds));
    _tourStart = start;
    touring.value = true;
  }

  /// Ends the tour early; the camera goes back to where it started.
  void stopTour() {
    final start = _tourStart;
    if (!touring.value || start == null) return;
    _tourStart = null;
    touring.value = false;
    _legs
      ..clear()
      ..add(_CameraLeg(to: start, seconds: returnSeconds));
  }

  /// Glides back out until the whole scene shows, as at the start.
  void showWholeScene() {
    final limits = _limits;
    if (limits == null) return;
    _takeOver();
    _legs.add(
      _CameraLeg(
        to: (position: _sceneSize / 2, zoom: limits.minZoom),
        seconds: returnSeconds,
      ),
    );
  }

  /// Where the scene point [point] is now on screen, in the game widget's
  /// coordinates.
  ui.Offset screenOf(ScenePoint point) =>
      camera.localToGlobal(Vector2(point.x, point.y)).toOffset();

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

/// Where the camera looks and how close.
typedef _View = ({Vector2 position, double zoom});

/// One camera move: from wherever the camera is when it starts, to [to].
class _CameraLeg {
  _CameraLeg({required this.to, required this.seconds});

  final _View to;
  final double seconds;

  /// Set when the move starts.
  _View? from;

  /// Seconds since the move began.
  double age = 0;
}
