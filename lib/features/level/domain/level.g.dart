// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'level.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Level _$LevelFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_Level', json, ($checkedConvert) {
      final val = _Level(
        schemaVersion: $checkedConvert(
          'schemaVersion',
          (v) => (v as num).toInt(),
        ),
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
};

_SceneImage _$SceneImageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_SceneImage', json, ($checkedConvert) {
      final val = _SceneImage(
        asset: $checkedConvert('asset', (v) => v as String),
        width: $checkedConvert('width', (v) => (v as num).toInt()),
        height: $checkedConvert('height', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$SceneImageToJson(_SceneImage instance) =>
    <String, dynamic>{
      'asset': instance.asset,
      'width': instance.width,
      'height': instance.height,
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
      );
      return val;
    });

Map<String, dynamic> _$HiddenObjectToJson(_HiddenObject instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'hitArea': instance.hitArea.map((e) => e.toJson()).toList(),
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
