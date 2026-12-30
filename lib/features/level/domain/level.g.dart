// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'level.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Level _$LevelFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_Level', json, ($checkedConvert) {
  final val = _Level(
    schemaVersion: $checkedConvert('schemaVersion', (v) => (v as num).toInt()),
    id: $checkedConvert('id', (v) => v as String),
    worldId: $checkedConvert('worldId', (v) => v as String),
    title: $checkedConvert('title', (v) => v as String),
    scene: $checkedConvert(
      'scene',
      (v) => SceneImage.fromJson(v as Map<String, dynamic>),
    ),
    objects: $checkedConvert(
      'objects',
      (v) => (v as List<dynamic>)
          .map((e) => HiddenObject.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    decor: $checkedConvert(
      'decor',
      (v) =>
          (v as List<dynamic>?)
              ?.map((e) => HiddenObject.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <HiddenObject>[],
    ),
    timeLimitSeconds: $checkedConvert(
      'timeLimitSeconds',
      (v) => (v as num?)?.toInt(),
    ),
    searchSeconds: $checkedConvert(
      'searchSeconds',
      (v) => (v as num?)?.toInt(),
    ),
    story: $checkedConvert(
      'story',
      (v) => v == null ? null : LevelStory.fromJson(v as Map<String, dynamic>),
    ),
    effects: $checkedConvert(
      'effects',
      (v) =>
          v == null ? null : SceneEffects.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$LevelToJson(_Level instance) => <String, dynamic>{
  'schemaVersion': instance.schemaVersion,
  'id': instance.id,
  'worldId': instance.worldId,
  'title': instance.title,
  'scene': instance.scene.toJson(),
  'objects': instance.objects.map((e) => e.toJson()).toList(),
  'decor': instance.decor.map((e) => e.toJson()).toList(),
  'timeLimitSeconds': instance.timeLimitSeconds,
  'searchSeconds': instance.searchSeconds,
  'story': instance.story?.toJson(),
  'effects': instance.effects?.toJson(),
};

_SceneImage _$SceneImageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_SceneImage', json, ($checkedConvert) {
      final val = _SceneImage(
        asset: $checkedConvert('asset', (v) => v as String),
        width: $checkedConvert('width', (v) => (v as num).toInt()),
        height: $checkedConvert('height', (v) => (v as num).toInt()),
        mirrored: $checkedConvert('mirrored', (v) => v as bool? ?? false),
      );
      return val;
    });

Map<String, dynamic> _$SceneImageToJson(_SceneImage instance) =>
    <String, dynamic>{
      'asset': instance.asset,
      'width': instance.width,
      'height': instance.height,
      'mirrored': instance.mirrored,
    };

_HiddenObject _$HiddenObjectFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_HiddenObject', json, ($checkedConvert) {
      final val = _HiddenObject(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        hitArea: $checkedConvert(
          'hitArea',
          (v) => (v as List<dynamic>)
              .map((e) => NormalizedPoint.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        clue: $checkedConvert('clue', (v) => v as String?),
        icon: $checkedConvert('icon', (v) => v as String?),
        sprite: $checkedConvert(
          'sprite',
          (v) => v == null
              ? null
              : ObjectSprite.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$HiddenObjectToJson(_HiddenObject instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'hitArea': instance.hitArea.map((e) => e.toJson()).toList(),
      'clue': instance.clue,
      'icon': instance.icon,
      'sprite': instance.sprite?.toJson(),
    };

_ObjectSprite _$ObjectSpriteFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_ObjectSprite', json, ($checkedConvert) {
      final val = _ObjectSprite(
        asset: $checkedConvert('asset', (v) => v as String),
        left: $checkedConvert('left', (v) => (v as num).toDouble()),
        top: $checkedConvert('top', (v) => (v as num).toDouble()),
        width: $checkedConvert('width', (v) => (v as num).toDouble()),
        height: $checkedConvert('height', (v) => (v as num).toDouble()),
        layer: $checkedConvert('layer', (v) => (v as num?)?.toInt() ?? 0),
      );
      return val;
    });

Map<String, dynamic> _$ObjectSpriteToJson(_ObjectSprite instance) =>
    <String, dynamic>{
      'asset': instance.asset,
      'left': instance.left,
      'top': instance.top,
      'width': instance.width,
      'height': instance.height,
      'layer': instance.layer,
    };

_SceneEffects _$SceneEffectsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_SceneEffects', json, ($checkedConvert) {
      final val = _SceneEffects(
        motes: $checkedConvert('motes', (v) => (v as num?)?.toInt() ?? 0),
        glows: $checkedConvert(
          'glows',
          (v) =>
              (v as List<dynamic>?)
                  ?.map((e) => SceneGlow.fromJson(e as Map<String, dynamic>))
                  .toList() ??
              const <SceneGlow>[],
        ),
      );
      return val;
    });

Map<String, dynamic> _$SceneEffectsToJson(_SceneEffects instance) =>
    <String, dynamic>{
      'motes': instance.motes,
      'glows': instance.glows.map((e) => e.toJson()).toList(),
    };

_SceneGlow _$SceneGlowFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_SceneGlow', json, ($checkedConvert) {
      final val = _SceneGlow(
        x: $checkedConvert('x', (v) => (v as num).toDouble()),
        y: $checkedConvert('y', (v) => (v as num).toDouble()),
        radius: $checkedConvert('radius', (v) => (v as num).toDouble()),
        color: $checkedConvert('color', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$SceneGlowToJson(_SceneGlow instance) =>
    <String, dynamic>{
      'x': instance.x,
      'y': instance.y,
      'radius': instance.radius,
      'color': instance.color,
    };

_LevelStory _$LevelStoryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_LevelStory', json, ($checkedConvert) {
      final val = _LevelStory(
        intro: $checkedConvert('intro', (v) => v as String),
        outro: $checkedConvert('outro', (v) => v as String),
        outroTitle: $checkedConvert('outroTitle', (v) => v as String?),
        era: $checkedConvert('era', (v) => v as String?),
        builder: $checkedConvert('builder', (v) => v as String?),
        teaser: $checkedConvert('teaser', (v) => v as String?),
        more: $checkedConvert('more', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$LevelStoryToJson(_LevelStory instance) =>
    <String, dynamic>{
      'intro': instance.intro,
      'outro': instance.outro,
      'outroTitle': instance.outroTitle,
      'era': instance.era,
      'builder': instance.builder,
      'teaser': instance.teaser,
      'more': instance.more,
    };

_NormalizedPoint _$NormalizedPointFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_NormalizedPoint', json, ($checkedConvert) {
      final val = _NormalizedPoint(
        x: $checkedConvert('x', (v) => (v as num).toDouble()),
        y: $checkedConvert('y', (v) => (v as num).toDouble()),
      );
      return val;
    });

Map<String, dynamic> _$NormalizedPointToJson(_NormalizedPoint instance) =>
    <String, dynamic>{'x': instance.x, 'y': instance.y};
