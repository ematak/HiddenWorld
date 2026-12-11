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

/// Reads levels from JSON files bundled with the app.
class AssetLevelRepository implements LevelRepository {
  AssetLevelRepository({
    required this._bundle,
    this.catalogAsset = defaultCatalogAsset,
    this._validator = const LevelValidator(),
  });

  static const String defaultCatalogAsset = 'assets/levels/catalog.json';

  final AssetBundle _bundle;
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
      return catalog;
    } catch (_) {
      _catalog = null;
      rethrow;
    }
  }

  @override
  Future<Level> loadLevel(String levelId) async {
    final catalog = await loadCatalog();
    final entry = catalog.levelById(levelId);
    if (entry == null) throw LevelNotFoundException(levelId);

    final level = await _decode(entry.asset, Level.fromJson);
    _throwIfInvalid(entry.asset, [
      if (level.id != levelId)
        'id "${level.id}" does not match catalog id "$levelId"',
      ..._validator.validateLevel(level),
    ]);
    return level;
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
