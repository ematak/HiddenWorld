import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/gameplay/domain/game_session.dart';
import 'package:hidden_world/features/gameplay/domain/scene_hit_tester.dart';
import 'package:hidden_world/features/gameplay/game/hidden_object_game.dart';
import 'package:hidden_world/features/gameplay/game/scene_effects.dart';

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
    expect(game.zoom, closeTo(minZoom * 4, 1e-4));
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
}
