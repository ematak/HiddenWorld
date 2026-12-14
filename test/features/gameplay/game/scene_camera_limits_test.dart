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

  test('at min zoom the scene does not move on either axis', () {
    final center = limits.clampCenter(Vector2(100, 100), limits.minZoom);
    expect(center, Vector2(1000, 500));
  });
}
