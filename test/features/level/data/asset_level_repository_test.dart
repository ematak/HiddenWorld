import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/level/data/level_repository.dart';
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
  });
}
