import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/level/data/level_repository.dart';
import 'package:hidden_world/features/level/domain/level.dart';

import '../helpers/whole_game.dart';

/// Content integrity check: every level shipped in `assets/levels` must
/// parse, validate and point at a scene image that exists and has the
/// declared shape. Guards against broken content reaching a release as the
/// game grows to hundreds of levels.
/// Most objects a level may have: more would not fit the screen.
const _maxObjects = 45;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final assets = WholeGameBundle();

  test('every bundled level loads, validates and has its scene', () async {
    final repository = AssetLevelRepository(
      bundle: assets,
      cities: [for (final city in laterCities) city.world],
    );
    final catalog = await repository.loadCatalog();

    expect(catalog.worlds, isNotEmpty);
    for (final world in catalog.worlds) {
      for (final entry in world.levels) {
        final level = await repository.loadLevel(entry.id);
        // A level that tells about its place asks for all 25 objects.
        if (level.story != null) {
          expect(level.objects, hasLength(25), reason: entry.id);
        }
        // The harder the level, the more there is to find.
        final difficulty = catalog.difficultyOf(entry.id);
        final fewest = difficulty.minObjects;
        expect(
          level.objects.length,
          inInclusiveRange(fewest, _maxObjects),
          reason: '${entry.id} (${difficulty.label}) object count',
        );
        // Scenery objects are drawn too, so their pictures must ship.
        for (final object in level.decor) {
          await assets.load(object.sprite!.asset);
        }
        for (final object in level.objects) {
          final icon = object.icon;
          expect(icon, isNotNull, reason: '${entry.id}/${object.id} icon');
          // Throws if the picture is not bundled.
          await assets.load(icon!);
          // Every object leaves the scene when found.
          final sprite = object.sprite;
          expect(sprite, isNotNull, reason: '${entry.id}/${object.id} sprite');
          await assets.load(sprite!.asset);
        }
        _expectNoOverlap(level);

        final bytes = await assets.load(level.scene.asset);
        final codec = await ui.instantiateImageCodec(
          bytes.buffer.asUint8List(),
        );
        final image = (await codec.getNextFrame()).image;
        // A smaller image may ship, but never a different shape: hit areas
        // are normalized to the declared size.
        expect(
          image.width / image.height,
          closeTo(level.scene.width / level.scene.height, 0.01),
          reason: '${entry.id} scene aspect ratio',
        );
        image.dispose();
        codec.dispose();
      }
    }
  });
}

/// Two hit areas that overlap would make one tap find either object.
void _expectNoOverlap(Level level) {
  final polygons = [
    for (final object in level.objects)
      [
        for (final p in object.hitArea)
          ui.Offset(p.x * level.scene.width, p.y * level.scene.height),
      ],
  ];
  for (var i = 0; i < polygons.length; i++) {
    for (var j = i + 1; j < polygons.length; j++) {
      expect(
        _polygonsOverlap(polygons[i], polygons[j]),
        isFalse,
        reason:
            '${level.id}: "${level.objects[i].id}" overlaps '
            '"${level.objects[j].id}"',
      );
    }
  }
}

bool _polygonsOverlap(List<ui.Offset> a, List<ui.Offset> b) {
  for (var i = 0; i < a.length; i++) {
    for (var j = 0; j < b.length; j++) {
      if (_segmentsCross(
        a[i],
        a[(i + 1) % a.length],
        b[j],
        b[(j + 1) % b.length],
      )) {
        return true;
      }
    }
  }
  // No edges cross: they overlap only if one lies inside the other.
  return _contains(a, b.first) || _contains(b, a.first);
}

double _cross(ui.Offset o, ui.Offset a, ui.Offset b) =>
    (a.dx - o.dx) * (b.dy - o.dy) - (a.dy - o.dy) * (b.dx - o.dx);

bool _segmentsCross(ui.Offset p1, ui.Offset p2, ui.Offset q1, ui.Offset q2) {
  final d1 = _cross(q1, q2, p1);
  final d2 = _cross(q1, q2, p2);
  final d3 = _cross(p1, p2, q1);
  final d4 = _cross(p1, p2, q2);
  return d1 * d2 < 0 && d3 * d4 < 0;
}

bool _contains(List<ui.Offset> polygon, ui.Offset point) {
  var inside = false;
  for (var i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
    final a = polygon[i];
    final b = polygon[j];
    if ((a.dy > point.dy) != (b.dy > point.dy) &&
        point.dx < (b.dx - a.dx) * (point.dy - a.dy) / (b.dy - a.dy) + a.dx) {
      inside = !inside;
    }
  }
  return inside;
}
