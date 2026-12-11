import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/gameplay/domain/scene_hit_tester.dart';

import '../../../helpers/level_fixtures.dart';

void main() {
  const square = <ScenePoint>[
    (x: 0, y: 0),
    (x: 10, y: 0),
    (x: 10, y: 10),
    (x: 0, y: 10),
  ];
  // An "L": the top-right quarter of a 10x10 square is cut out.
  const lShape = <ScenePoint>[
    (x: 0, y: 0),
    (x: 5, y: 0),
    (x: 5, y: 5),
    (x: 10, y: 5),
    (x: 10, y: 10),
    (x: 0, y: 10),
  ];

  group('polygonContains', () {
    test('square inside and outside', () {
      expect(polygonContains(square, (x: 5, y: 5)), isTrue);
      expect(polygonContains(square, (x: 11, y: 5)), isFalse);
      expect(polygonContains(square, (x: -1, y: -1)), isFalse);
    });

    test('concave polygon excludes the cut-out notch', () {
      expect(polygonContains(lShape, (x: 2, y: 2)), isTrue);
      expect(polygonContains(lShape, (x: 8, y: 8)), isTrue);
      expect(polygonContains(lShape, (x: 8, y: 2)), isFalse);
    });
  });

  test('distanceToPolygon measures to the nearest edge', () {
    expect(distanceToPolygon(square, (x: 13, y: 5)), closeTo(3, 1e-9));
    expect(distanceToPolygon(square, (x: 13, y: 14)), closeTo(5, 1e-9));
  });

  test('polygonArea', () {
    expect(polygonArea(square), 100);
    expect(polygonArea(lShape), 75);
  });

  group('SceneHitTester', () {
    // Scene is 100 x 50 px. "big" covers x 0..50, y 0..25; "small" sits
    // inside it at x 10..15, y 5..7.5; "far" is at x 80..90, y 25..30.
    final level = testLevel(
      objects: [
        testObject('big', left: 0, top: 0, size: 0.5),
        testObject('small', left: 0.1, top: 0.1, size: 0.05),
        testObject('far', left: 0.8, top: 0.5, size: 0.1),
      ],
    );
    final tester = SceneHitTester(level);

    test('finds the object containing the point', () {
      expect(tester.objectAt((x: 85, y: 27), tolerance: 0)?.id, 'far');
    });

    test('prefers the smallest object when they overlap', () {
      expect(tester.objectAt((x: 12, y: 6), tolerance: 0)?.id, 'small');
    });

    test('accepts a near miss within the tolerance', () {
      expect(tester.objectAt((x: 78, y: 27), tolerance: 3)?.id, 'far');
      expect(tester.objectAt((x: 78, y: 27), tolerance: 1), isNull);
    });

    test('skips objects rejected by the filter', () {
      final hit = tester.objectAt(
        (x: 12, y: 6),
        tolerance: 0,
        where: (o) => o.id != 'small',
      );
      expect(hit?.id, 'big');
    });

    test('returns null on empty space', () {
      expect(tester.objectAt((x: 70, y: 45), tolerance: 2), isNull);
    });
  });
}
