import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/level/data/level_repository.dart';
import 'package:hidden_world/features/level/domain/level_catalog.dart';
import 'package:hidden_world/features/level/domain/level_exceptions.dart';

import '../../../helpers/level_fixtures.dart';

/// Serves assets from an in-memory map and counts reads.
class _MapAssetBundle extends AssetBundle {
  _MapAssetBundle(this.files);

  final Map<String, String> files;
  final Map<String, int> reads = {};

  @override
  Future<ByteData> load(String key) async {
    reads.update(key, (n) => n + 1, ifAbsent: () => 1);
    final content = files[key];
    if (content == null) throw FlutterError('Unable to load asset: $key');
    return ByteData.sublistView(utf8.encode(content));
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      utf8.decode((await load(key)).buffer.asUint8List());
}

const _catalogPath = AssetLevelRepository.defaultCatalogAsset;
const _levelPath = 'levels/lvl_test.json';

Map<String, String> _validFiles() => {
  _catalogPath: jsonEncode(testCatalog().toJson()),
  _levelPath: jsonEncode(testLevel().toJson()),
};

void main() {
  group('AssetLevelRepository', () {
    test('loads the catalog and a level', () async {
      final repository = AssetLevelRepository(
        bundle: _MapAssetBundle(_validFiles()),
      );

      expect(await repository.loadCatalog(), testCatalog());
      expect(await repository.loadLevel(testLevelId), testLevel());
    });

    test('reads the catalog only once', () async {
      final bundle = _MapAssetBundle(_validFiles());
      final repository = AssetLevelRepository(bundle: bundle);

      await repository.loadCatalog();
      await repository.loadLevel(testLevelId);

      expect(bundle.reads[_catalogPath], 1);
    });

    test('retries the catalog after a failed load', () async {
      final bundle = _MapAssetBundle({});
      final repository = AssetLevelRepository(bundle: bundle);

      await expectLater(
        repository.loadCatalog(),
        throwsA(isA<LevelFormatException>()),
      );
      bundle.files.addAll(_validFiles());

      expect(await repository.loadCatalog(), testCatalog());
    });

    test('throws LevelNotFoundException for an unknown level', () {
      final repository = AssetLevelRepository(
        bundle: _MapAssetBundle(_validFiles()),
      );
      expect(
        repository.loadLevel('missing'),
        throwsA(isA<LevelNotFoundException>()),
      );
    });

    test('throws LevelFormatException for malformed JSON', () {
      final repository = AssetLevelRepository(
        bundle: _MapAssetBundle({..._validFiles(), _levelPath: '{ nope'}),
      );
      expect(
        repository.loadLevel(testLevelId),
        throwsA(isA<LevelFormatException>()),
      );
    });

    test('throws LevelFormatException for a missing field', () {
      final json = testLevel().toJson()..remove('objects');
      final repository = AssetLevelRepository(
        bundle: _MapAssetBundle({
          ..._validFiles(),
          _levelPath: jsonEncode(json),
        }),
      );
      expect(
        repository.loadLevel(testLevelId),
        throwsA(
          isA<LevelFormatException>().having(
            (e) => e.message,
            'message',
            contains('objects'),
          ),
        ),
      );
    });

    test('throws LevelFormatException when the level fails validation', () {
      final level = testLevel(objects: []);
      final repository = AssetLevelRepository(
        bundle: _MapAssetBundle({
          ..._validFiles(),
          _levelPath: jsonEncode(level.toJson()),
        }),
      );
      expect(
        repository.loadLevel(testLevelId),
        throwsA(isA<LevelFormatException>()),
      );
    });

    test('rejects a level whose id differs from the catalog', () {
      final level = testLevel(id: 'other_id');
      final repository = AssetLevelRepository(
        bundle: _MapAssetBundle({
          ..._validFiles(),
          _levelPath: jsonEncode(level.toJson()),
        }),
      );
      expect(
        repository.loadLevel(testLevelId),
        throwsA(isA<LevelFormatException>()),
      );
    });

    test(
      'a level made from a scene finds its list, the rest is scenery',
      () async {
        final catalog = LevelCatalog(
          worlds: [
            WorldEntry(
              id: 'world_main',
              title: 'Main',
              levels: [
                const LevelEntry(
                  id: 'scene_r1',
                  title: 'Round one',
                  asset: _levelPath,
                  find: ['key'],
                ),
                const LevelEntry(
                  id: 'scene_r2',
                  title: 'Round two',
                  asset: _levelPath,
                  find: ['missing'],
                ),
              ],
            ),
          ],
        );
        final repository = AssetLevelRepository(
          bundle: _MapAssetBundle({
            _catalogPath: jsonEncode(catalog.toJson()),
            _levelPath: jsonEncode(testLevel().toJson()),
          }),
        );

        final level = await repository.loadLevel('scene_r1');
        expect(level.id, 'scene_r1');
        expect(level.title, 'Round one');
        expect(level.objects.map((o) => o.id), ['key']);
        expect(level.decor.map((o) => o.id), ['cup']);

        await expectLater(
          repository.loadLevel('scene_r2'),
          throwsA(isA<LevelFormatException>()),
        );
      },
    );

    test('a mirrored level flips its pictures and positions', () {
      final level = mirroredLevel(testLevel());
      expect(level.scene.mirrored, isTrue);
      final key = level.objects.firstWhere((o) => o.id == 'key');
      final original = testLevel().objects.firstWhere((o) => o.id == 'key');
      for (final (i, p) in key.hitArea.indexed) {
        expect(p.x, closeTo(1 - original.hitArea[i].x, 1e-9));
        expect(p.y, original.hitArea[i].y);
      }
      final sprite = original.sprite;
      if (sprite != null) {
        expect(key.sprite!.left, closeTo(1 - sprite.left - sprite.width, 1e-9));
      }
      // Flipping twice gives the level back.
      final back = mirroredLevel(level);
      expect(back.scene.mirrored, isFalse);
      expect(
        back.objects.first.hitArea.first.x,
        closeTo(testLevel().objects.first.hitArea.first.x, 1e-9),
      );
    });
  });
}
