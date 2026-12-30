import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/level.dart';
import '../domain/level_catalog.dart';
import '../domain/level_exceptions.dart';
import '../domain/level_validator.dart';

/// Source of level content. The UI depends on this interface only, so the
/// bundled-asset source can later be joined by a downloaded-content source.
abstract interface class LevelRepository {
  Future<LevelCatalog> loadCatalog();

  Future<Level> loadLevel(String levelId);
}

/// The level [id] made from a scene file: it asks for the objects in
/// [find], in the scene's order, and keeps the rest as scenery.
Level sceneLevel(
  Level scene, {
  required String id,
  required String title,
  required List<String> find,
}) {
  final wanted = find.toSet();
  return scene.copyWith(
    id: id,
    title: title,
    objects: [
      for (final object in scene.objects)
        if (wanted.contains(object.id)) object,
    ],
    decor: [
      ...scene.decor,
      for (final object in scene.objects)
        if (!wanted.contains(object.id)) object,
    ],
  );
}

/// [level] flipped left to right: its pictures are drawn flipped and every
/// position on the scene moves to the other side.
Level mirroredLevel(Level level) {
  double flip(double x) => 1 - x;
  HiddenObject flipObject(HiddenObject object) => object.copyWith(
    hitArea: [for (final p in object.hitArea) p.copyWith(x: flip(p.x))],
    sprite: switch (object.sprite) {
      final sprite? => sprite.copyWith(left: flip(sprite.left + sprite.width)),
      null => null,
    },
  );
  final effects = level.effects;
  return level.copyWith(
    scene: level.scene.copyWith(mirrored: !level.scene.mirrored),
    objects: [for (final o in level.objects) flipObject(o)],
    decor: [for (final o in level.decor) flipObject(o)],
    effects: effects?.copyWith(
      glows: [for (final g in effects.glows) g.copyWith(x: flip(g.x))],
    ),
  );
}

/// Reads levels from JSON files bundled with the app.
class AssetLevelRepository implements LevelRepository {
  AssetLevelRepository({
    required this._bundle,
    this._cities = const [],
    this.catalogAsset = defaultCatalogAsset,
    this._validator = const LevelValidator(),
  });

  static const String defaultCatalogAsset = 'assets/levels/catalog.json';

  final AssetBundle _bundle;

  /// The levels of the downloaded cities.
  final List<WorldEntry> _cities;
  final LevelValidator _validator;
  final String catalogAsset;

  Future<LevelCatalog>? _catalog;

  @override
  Future<LevelCatalog> loadCatalog() {
    // Cache the catalog, but drop a failed load so a retry can succeed.
    return _catalog ??= _readCatalog();
  }

  Future<LevelCatalog> _readCatalog() async {
    try {
      final catalog = await _decode(catalogAsset, LevelCatalog.fromJson);
      _throwIfInvalid(catalogAsset, _validator.validateCatalog(catalog));
      return _withCities(catalog);
    } catch (_) {
      _catalog = null;
      rethrow;
    }
  }

  /// A city that does not fit is left out: the game goes on without it.
  LevelCatalog _withCities(LevelCatalog game) {
    var catalog = game;
    for (final city in _cities) {
      final longer = LevelCatalog(worlds: [...catalog.worlds, city]);
      final issues = _validator.validateCatalog(longer);
      if (issues.isEmpty) {
        catalog = longer;
      } else {
        debugPrint('City "${city.id}" left out: $issues');
      }
    }
    return catalog;
  }

  @override
  Future<Level> loadLevel(String levelId) async {
    final catalog = await loadCatalog();
    final entry = catalog.levelById(levelId);
    if (entry == null) throw LevelNotFoundException(levelId);

    final file = await _decode(entry.asset, Level.fromJson);
    final find = entry.find;
    if (find == null) {
      _throwIfInvalid(entry.asset, [
        if (entry.story == null && file.id != levelId)
          'id "${file.id}" does not match catalog id "$levelId"',
        ..._validator.validateLevel(file),
      ]);
      final picture = entry.picture;
      return file.copyWith(
        id: levelId,
        scene: picture == null
            ? file.scene
            : file.scene.copyWith(asset: picture),
        story: entry.story ?? file.story,
        searchSeconds: catalog.searchSecondsOf(levelId),
      );
    }
    final known = {for (final object in file.objects) object.id};
    _throwIfInvalid(entry.asset, [
      for (final id in find)
        if (!known.contains(id)) 'level "$levelId" asks for unknown "$id"',
    ]);
    final level = sceneLevel(
      file,
      id: levelId,
      title: entry.title,
      find: find,
    ).copyWith(searchSeconds: catalog.searchSecondsOf(levelId));
    _throwIfInvalid(entry.asset, _validator.validateLevel(level));
    return entry.mirror ? mirroredLevel(level) : level;
  }

  Future<T> _decode<T>(
    String asset,
    T Function(Map<String, dynamic> json) fromJson,
  ) async {
    final String raw;
    try {
      raw = await _bundle.loadString(asset);
    } on FlutterError catch (error) {
      throw LevelFormatException(asset, ['cannot be read: ${error.message}']);
    }
    try {
      return fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object catch (error) {
      // FormatException, CheckedFromJsonException or a TypeError from a
      // wrong JSON shape: all mean the file content is broken.
      throw LevelFormatException(asset, ['$error']);
    }
  }

  static void _throwIfInvalid(String source, List<String> issues) {
    if (issues.isNotEmpty) throw LevelFormatException(source, issues);
  }
}
