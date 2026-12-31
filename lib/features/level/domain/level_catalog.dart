import 'package:freezed_annotation/freezed_annotation.dart';

import 'level.dart';
import 'level_difficulty.dart';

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

  /// Every level in play order, each with its world.
  List<({WorldEntry world, LevelEntry level})> get _all => [
    for (final world in worlds)
      for (final level in world.levels) (world: world, level: level),
  ];

  /// The level played after [levelId]: the next one in its world, or the
  /// first of the next world. Null after the last level.
  ({WorldEntry world, LevelEntry level})? levelAfter(String levelId) {
    final all = _all;
    final index = all.indexWhere((entry) => entry.level.id == levelId);
    if (index == -1 || index + 1 == all.length) return null;
    return all[index + 1];
  }

  /// The first level, in play order, not in [completed]; null once every
  /// level is done.
  ({int number, LevelEntry level})? nextToPlay(Set<String> completed) {
    final all = _all;
    for (var i = 0; i < all.length; i++) {
      if (!completed.contains(all[i].level.id)) {
        return (number: i + 1, level: all[i].level);
      }
    }
    return null;
  }

  /// How many levels are not in [completed].
  int leftAfter(Set<String> completed) =>
      _all.where((entry) => !completed.contains(entry.level.id)).length;

  /// Place of [levelId] in the whole game, from 1; null if unknown.
  int? numberOf(String levelId) {
    final index = _all.indexWhere((entry) => entry.level.id == levelId);
    return index == -1 ? null : index + 1;
  }

  /// Place of [levelId] among the levels of its own kind, from 0.
  int turnOf(String levelId) {
    final kind = levelById(levelId)?.kind;
    return [
      for (final (world: _, :level) in _all)
        if (level.kind == kind) level.id,
    ].indexOf(levelId);
  }

  /// How hard [levelId] is, from its place in the game.
  LevelDifficulty difficultyOf(String levelId) {
    final number = numberOf(levelId);
    return number == null
        ? LevelDifficulty.normal
        : LevelDifficulty.forNumber(number);
  }

  /// The first levels, played without a time to find something in, so a
  /// new player can settle in.
  static const int calmLevels = 2;

  /// Seconds [levelId] gives to find something before a life is lost.
  /// Null for the first [calmLevels].
  int? searchSecondsOf(String levelId) {
    final number = numberOf(levelId);
    if (number == null || number <= calmLevels) return null;
    return switch (levelById(levelId)!.kind) {
      LevelKind.search => difficultyOf(levelId).searchSeconds,
      // Small differences on two pictures: never less than this.
      LevelKind.differences => LevelDifficulty.normal.searchSeconds,
      // These want thought, not haste.
      LevelKind.puzzle || LevelKind.tiles => null,
    };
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

/// What is done in a level.
enum LevelKind {
  search('Nesne Bul'),
  differences('Farkı Bul'),
  puzzle('Yapboz'),
  tiles('Tarihi Mahjong');

  const LevelKind(this.label);

  final String label;
}

/// What a "Farkı Bul" level adds to its place, drawn as in the search level:
/// [areas] that look otherwise in one of the two pictures, each left, top,
/// right and bottom in parts of the scene.
///
/// [parts] is one picture with every area twice: as it is in the upper half,
/// changed in the lower half. [cuts] tells where, for each area: x, y, width
/// and height in the scene and x, y in either half, in pixels.
@freezed
abstract class DifferencePictures with _$DifferencePictures {
  const factory DifferencePictures({
    required String parts,
    required List<List<double>> areas,
    required List<List<int>> cuts,
  }) = _DifferencePictures;

  factory DifferencePictures.fromJson(Map<String, dynamic> json) =>
      _$DifferencePicturesFromJson(json);
}

@freezed
abstract class LevelEntry with _$LevelEntry {
  const factory LevelEntry({
    required String id,
    required String title,

    /// Asset path of the level's JSON file.
    required String asset,

    /// For a level that reuses a scene: the ids of the scene's objects to
    /// find, in the scene file at [asset]; the others become scenery. Null
    /// to find every object, the file then being the level itself.
    List<String>? find,

    /// Plays the scene flipped left to right, so a scene that comes back
    /// has every object in a new place.
    @Default(false) bool mirror,

    @Default(LevelKind.search) LevelKind kind,

    /// What this visit tells about the place; null for the story in the
    /// level's file. With one, the file belongs to another level, of the
    /// same place.
    LevelStory? story,

    /// A picture of its own, shown instead of the scene's: a puzzle does not
    /// show again what was searched. Null for the scene's.
    String? picture,

    /// Set for [LevelKind.differences].
    DifferencePictures? differences,

    /// Set for [LevelKind.tiles]: what is on the tiles, by asset path, with
    /// their names. Every such level has its own.
    Map<String, String>? tiles,
  }) = _LevelEntry;

  factory LevelEntry.fromJson(Map<String, dynamic> json) =>
      _$LevelEntryFromJson(json);
}
