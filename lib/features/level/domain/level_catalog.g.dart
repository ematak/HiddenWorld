// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'level_catalog.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LevelCatalog _$LevelCatalogFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_LevelCatalog', json, ($checkedConvert) {
      final val = _LevelCatalog(
        worlds: $checkedConvert(
          'worlds',
          (v) => (v as List<dynamic>)
              .map((e) => WorldEntry.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$LevelCatalogToJson(_LevelCatalog instance) =>
    <String, dynamic>{
      'worlds': instance.worlds.map((e) => e.toJson()).toList(),
    };

_WorldEntry _$WorldEntryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_WorldEntry', json, ($checkedConvert) {
      final val = _WorldEntry(
        id: $checkedConvert('id', (v) => v as String),
        title: $checkedConvert('title', (v) => v as String),
        levels: $checkedConvert(
          'levels',
          (v) => (v as List<dynamic>)
              .map((e) => LevelEntry.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$WorldEntryToJson(_WorldEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'levels': instance.levels.map((e) => e.toJson()).toList(),
    };

_LevelEntry _$LevelEntryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_LevelEntry', json, ($checkedConvert) {
      final val = _LevelEntry(
        id: $checkedConvert('id', (v) => v as String),
        title: $checkedConvert('title', (v) => v as String),
        asset: $checkedConvert('asset', (v) => v as String),
        find: $checkedConvert(
          'find',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
        mirror: $checkedConvert('mirror', (v) => v as bool? ?? false),
      );
      return val;
    });

Map<String, dynamic> _$LevelEntryToJson(_LevelEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'asset': instance.asset,
      'find': instance.find,
      'mirror': instance.mirror,
    };
