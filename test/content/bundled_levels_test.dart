import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/level/data/level_repository.dart';

/// Content integrity check: every level shipped in `assets/levels` must
/// parse and validate. Guards against broken JSON reaching a release as the
/// game grows to hundreds of levels.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every bundled level loads and validates', () async {
    final repository = AssetLevelRepository(bundle: rootBundle);
    final catalog = await repository.loadCatalog();

    expect(catalog.worlds, isNotEmpty);
    for (final world in catalog.worlds) {
      for (final entry in world.levels) {
        final level = await repository.loadLevel(entry.id);
        expect(level.worldId, world.id, reason: entry.id);
      }
    }
  });
}
