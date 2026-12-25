import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/journey/domain/map_camera.dart';

void main() {
  const start = MapCamera(view: Size(393, 850), aspect: 1.78);

  test('the middle of the map is in the middle of the view', () {
    final at = start.project(const Offset(0.5, 0.5), MapCamera.focus);
    expect(at, const Offset(196.5, 425));
  });

  test('near things slide more than far ones, the way of the drag', () {
    final side = start.lookingAt(const Offset(0.3, 0.5), 2);
    double x(double nearness) =>
        side.project(const Offset(0.3, 0.5), nearness).dx;
    expect(x(1), greaterThan(x(MapCamera.focus)));
    expect(x(0), lessThan(x(MapCamera.focus)));
  });

  test('no drag, zoom or sway ever shows the edge of the map', () {
    for (final view in const [
      Size(393, 850),
      Size(320, 480),
      Size(800, 1100),
    ]) {
      for (final x in [-1.0, 0.5, 2.0]) {
        for (final y in [-1.0, 0.5, 2.0]) {
          for (final zoom in [0.5, 1.0, 1.4, 9.0]) {
            for (final sway in const [Offset(-1, -1), Offset(1, 1)]) {
              final camera = MapCamera(
                view: view,
                aspect: 1.78,
                sway: sway,
              ).lookingAt(Offset(x, y), zoom);
              for (final nearness in [0.0, 1.0]) {
                final a = camera.project(Offset.zero, nearness);
                final b = camera.project(const Offset(1, 1), nearness);
                expect(a.dx, lessThanOrEqualTo(0.01));
                expect(a.dy, lessThanOrEqualTo(0.01));
                expect(b.dx, greaterThanOrEqualTo(view.width - 0.01));
                expect(b.dy, greaterThanOrEqualTo(view.height - 0.01));
              }
            }
          }
        }
      }
    }
  });
}
