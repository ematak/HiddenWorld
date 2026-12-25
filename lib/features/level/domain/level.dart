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

    /// Objects painted in the scene that this level does not ask for: the
    /// same scene returns in later levels with a different list, and what
    /// is not searched for stays as part of the scenery. Drawn, never hit.
    @Default(<HiddenObject>[]) List<HiddenObject> decor,

    /// Time limit of the timed mode; derived from the object count if absent.
    int? timeLimitSeconds,

    /// Seconds to find something in, from the start or the last find,
    /// before a life is lost; null for no such limit.
    int? searchSeconds,

    /// What the level tells about its place; null for a level without.
    LevelStory? story,

    /// Living touches drawn over the scene: flickering lights and drifting
    /// specks. A level without them shows the still picture.
    SceneEffects? effects,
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

    /// Whether the picture, and every object picture, is drawn flipped left
    /// to right. The positions in the level are already flipped to match.
    @Default(false) bool mirrored,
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

    /// Asset path of a small picture of the object on a transparent
    /// background, shown in the tray so the player can search by shape.
    /// The tray falls back to the name alone when absent.
    String? icon,

    /// The object as its own layer over the scene, which leaves the scene
    /// once found. Without one the object is part of the scene picture and
    /// stays there, outlined.
    ObjectSprite? sprite,
  }) = _HiddenObject;

  factory HiddenObject.fromJson(Map<String, dynamic> json) =>
      _$HiddenObjectFromJson(json);
}

/// Picture of one object, drawn over the scene inside the rectangle at
/// [left], [top] sized [width] x [height], all normalized to the scene.
/// The scene picture shows what is behind the object, so removing the layer
/// takes the object away.
@freezed
abstract class ObjectSprite with _$ObjectSprite {
  const factory ObjectSprite({
    required String asset,
    required double left,
    required double top,
    required double width,
    required double height,

    /// Drawing order: higher layers are nearer and drawn over lower ones.
    @Default(0) int layer,
  }) = _ObjectSprite;

  factory ObjectSprite.fromJson(Map<String, dynamic> json) =>
      _$ObjectSpriteFromJson(json);
}

/// Ambient animation of a scene. Purely decorative: it never hides an
/// object or takes a tap.
@freezed
abstract class SceneEffects with _$SceneEffects {
  const factory SceneEffects({
    /// How many specks of light (dust, fireflies) drift over the scene.
    @Default(0) int motes,

    /// Lights in the picture (a candle, a glowing bottle) that flicker.
    @Default(<SceneGlow>[]) List<SceneGlow> glows,
  }) = _SceneEffects;

  factory SceneEffects.fromJson(Map<String, dynamic> json) =>
      _$SceneEffectsFromJson(json);
}

/// A flickering halo centred on ([x], [y]) with a [radius] relative to the
/// scene width, all normalized; [color] is "#rrggbb".
@freezed
abstract class SceneGlow with _$SceneGlow {
  const factory SceneGlow({
    required double x,
    required double y,
    required double radius,
    required String color,
  }) = _SceneGlow;

  factory SceneGlow.fromJson(Map<String, dynamic> json) =>
      _$SceneGlowFromJson(json);
}

/// What a level tells about its place: [intro] before the search starts,
/// [outro], a thing worth knowing headed [outroTitle], after it ends.
@freezed
abstract class LevelStory with _$LevelStory {
  const factory LevelStory({
    required String intro,
    required String outro,
    String? outroTitle,

    /// When the place was made, e.g. "MS 390" or "6. yüzyıl".
    String? era,

    /// Who made it, e.g. "Yaptıran: İmparator II. Wilhelm".
    String? builder,

    /// A question that makes the player curious, shown with [era] at the
    /// end of the level before this one. It does not give the place away.
    String? teaser,

    /// A little-known thing about the place, for those who tap it on the map
    /// once it is finished.
    String? more,
  }) = _LevelStory;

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
