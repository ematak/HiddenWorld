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
  // covering the screen needs zoom max(800/100, 600/50) = 12.
  const minZoom = 12.0;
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
    // 120 screen px right of centre = 10 scene px at zoom 12.
    game.tapAt(screenCenter + Vector2(120, 0));

    expect(recorder.point!.x, closeTo(60, 1e-4));
    expect(recorder.point!.y, closeTo(25, 1e-4));
    expect(
      recorder.tolerance,
      closeTo(HiddenObjectGame.touchTolerance / minZoom, 1e-4),
    );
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
    game.zoomBy(2, screenCenter); // view is now 33.3 x 25 scene px

    game.panBy(Vector2(-120, 0)); // drag left: view moves right 5 px
    expect(game.cameraCenter.x, closeTo(55, 1e-4));

    game.panBy(Vector2(-100000, -100000));
    expect(game.cameraCenter.x, closeTo(100 - 400 / 24, 1e-4));
    expect(game.cameraCenter.y, closeTo(50 - 300 / 24, 1e-4));
  });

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
        // The layer covers scene x 40..60, y 20..30; zoomed 12 times around
        // the scene centre that is screen x 280..520, y 240..360.
        expect(collected.single.$1, 'cup');
        expect(collected.single.$2, const Rect.fromLTRB(280, 240, 520, 360));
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
