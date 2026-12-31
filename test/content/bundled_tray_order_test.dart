import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/gameplay/domain/object_distance.dart';
import 'package:hidden_world/features/gameplay/domain/tray_order.dart';
import 'package:hidden_world/features/journey/domain/journey.dart';
import 'package:hidden_world/features/level/data/level_repository.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';

import '../helpers/side_by_side.dart';
import '../helpers/whole_game.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final assets = WholeGameBundle();

  /// Whole plays of every shipped level: objects near each other in the
  /// scene are never next to each other in the list, from the first find
  /// to the last.
  test('no shipped level ever lists near objects side by side', () async {
    final repository = AssetLevelRepository(
      bundle: assets,
      cities: [for (final city in laterCities) city.world],
    );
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
    final repository = AssetLevelRepository(
      bundle: assets,
      cities: [for (final city in laterCities) city.world],
    );
    final journey = Journey.fromJson(
      await assets.loadStructuredData(
        'assets/levels/journey.json',
        (raw) async => jsonDecode(raw) as Map<String, dynamic>,
      ),
      cities: [for (final city in laterCities) city.place],
    );
    expect(journey.levelIds, isNotEmpty);
    final catalog = await repository.loadCatalog();
    final all = [for (final world in catalog.worlds) ...world.levels];
    // Place by place, up the road.
    expect(journey.levelIds.toList(), [for (final level in all) level.id]);
    // No level repeats what another one told, and no two in a row are the
    // same kind of play.
    final told = <String>{};
    final onTiles = <String>{};
    for (final (i, entry) in all.indexed) {
      expect(
        told.add((await repository.loadLevel(entry.id)).story!.outro),
        true,
      );
      if (i > 0) expect(entry.kind, isNot(all[i - 1].kind));
      // Nor the same picture; tiles show none.
      if (i > 0 &&
          entry.kind != LevelKind.tiles &&
          all[i - 1].kind != LevelKind.tiles) {
        expect(
          entry.picture ?? entry.asset,
          isNot(all[i - 1].picture ?? all[i - 1].asset),
          reason: entry.id,
        );
      }
      // A picture of its own is the one its level shows.
      if (entry.picture case final picture?) {
        expect((await repository.loadLevel(entry.id)).scene.asset, picture);
      }
      // From the third level on every search is against the clock, and so
      // are the differences; a puzzle or tiles never.
      expect(catalog.searchSecondsOf(entry.id), switch (entry.kind) {
        LevelKind.search when i >= 2 => isIn([45, 30, 25]),
        LevelKind.differences when i >= 2 => 45,
        _ => isNull,
      }, reason: entry.id);
      // Every tile level has things of its own on its tiles.
      expect(entry.tiles != null, entry.kind == LevelKind.tiles);
      if (entry.tiles case final tiles?) {
        expect(tiles, hasLength(32), reason: entry.id);
        expect(tiles.values.toSet(), hasLength(32), reason: entry.id);
        for (final picture in tiles.keys) {
          expect(onTiles.add(picture), true, reason: picture);
          await assets.load(picture);
        }
      }
      if (entry.differences case final pictures?) {
        await assets.load(pictures.parts);
        expect(pictures.cuts, hasLength(pictures.areas.length));
        // Never side by side (in px of the 1530 x 2720 pictures).
        final middles = [
          for (final [left, top, right, bottom] in pictures.areas)
            Offset((left + right) * 765, (top + bottom) * 1360),
        ];
        expect(middles, hasLength(10), reason: entry.id);
        for (final (n, a) in middles.indexed) {
          for (final b in middles.skip(n + 1)) {
            expect((a - b).distance, greaterThan(290), reason: entry.id);
          }
        }
      }
    }
    for (final id in journey.levelIds) {
      final story = (await repository.loadLevel(id)).story;
      expect(story?.era, isNotNull, reason: id);
      expect(story?.builder, isNotNull, reason: id);
      expect(story?.teaser, isNotNull, reason: id);
      expect(story?.more, isNotNull, reason: id);
    }
    await assets.load(journey.map!.picture);
    await assets.load(journey.map!.depth);
    for (final place in journey.places) {
      expect(place.sign, isNotNull, reason: place.title);
      if (place.map case final map?) {
        await assets.load(map.picture);
        await assets.load(map.depth);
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
