import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/level/data/level_repository.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';

import '../helpers/whole_game.dart';

/// The same object is never searched in two hidden-object levels of the game:
/// a sparrow here and an eagle there is fine, a sparrow twice is not.
///
/// A name does not tell it all ("Kozalak" and "Çam kozalağı" are one thing), so
/// `same_things.txt` lists the names that mean the same object. Whether two
/// pictures look alike is seen with `tool/scenes/twins.py`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('no object is searched in two levels', () async {
    final groupOf = <String, String>{};
    final lines = File('test/content/same_things.txt').readAsLinesSync();
    for (final line in lines) {
      if (line.isEmpty || line.startsWith('#')) continue;
      for (final name in line.split(',')) {
        final key = _lower(name);
        expect(groupOf, isNot(contains(key)), reason: '"$key" stands twice');
        groupOf[key] = line;
      }
    }

    final repository = AssetLevelRepository(
      bundle: WholeGameBundle(),
      cities: [for (final city in laterCities) city.world],
    );
    final catalog = await repository.loadCatalog();
    final placesOf = <String, List<String>>{};
    for (final world in catalog.worlds) {
      for (final entry in world.levels) {
        if (entry.kind != LevelKind.search) continue;
        final level = await repository.loadLevel(entry.id);
        for (final object in level.objects) {
          final name = _lower(object.name);
          placesOf
              .putIfAbsent(groupOf[name] ?? name, () => [])
              .add('${object.name} (${entry.id})');
        }
      }
    }
    expect(placesOf, isNotEmpty);
    expect([
      for (final places in placesOf.values)
        if (places.length > 1) places.join(' = '),
    ], isEmpty);
  });
}

String _lower(String name) =>
    name.trim().replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();
