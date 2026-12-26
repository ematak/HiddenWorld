import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/gameplay/domain/object_distance.dart';
import 'package:hidden_world/features/gameplay/domain/tray_order.dart';
import 'package:hidden_world/features/journey/domain/journey.dart';
import 'package:hidden_world/features/level/data/level_repository.dart';

import '../helpers/side_by_side.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// Whole plays of every shipped level: objects near each other in the
  /// scene are never next to each other in the list, from the first find
  /// to the last.
  test('no shipped level ever lists near objects side by side', () async {
    final repository = AssetLevelRepository(bundle: rootBundle);
    final catalog = await repository.loadCatalog();
    for (final world in catalog.worlds) {
      for (final entry in world.levels) {
        final level = await repository.loadLevel(entry.id);
        final near = NearObjects(level);
        for (var seed = 0; seed < 5; seed++) {
          final ids = [for (final o in level.objects) o.id]
            ..shuffle(math.Random(seed));
          for (var n = 0; n < ids.length; n++) {
            final found = ids.sublist(0, n);
            final order = trayOrder(level, math.Random(seed), found: found);
            expect(
              sideBySide(level, near, order, found),
              isEmpty,
              reason: '${entry.id}, seed $seed, $n found',
            );
          }
        }
      }
    }
  });

  test('every level on the map ships and tells when it was made', () async {
    final repository = AssetLevelRepository(bundle: rootBundle);
    final journey = Journey.fromJson(
      await rootBundle.loadStructuredData(
        'assets/levels/journey.json',
        (raw) async => jsonDecode(raw) as Map<String, dynamic>,
      ),
    );
    expect(journey.levelIds, isNotEmpty);
    final catalog = await repository.loadCatalog();
    final all = [for (final world in catalog.worlds) ...world.levels];
    expect(journey.levelIds.toSet(), {for (final level in all) level.id});
    // No visit repeats what another one told, and no two levels in a row are
    // at the same picture.
    final told = <String>{};
    for (final (i, entry) in all.indexed) {
      expect(
        told.add((await repository.loadLevel(entry.id)).story!.outro),
        true,
      );
      if (i > 0) expect(entry.asset, isNot(all[i - 1].asset));
      if (entry.differences case final pictures?) {
        await rootBundle.load(pictures.picture);
        await rootBundle.load(pictures.changed);
      }
    }
    for (final id in journey.levelIds) {
      final story = (await repository.loadLevel(id)).story;
      expect(story?.era, isNotNull, reason: id);
      expect(story?.builder, isNotNull, reason: id);
      expect(story?.teaser, isNotNull, reason: id);
      expect(story?.more, isNotNull, reason: id);
    }
    await rootBundle.load(journey.map!.picture);
    await rootBundle.load(journey.map!.depth);
    for (final place in journey.places) {
      expect(place.sign, isNotNull, reason: place.title);
      if (place.map case final map?) {
        await rootBundle.load(map.picture);
        await rootBundle.load(map.depth);
      }
      for (final landmark in place.landmarks) {
        for (final p in [landmark.marker, landmark.middle, ...landmark.road]) {
          expect(p.dx, inInclusiveRange(0, 1), reason: landmark.title);
          expect(p.dy, inInclusiveRange(0, 1), reason: landmark.title);
        }
      }
    }
  });
}
