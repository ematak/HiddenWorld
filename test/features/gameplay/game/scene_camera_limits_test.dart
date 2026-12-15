import 'package:flame/extensions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/gameplay/game/scene_camera_limits.dart';

void main() {
  // A 2000 x 1000 scene on an 800 x 600 screen: the screen is relatively
  // taller, so height decides how far one can zoom out.
  final limits = SceneCameraLimits(
    sceneSize: Vector2(2000, 1000),
    viewportSize: Vector2(800, 600),
  );

  test('min zoom fits the scene height to the screen', () {
    expect(limits.minZoom, 0.6);
    expect(limits.maxZoom, closeTo(1.8, 1e-9));
  });

  test('clampZoom keeps zoom within the limits', () {
    expect(limits.clampZoom(0.1), 0.6);
    expect(limits.clampZoom(1), 1);
    expect(limits.clampZoom(10), closeTo(1.8, 1e-9));
  });

  test('clampCenter stops the view at the scene edges', () {
    // At zoom 1 the view is 800 x 600 scene pixels.
    expect(limits.clampCenter(Vector2(-500, -500), 1), Vector2(400, 300));
    expect(limits.clampCenter(Vector2(5000, 5000), 1), Vector2(1600, 700));
    expect(limits.clampCenter(Vector2(1000, 500), 1), Vector2(1000, 500));
  });

  group('on a screen wider than the scene', () {
    // A 1000 x 2000 scene: full height on a 600 x 1000 screen is 500 wide.
    SceneCameraLimits on(double width) => SceneCameraLimits(
      sceneSize: Vector2(1000, 2000),
      viewportSize: Vector2(width, 1000),
    );

    test('a little wider: the width is filled, the height cropped', () {
      final limits = on(540);
      expect(limits.minZoom, closeTo(0.54, 1e-9));
      // 1000 / 0.54 = 1852 of 2000 shown: 7.4% off screen.
      final shown = 1000 / limits.minZoom;
      expect(shown / 2000, greaterThan(0.9));
    });

    test('much wider: at most a tenth is cropped, bands keep the rest', () {
      final limits = on(800);
      expect(limits.minZoom, closeTo(0.5 / 0.9, 1e-9));
      final shown = 1000 / limits.minZoom;
      expect(shown / 2000, closeTo(0.9, 1e-9));
      expect(1000 * limits.minZoom, lessThan(800));
    });

    test('the cropped part is in reach by dragging', () {
      final limits = on(540);
      final top = limits.clampCenter(Vector2(0, 0), limits.minZoom);
      final bottom = limits.clampCenter(Vector2(0, 5000), limits.minZoom);
      final half = 1000 / limits.minZoom / 2;
      expect(top.x, 500);
      expect(top.y, closeTo(half, 1e-3));
      expect(bottom.y, closeTo(2000 - half, 1e-3));
    });
  });

  test('at min zoom the scene stays centred on the axis it fits', () {
    // The whole height fits; the cropped sides can be dragged into view.
    final center = limits.clampCenter(Vector2(100, 100), limits.minZoom);
    expect(center.y, 500);
    expect(center.x, closeTo(2000 / 3, 1e-3));
  });
}
