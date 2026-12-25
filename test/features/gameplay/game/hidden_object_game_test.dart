import 'dart:ui' show Color, Rect;

import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/gameplay/domain/game_session.dart';
import 'package:hidden_world/features/gameplay/domain/scene_hit_tester.dart';
import 'package:hidden_world/features/gameplay/game/hidden_object_game.dart';
import 'package:hidden_world/features/gameplay/game/scene_ambience.dart';
import 'package:hidden_world/features/gameplay/game/scene_effects.dart';
import 'package:hidden_world/features/level/domain/level.dart';

import '../../../helpers/level_fixtures.dart';

/// Records taps and answers with [outcome].
class _TapRecorder {
  TapOutcome outcome = const Miss();
  ScenePoint? point;
  double? tolerance;

  TapOutcome call(ScenePoint p, {required double tolerance}) {
    point = p;
    this.tolerance = tolerance;
    return outcome;
  }
}

void main() {
  final level = testLevel();
  // flame_test sizes the game 800 x 600; the scene is 100 x 50, so
  // showing all of it needs zoom 800/100 = 8.
  const minZoom = 8.0;
  final screenCenter = Vector2(400, 300);
  late _TapRecorder recorder;

  HiddenObjectGame createGame() {
    recorder = _TapRecorder();
    return HiddenObjectGame(
      level: level,
      sceneImage: testSceneImage(),
      onSceneTap: recorder.call,
    );
  }

  testWithGame('starts zoomed out and centred on the scene', createGame, (
    game,
  ) async {
    expect(game.zoom, minZoom);
    expect(game.cameraCenter, Vector2(50, 25));
  });

  testWithGame('a tap reaches the rules in scene coordinates', createGame, (
    game,
  ) async {
    // 120 screen px right of centre = 15 scene px at zoom 8.
    game.tapAt(screenCenter + Vector2(120, 0));

    expect(recorder.point!.x, closeTo(65, 1e-4));
    expect(recorder.point!.y, closeTo(25, 1e-4));
    expect(
      recorder.tolerance,
      closeTo(HiddenObjectGame.touchTolerance / minZoom, 1e-4),
    );
  });

  testWithGame('a tap beside the picture is no tap at all', createGame, (
    game,
  ) async {
    // A wide screen: the whole scene, 1200 px wide, with bands at the sides.
    game.onGameResize(Vector2(2000, 600));

    expect(game.zoom, closeTo(12, 1e-4));
    expect(game.tapAt(Vector2(100, 300)), isNull);
    expect(recorder.point, isNull);
    expect(game.tapAt(Vector2(1000, 300)), isA<Miss>());
  });

  testWithGame(
    'tolerance shrinks in scene units as the view zooms in',
    createGame,
    (game) async {
      game.zoomBy(2, screenCenter);
      game.tapAt(screenCenter);

      expect(
        recorder.tolerance,
        closeTo(HiddenObjectGame.touchTolerance / (minZoom * 2), 1e-4),
      );
    },
  );

  testWithGame('zoom stays within its limits', createGame, (game) async {
    game.zoomBy(0.1, screenCenter);
    expect(game.zoom, minZoom);

    game.zoomBy(100, screenCenter);
    expect(game.zoom, closeTo(minZoom * 3, 1e-4));
  });

  testWithGame('zooming keeps the point under the fingers still', createGame, (
    game,
  ) async {
    final focus = Vector2(300, 250);
    final before = game.camera.globalToLocal(focus);

    game.zoomBy(2, focus);

    final after = game.camera.globalToLocal(focus);
    expect(after.x, closeTo(before.x, 1e-4));
    expect(after.y, closeTo(before.y, 1e-4));
  });

  testWithGame('panning moves the view but never past the scene', createGame, (
    game,
  ) async {
    game.zoomBy(2, screenCenter); // view is now 50 x 37.5 scene px

    game.panBy(Vector2(-120, 0)); // drag left: view moves right 7.5 px
    expect(game.cameraCenter.x, closeTo(57.5, 1e-4));

    game.panBy(Vector2(-100000, -100000));
    expect(game.cameraCenter.x, closeTo(100 - 400 / 16, 1e-4));
    expect(game.cameraCenter.y, closeTo(50 - 300 / 16, 1e-4));
  });

  testWithGame('a hint zooms in and glides to the object', createGame, (
    game,
  ) async {
    final key = level.objects.firstWhere((o) => o.id == 'key');

    final spot = game.showHint(key);
    // It glides: nothing jumps at once.
    expect(game.zoom, minZoom);
    game.update(HiddenObjectGame.hintGlideSeconds + 0.1);
    await game.ready();

    expect(game.zoom, closeTo(minZoom * HiddenObjectGame.hintZoomFactor, 1e-4));
    // The object, on the left, came towards the middle of the screen.
    final before = (spot.center.x - 50) * minZoom + 400;
    expect(game.screenOf(spot.center).dx, greaterThan(before));
    expect(game.world.children.whereType<HintMarker>(), hasLength(1));
  });

  testWithGame('a pinch stops the hint glide', createGame, (game) async {
    game.showHint(level.objects.first);
    game.update(0.1);
    game.zoomBy(0.5, screenCenter);
    game.update(1);

    expect(game.zoom, minZoom);
  });

  /// Runs the game loop for [seconds] in small steps, as frames would.
  void run(HiddenObjectGame game, double seconds) {
    for (var t = 0.0; t < seconds; t += 0.05) {
      game.update(0.05);
    }
  }

  testWithGame('after a hint the camera goes back', createGame, (game) async {
    game.showHint(level.objects.firstWhere((o) => o.id == 'key'));
    run(game, 1);
    expect(game.zoom, greaterThan(minZoom));

    game.endHint();
    run(game, 1);

    expect(game.zoom, closeTo(minZoom, 1e-4));
    expect(game.cameraCenter.x, closeTo(50, 1e-4));
    expect(game.cameraCenter.y, closeTo(25, 1e-4));
  });

  testWithGame('a view the player chose during a hint is kept', createGame, (
    game,
  ) async {
    game.showHint(level.objects.firstWhere((o) => o.id == 'key'));
    run(game, 1);
    game.zoomBy(1.5, screenCenter);
    final chosen = game.zoom;

    game.endHint();
    run(game, 1);

    expect(game.zoom, closeTo(chosen, 1e-4));
  });

  testWithGame('zoomed in, one call brings the whole scene back', createGame, (
    game,
  ) async {
    run(game, 0.1);
    expect(game.zoomedIn.value, isFalse);

    game
      ..zoomBy(2, Vector2(200, 200))
      ..panBy(Vector2(-30, -20));
    run(game, 0.1);
    expect(game.zoomedIn.value, isTrue);

    game.showWholeScene();
    run(game, 1);
    expect(game.zoomedIn.value, isFalse);
    expect(game.zoom, closeTo(minZoom, 1e-4));
    expect(game.cameraCenter, Vector2(50, 25));
  });

  testWithGame('a hint or the tour does not count as zoomed in', createGame, (
    game,
  ) async {
    game.showHint(level.objects.first);
    run(game, 1);
    expect(game.zoom, greaterThan(minZoom));
    expect(game.zoomedIn.value, isFalse);
    game
      ..endHint()
      ..toggleTour();
    run(game, 2);
    expect(game.zoomedIn.value, isFalse);
  });

  testWithGame('the tour looks round the scene and comes back', createGame, (
    game,
  ) async {
    game.toggleTour();
    expect(game.touring.value, isTrue);

    var left = 50.0, right = 50.0, top = 25.0, bottom = 25.0;
    for (var t = 0.0; t < 30 && game.touring.value; t += 0.05) {
      game.update(0.05);
      final c = game.cameraCenter;
      left = c.x < left ? c.x : left;
      right = c.x > right ? c.x : right;
      top = c.y < top ? c.y : top;
      bottom = c.y > bottom ? c.y : bottom;
      if (t > 1.3 && t < 1.7) {
        expect(
          game.zoom,
          closeTo(minZoom * HiddenObjectGame.tourZoomFactor, 1e-4),
        );
      }
    }

    // It reached every side of the scene.
    final halfW = 400 / (minZoom * HiddenObjectGame.tourZoomFactor);
    final halfH = 300 / (minZoom * HiddenObjectGame.tourZoomFactor);
    expect(left, closeTo(halfW, 1e-3));
    expect(right, closeTo(100 - halfW, 1e-3));
    expect(top, closeTo(halfH, 1e-3));
    expect(bottom, closeTo(50 - halfH, 1e-3));
    // Then back to the start, zoomed out again.
    expect(game.touring.value, isFalse);
    expect(game.zoom, closeTo(minZoom, 1e-4));
    expect(game.cameraCenter, Vector2(50, 25));
  });

  testWithGame('stopping the tour goes back to the start', createGame, (
    game,
  ) async {
    game.toggleTour();
    run(game, 2);
    game.toggleTour();
    expect(game.touring.value, isFalse);
    run(game, 1);

    expect(game.zoom, closeTo(minZoom, 1e-4));
    expect(game.cameraCenter, Vector2(50, 25));
  });

  testWithGame('a drag stops the tour where it is', createGame, (game) async {
    game.toggleTour();
    run(game, 2);
    game.panBy(Vector2(1, 0));
    final zoomed = game.zoom;
    run(game, 2);

    expect(game.touring.value, isFalse);
    expect(game.zoom, zoomed);
    expect(zoomed, greaterThan(minZoom));
  });

  testWithGame(
    'a hint during the tour comes back to the tour\'s start',
    createGame,
    (game) async {
      game.toggleTour();
      run(game, 2);
      game.showHint(level.objects.first);
      expect(game.touring.value, isFalse);
      run(game, 1);
      game.endHint();
      run(game, 1);

      expect(game.zoom, closeTo(minZoom, 1e-4));
    },
  );

  testWithGame('a find shows a lasting marker', createGame, (game) async {
    recorder.outcome = ObjectFound(level.objects.first, completesLevel: false);

    game.tapAt(screenCenter);
    await game.ready();

    expect(game.world.children.whereType<FoundMarker>(), hasLength(1));
    expect(game.world.children.whereType<FoundBurst>(), hasLength(1));

    game.update(1); // burst and fade-in effects finish
    game.update(0);
    expect(game.world.children.whereType<FoundMarker>(), hasLength(1));
    expect(game.world.children.whereType<FoundBurst>(), isEmpty);
  });

  testWithGame('a miss shows a marker that fades away', createGame, (
    game,
  ) async {
    game.tapAt(screenCenter);
    await game.ready();
    expect(game.world.children.whereType<MissMarker>(), hasLength(1));

    game.update(1);
    game.update(0);
    expect(game.world.children.whereType<MissMarker>(), isEmpty);
  });

  testWithGame('an already found object shows nothing new', createGame, (
    game,
  ) async {
    recorder.outcome = AlreadyFound(level.objects.first);
    final before = game.world.children.length;

    game.tapAt(screenCenter);
    await game.ready();

    expect(game.world.children.length, before);
  });

  group('layered objects', () {
    // The cup gets its own layer; the key stays painted into the scene.
    final cup = level.objects.first.copyWith(
      sprite: const ObjectSprite(
        asset: 'cup.png',
        left: 0.4,
        top: 0.4,
        width: 0.2,
        height: 0.2,
      ),
    );
    final layeredLevel = level.copyWith(objects: [cup, level.objects.last]);
    final collected = <(String, Rect)>[];
    setUp(collected.clear);

    HiddenObjectGame createLayeredGame() {
      recorder = _TapRecorder();
      return HiddenObjectGame(
        level: layeredLevel,
        sceneImage: testSceneImage(),
        objectSprites: {'cup': testSceneImage()},
        onSceneTap: recorder.call,
      );
    }

    testWithGame(
      'draws the layer over the scene, in place',
      createLayeredGame,
      (game) async {
        final layer = game.world.children.whereType<ObjectLayer>().single;
        expect(game.layeredObjectIds, ['cup']);
        // 0.4..0.6 of a 100 x 50 scene, anchored at its centre.
        expect(layer.position, Vector2(50, 25));
        expect(layer.size, Vector2(20, 10));
      },
    );

    testWithGame(
      'a found layer vanishes, with no outline left',
      createLayeredGame,
      (game) async {
        recorder.outcome = ObjectFound(cup, completesLevel: false);

        game.tapAt(screenCenter);
        await game.ready();
        expect(game.layeredObjectIds, isEmpty);
        expect(game.world.children.whereType<FoundMarker>(), isEmpty);
        expect(
          game.world.children.whereType<ObjectLayer>().single.isVanishing,
          isTrue,
        );

        game.update(1); // pop, shrink and fade finish
        game.update(0);
        expect(game.world.children.whereType<ObjectLayer>(), isEmpty);
      },
    );

    testWithGame(
      'with a collector, a found layer is handed over where it shows',
      () {
        final game = createLayeredGame();
        return HiddenObjectGame(
          level: game.level,
          sceneImage: game.sceneImage,
          objectSprites: game.objectSprites,
          onSceneTap: recorder.call,
          onObjectCollected: (id, image, rect) => collected.add((id, rect)),
        );
      },
      (game) async {
        recorder.outcome = ObjectFound(cup, completesLevel: false);

        game.tapAt(screenCenter);
        await game.ready();

        expect(game.world.children.whereType<ObjectLayer>(), isEmpty);
        // The layer covers scene x 40..60, y 20..30; zoomed 8 times around
        // the scene centre that is screen x 320..480, y 260..340.
        expect(collected.single.$1, 'cup');
        expect(collected.single.$2, const Rect.fromLTRB(320, 260, 480, 340));
      },
    );

    testWithGame(
      'a find in a combo shows its points and the combo',
      createLayeredGame,
      (game) async {
        recorder.outcome = ObjectFound(
          cup,
          completesLevel: false,
          combo: 3,
          points: 300,
          timeBonus: const Duration(seconds: 2),
        );

        game.tapAt(screenCenter);
        await game.ready();

        final popup = game.world.children.whereType<ScorePopup>().single;
        expect(popup.lines, ['Kombo x3', '+300', '+2 sn']);
        game.update(2);
        game.update(0);
        expect(game.world.children.whereType<ScorePopup>(), isEmpty);
      },
    );

    testWithGame(
      'an object without a layer keeps its outline',
      createLayeredGame,
      (game) async {
        recorder.outcome = ObjectFound(
          level.objects.last,
          completesLevel: false,
        );

        game.tapAt(screenCenter);
        await game.ready();

        expect(game.world.children.whereType<FoundMarker>(), hasLength(1));
        expect(game.world.children.whereType<ObjectLayer>(), hasLength(1));
      },
    );
  });

  group('ambience', () {
    final lively = level.copyWith(
      effects: const SceneEffects(
        motes: 12,
        glows: [
          SceneGlow(x: 0.2, y: 0.5, radius: 0.05, color: '#ff8800'),
          SceneGlow(x: 0.8, y: 0.5, radius: 0.05, color: '#aa44ff'),
        ],
      ),
    );

    HiddenObjectGame createLivelyGame() {
      recorder = _TapRecorder();
      return HiddenObjectGame(
        level: lively,
        sceneImage: testSceneImage(),
        onSceneTap: recorder.call,
      );
    }

    testWithGame('a still level gets no ambience', createGame, (game) async {
      expect(game.world.children.whereType<GlowFlicker>(), isEmpty);
      expect(game.world.children.whereType<DriftingMotes>(), isEmpty);
    });

    testWithGame(
      'glows sit on their lights, under object layers',
      createLivelyGame,
      (game) async {
        final glows = game.world.children.whereType<GlowFlicker>().toList();
        expect(glows, hasLength(2));
        // 0.2 x 100 by 0.5 x 50 px; radius 0.05 of the 100 px width.
        expect(glows.first.position, Vector2(20, 25));
        expect(glows.first.size, Vector2(10, 10));
        expect(glows.first.color, const Color(0xFFFF8800));
        expect(glows.first.priority, lessThan(2));
      },
    );

    testWithGame('glows flicker over time', createLivelyGame, (game) async {
      final glow = game.world.children.whereType<GlowFlicker>().first;
      final seen = <double>{};
      for (var i = 0; i < 10; i++) {
        game.update(0.13);
        seen.add(glow.brightness);
      }
      expect(seen.length, greaterThan(5));
      expect(seen.every((b) => b >= 0 && b <= 1), isTrue);
    });

    testWithGame('motes drift up and stay in the scene', createLivelyGame, (
      game,
    ) async {
      final motes = game.world.children.whereType<DriftingMotes>().single;
      expect(motes.moteCount, 12);
      for (var i = 0; i < 600; i++) {
        game.update(0.1); // A minute: every mote wraps around at least once.
      }
      expect(motes.moteCount, 12);
    });
  });

  test('parses hex colors, falling back to white', () {
    expect(parseHexColor('#336699'), const Color(0xFF336699));
    expect(parseHexColor('nope'), const Color(0xFFFFFFFF));
  });
}
