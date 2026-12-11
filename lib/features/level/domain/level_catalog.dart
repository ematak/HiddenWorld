import 'package:freezed_annotation/freezed_annotation.dart';

part 'level_catalog.freezed.dart';
part 'level_catalog.g.dart';

/// Index of every world and level, read from `assets/levels/catalog.json`.
///
/// Only small summaries live here; a level's full data is loaded on demand.
@freezed
abstract class LevelCatalog with _$LevelCatalog {
  const LevelCatalog._();

  const factory LevelCatalog({required List<WorldEntry> worlds}) =
      _LevelCatalog;

  factory LevelCatalog.fromJson(Map<String, dynamic> json) =>
      _$LevelCatalogFromJson(json);

  WorldEntry? worldById(String worldId) {
    for (final world in worlds) {
      if (world.id == worldId) return world;
    }
    return null;
  }

  LevelEntry? levelById(String levelId) {
    for (final world in worlds) {
      for (final level in world.levels) {
        if (level.id == levelId) return level;
      }
    }
    return null;
  }
}

@freezed
abstract class WorldEntry with _$WorldEntry {
  const factory WorldEntry({
    required String id,
    required String title,
    required List<LevelEntry> levels,
  }) = _WorldEntry;

  factory WorldEntry.fromJson(Map<String, dynamic> json) =>
      _$WorldEntryFromJson(json);
}

@freezed
abstract class LevelEntry with _$LevelEntry {
  const factory LevelEntry({
    required String id,
    required String title,

    /// Asset path of the level's JSON file.
    required String asset,
  }) = _LevelEntry;

  factory LevelEntry.fromJson(Map<String, dynamic> json) =>
      _$LevelEntryFromJson(json);
}
