import 'package:freezed_annotation/freezed_annotation.dart';

part 'level.freezed.dart';
part 'level.g.dart';

/// A playable level, read from `assets/levels/<world>/<level>.json`.
///
/// Levels are pure data: adding a new level means adding a JSON file and a
/// catalog entry, never new code.
@freezed
abstract class Level with _$Level {
  const factory Level({
    /// Version of the JSON format, so old files can be migrated later.
    required int schemaVersion,
    required String id,
    required String worldId,
    required String title,
    required SceneImage scene,
    required List<HiddenObject> objects,

    /// Time limit of the timed mode; derived from the object count if absent.
    int? timeLimitSeconds,

    /// Story text for the story mode; levels without one play it as classic.
    LevelStory? story,
  }) = _Level;

  factory Level.fromJson(Map<String, dynamic> json) => _$LevelFromJson(json);
}

/// The background picture of a level and its pixel size.
@freezed
abstract class SceneImage with _$SceneImage {
  const factory SceneImage({
    required String asset,
    required int width,
    required int height,
  }) = _SceneImage;

  factory SceneImage.fromJson(Map<String, dynamic> json) =>
      _$SceneImageFromJson(json);
}

/// One object the player must find.
@freezed
abstract class HiddenObject with _$HiddenObject {
  const factory HiddenObject({
    required String id,
    required String name,

    /// Polygon around the object, in coordinates normalized to the scene
    /// (0..1), so it stays correct whatever resolution the image ships at.
    required List<NormalizedPoint> hitArea,

    /// Riddle that describes the object in the story mode, e.g. "Kapıları
    /// açan küçük metal". The name is shown when absent.
    String? clue,
  }) = _HiddenObject;

  factory HiddenObject.fromJson(Map<String, dynamic> json) =>
      _$HiddenObjectFromJson(json);
}

/// Story mode text, shown before the search starts and after it ends.
@freezed
abstract class LevelStory with _$LevelStory {
  const factory LevelStory({required String intro, required String outro}) =
      _LevelStory;

  factory LevelStory.fromJson(Map<String, dynamic> json) =>
      _$LevelStoryFromJson(json);
}

/// A point on the scene where (0, 0) is top-left and (1, 1) bottom-right.
@freezed
abstract class NormalizedPoint with _$NormalizedPoint {
  const factory NormalizedPoint({required double x, required double y}) =
      _NormalizedPoint;

  factory NormalizedPoint.fromJson(Map<String, dynamic> json) =>
      _$NormalizedPointFromJson(json);
}
