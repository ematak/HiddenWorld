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

_DifferencePictures _$DifferencePicturesFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_DifferencePictures', json, ($checkedConvert) {
  final val = _DifferencePictures(
    parts: $checkedConvert('parts', (v) => v as String),
    areas: $checkedConvert(
      'areas',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                (e as List<dynamic>).map((e) => (e as num).toDouble()).toList(),
          )
          .toList(),
    ),
    cuts: $checkedConvert(
      'cuts',
      (v) => (v as List<dynamic>)
          .map(
            (e) => (e as List<dynamic>).map((e) => (e as num).toInt()).toList(),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$DifferencePicturesToJson(_DifferencePictures instance) =>
    <String, dynamic>{
      'parts': instance.parts,
      'areas': instance.areas,
      'cuts': instance.cuts,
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
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecodeNullable(_$LevelKindEnumMap, v) ?? LevelKind.search,
        ),
        story: $checkedConvert(
          'story',
          (v) =>
              v == null ? null : LevelStory.fromJson(v as Map<String, dynamic>),
        ),
        picture: $checkedConvert('picture', (v) => v as String?),
        differences: $checkedConvert(
          'differences',
          (v) => v == null
              ? null
              : DifferencePictures.fromJson(v as Map<String, dynamic>),
        ),
        tiles: $checkedConvert(
          'tiles',
          (v) => (v as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as String),
          ),
        ),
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
      'kind': _$LevelKindEnumMap[instance.kind]!,
      'story': instance.story?.toJson(),
      'picture': instance.picture,
      'differences': instance.differences?.toJson(),
      'tiles': instance.tiles,
    };

const _$LevelKindEnumMap = {
  LevelKind.search: 'search',
  LevelKind.differences: 'differences',
  LevelKind.puzzle: 'puzzle',
  LevelKind.tiles: 'tiles',
};
