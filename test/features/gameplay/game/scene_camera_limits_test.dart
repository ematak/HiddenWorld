import 'package:flame/extensions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/gameplay/game/scene_camera_limits.dart';

void main() {
  // A 2000 x 1000 scene on an 800 x 600 screen: the screen is relatively
  // taller, so width decides how far one can zoom out.
  final limits = SceneCameraLimits(
    sceneSize: Vector2(2000, 1000),
    viewportSize: Vector2(800, 600),
  );

  test('min zoom shows the whole scene', () {
    expect(limits.minZoom, 0.4);
    expect(limits.maxZoom, closeTo(1.2, 1e-9));
  });

  test('clampZoom keeps zoom within the limits', () {
    expect(limits.clampZoom(0.1), 0.4);
    expect(limits.clampZoom(1), 1);
    expect(limits.clampZoom(10), closeTo(1.2, 1e-9));
  });

  test('clampCenter stops the view at the scene edges', () {
    // At zoom 1 the view is 800 x 600 scene pixels.
    expect(limits.clampCenter(Vector2(-500, -500), 1), Vector2(400, 300));
    expect(limits.clampCenter(Vector2(5000, 5000), 1), Vector2(1600, 700));
    expect(limits.clampCenter(Vector2(1000, 500), 1), Vector2(1000, 500));
  });

  group('on a screen wider than the scene', () {
    // A 1000 x 2000 scene: full height on a 1000 tall screen is 500 wide.
    SceneCameraLimits on(double width) => SceneCameraLimits(
      sceneSize: Vector2(1000, 2000),
      viewportSize: Vector2(width, 1000),
    );

    test('the whole height fits, with bands at the sides', () {
      for (final width in [540.0, 800.0]) {
        final limits = on(width);
        expect(limits.minZoom, 0.5);
        expect(1000 * limits.minZoom, lessThan(width));
      }
    });

    test('fully zoomed out the scene does not move', () {
      final limits = on(540);
      for (final drag in [Vector2(0, 0), Vector2(5000, 5000)]) {
        expect(limits.clampCenter(drag, limits.minZoom), Vector2(500, 1000));
      }
    });

    test('zoomed in, every part is in reach by dragging', () {
      final limits = on(540);
      final zoom = limits.minZoom * 2;
      final top = limits.clampCenter(Vector2(0, 0), zoom);
      final bottom = limits.clampCenter(Vector2(5000, 5000), zoom);
      expect(top, Vector2(540 / zoom / 2, 1000 / zoom / 2));
      expect(bottom, Vector2(1000 - 540 / zoom / 2, 2000 - 1000 / zoom / 2));
    });
  });

  test('on a screen narrower than the scene, bands above and below', () {
    final center = limits.clampCenter(Vector2(100, 100), limits.minZoom);
    expect(center, Vector2(1000, 500));
    expect(1000 * limits.minZoom, lessThan(600));
  });
}
