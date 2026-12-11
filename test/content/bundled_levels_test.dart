import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/level/data/level_repository.dart';

/// Content integrity check: every level shipped in `assets/levels` must
/// parse, validate and point at a scene image that exists and has the
/// declared shape. Guards against broken content reaching a release as the
/// game grows to hundreds of levels.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every bundled level loads, validates and has its scene', () async {
    final repository = AssetLevelRepository(bundle: rootBundle);
    final catalog = await repository.loadCatalog();

    expect(catalog.worlds, isNotEmpty);
    for (final world in catalog.worlds) {
      for (final entry in world.levels) {
        final level = await repository.loadLevel(entry.id);
        expect(level.worldId, world.id, reason: entry.id);

        final bytes = await rootBundle.load(level.scene.asset);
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
