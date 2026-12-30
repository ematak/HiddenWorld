// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'level.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Level {

/// Version of the JSON format, so old files can be migrated later.
 int get schemaVersion; String get id; String get worldId; String get title; SceneImage get scene; List<HiddenObject> get objects;/// Objects painted in the scene that this level does not ask for: the
/// same scene returns in later levels with a different list, and what
/// is not searched for stays as part of the scenery. Drawn, never hit.
 List<HiddenObject> get decor;/// Time limit of the timed mode; derived from the object count if absent.
 int? get timeLimitSeconds;/// Seconds to find something in, from the start or the last find,
/// before a life is lost; null for no such limit.
 int? get searchSeconds;/// What the level tells about its place; null for a level without.
 LevelStory? get story;/// Living touches drawn over the scene: flickering lights and drifting
/// specks. A level without them shows the still picture.
 SceneEffects? get effects;
/// Create a copy of Level
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LevelCopyWith<Level> get copyWith => _$LevelCopyWithImpl<Level>(this as Level, _$identity);

  /// Serializes this Level to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Level;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Level&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.worldId, _this.worldId) || other.worldId == _this.worldId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.scene, _this.scene) || other.scene == _this.scene)&&const DeepCollectionEquality().equals(other.objects, _this.objects)&&const DeepCollectionEquality().equals(other.decor, _this.decor)&&(identical(other.timeLimitSeconds, _this.timeLimitSeconds) || other.timeLimitSeconds == _this.timeLimitSeconds)&&(identical(other.searchSeconds, _this.searchSeconds) || other.searchSeconds == _this.searchSeconds)&&(identical(other.story, _this.story) || other.story == _this.story)&&(identical(other.effects, _this.effects) || other.effects == _this.effects));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Level;
  return Object.hash(runtimeType,_this.schemaVersion,_this.id,_this.worldId,_this.title,_this.scene,const DeepCollectionEquality().hash(_this.objects),const DeepCollectionEquality().hash(_this.decor),_this.timeLimitSeconds,_this.searchSeconds,_this.story,_this.effects);
}

@override
String toString() {
  final _this = this as Level;
  return 'Level(schemaVersion: ${_this.schemaVersion}, id: ${_this.id}, worldId: ${_this.worldId}, title: ${_this.title}, scene: ${_this.scene}, objects: ${_this.objects}, decor: ${_this.decor}, timeLimitSeconds: ${_this.timeLimitSeconds}, searchSeconds: ${_this.searchSeconds}, story: ${_this.story}, effects: ${_this.effects})';
}


}

/// @nodoc
abstract mixin class $LevelCopyWith<$Res>  {
  factory $LevelCopyWith(Level value, $Res Function(Level) _then) = _$LevelCopyWithImpl;
@useResult
$Res call({
 int schemaVersion, String id, String worldId, String title, SceneImage scene, List<HiddenObject> objects, List<HiddenObject> decor, int? timeLimitSeconds, int? searchSeconds, LevelStory? story, SceneEffects? effects
});


$SceneImageCopyWith<$Res> get scene;$LevelStoryCopyWith<$Res>? get story;$SceneEffectsCopyWith<$Res>? get effects;

}
/// @nodoc
class _$LevelCopyWithImpl<$Res>
    implements $LevelCopyWith<$Res> {
  _$LevelCopyWithImpl(this._self, this._then);

  final Level _self;
  final $Res Function(Level) _then;

/// Create a copy of Level
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? schemaVersion = null,Object? id = null,Object? worldId = null,Object? title = null,Object? scene = null,Object? objects = null,Object? decor = null,Object? timeLimitSeconds = freezed,Object? searchSeconds = freezed,Object? story = freezed,Object? effects = freezed,}) {
  return _then(Level(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,worldId: null == worldId ? _self.worldId : worldId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,scene: null == scene ? _self.scene : scene // ignore: cast_nullable_to_non_nullable
as SceneImage,objects: null == objects ? _self.objects : objects // ignore: cast_nullable_to_non_nullable
as List<HiddenObject>,decor: null == decor ? _self.decor : decor // ignore: cast_nullable_to_non_nullable
as List<HiddenObject>,timeLimitSeconds: freezed == timeLimitSeconds ? _self.timeLimitSeconds : timeLimitSeconds // ignore: cast_nullable_to_non_nullable
as int?,searchSeconds: freezed == searchSeconds ? _self.searchSeconds : searchSeconds // ignore: cast_nullable_to_non_nullable
as int?,story: freezed == story ? _self.story : story // ignore: cast_nullable_to_non_nullable
as LevelStory?,effects: freezed == effects ? _self.effects : effects // ignore: cast_nullable_to_non_nullable
as SceneEffects?,
  ));
}
/// Create a copy of Level
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SceneImageCopyWith<$Res> get scene {
  
  return $SceneImageCopyWith<$Res>(_self.scene, (value) {
    return _then(_self.copyWith(scene: value));
  });
}/// Create a copy of Level
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LevelStoryCopyWith<$Res>? get story {
    if (_self.story == null) {
    return null;
  }

  return $LevelStoryCopyWith<$Res>(_self.story!, (value) {
    return _then(_self.copyWith(story: value));
  });
}/// Create a copy of Level
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SceneEffectsCopyWith<$Res>? get effects {
    if (_self.effects == null) {
    return null;
  }

  return $SceneEffectsCopyWith<$Res>(_self.effects!, (value) {
    return _then(_self.copyWith(effects: value));
  });
}
}


/// Adds pattern-matching-related methods to [Level].
extension LevelPatterns on Level {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Level value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Level() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Level value)  $default,){
final _that = this;
switch (_that) {
case _Level():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Level value)?  $default,){
final _that = this;
switch (_that) {
case _Level() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int schemaVersion,  String id,  String worldId,  String title,  SceneImage scene,  List<HiddenObject> objects,  List<HiddenObject> decor,  int? timeLimitSeconds,  int? searchSeconds,  LevelStory? story,  SceneEffects? effects)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Level() when $default != null:
return $default(_that.schemaVersion,_that.id,_that.worldId,_that.title,_that.scene,_that.objects,_that.decor,_that.timeLimitSeconds,_that.searchSeconds,_that.story,_that.effects);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int schemaVersion,  String id,  String worldId,  String title,  SceneImage scene,  List<HiddenObject> objects,  List<HiddenObject> decor,  int? timeLimitSeconds,  int? searchSeconds,  LevelStory? story,  SceneEffects? effects)  $default,) {final _that = this;
switch (_that) {
case _Level():
return $default(_that.schemaVersion,_that.id,_that.worldId,_that.title,_that.scene,_that.objects,_that.decor,_that.timeLimitSeconds,_that.searchSeconds,_that.story,_that.effects);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int schemaVersion,  String id,  String worldId,  String title,  SceneImage scene,  List<HiddenObject> objects,  List<HiddenObject> decor,  int? timeLimitSeconds,  int? searchSeconds,  LevelStory? story,  SceneEffects? effects)?  $default,) {final _that = this;
switch (_that) {
case _Level() when $default != null:
return $default(_that.schemaVersion,_that.id,_that.worldId,_that.title,_that.scene,_that.objects,_that.decor,_that.timeLimitSeconds,_that.searchSeconds,_that.story,_that.effects);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Level implements Level {
  const _Level({required this.schemaVersion, required this.id, required this.worldId, required this.title, required this.scene, required  List<HiddenObject> objects,  List<HiddenObject> decor = const <HiddenObject>[], this.timeLimitSeconds, this.searchSeconds, this.story, this.effects}): _objects = objects,_decor = decor;
  factory _Level.fromJson(Map<String, dynamic> json) => _$LevelFromJson(json);

/// Version of the JSON format, so old files can be migrated later.
@override final  int schemaVersion;
@override final  String id;
@override final  String worldId;
@override final  String title;
@override final  SceneImage scene;
 final  List<HiddenObject> _objects;
@override List<HiddenObject> get objects {
  if (_objects is EqualUnmodifiableListView) return _objects;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_objects);
}

/// Objects painted in the scene that this level does not ask for: the
/// same scene returns in later levels with a different list, and what
/// is not searched for stays as part of the scenery. Drawn, never hit.
 final  List<HiddenObject> _decor;
/// Objects painted in the scene that this level does not ask for: the
/// same scene returns in later levels with a different list, and what
/// is not searched for stays as part of the scenery. Drawn, never hit.
@override@JsonKey() List<HiddenObject> get decor {
  if (_decor is EqualUnmodifiableListView) return _decor;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_decor);
}

/// Time limit of the timed mode; derived from the object count if absent.
@override final  int? timeLimitSeconds;
/// Seconds to find something in, from the start or the last find,
/// before a life is lost; null for no such limit.
@override final  int? searchSeconds;
/// What the level tells about its place; null for a level without.
@override final  LevelStory? story;
/// Living touches drawn over the scene: flickering lights and drifting
/// specks. A level without them shows the still picture.
@override final  SceneEffects? effects;

/// Create a copy of Level
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LevelCopyWith<_Level> get copyWith => __$LevelCopyWithImpl<_Level>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LevelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Level&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.id, id) || other.id == id)&&(identical(other.worldId, worldId) || other.worldId == worldId)&&(identical(other.title, title) || other.title == title)&&(identical(other.scene, scene) || other.scene == scene)&&const DeepCollectionEquality().equals(other.objects, _objects)&&const DeepCollectionEquality().equals(other.decor, _decor)&&(identical(other.timeLimitSeconds, timeLimitSeconds) || other.timeLimitSeconds == timeLimitSeconds)&&(identical(other.searchSeconds, searchSeconds) || other.searchSeconds == searchSeconds)&&(identical(other.story, story) || other.story == story)&&(identical(other.effects, effects) || other.effects == effects));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,schemaVersion,id,worldId,title,scene,const DeepCollectionEquality().hash(_objects),const DeepCollectionEquality().hash(_decor),timeLimitSeconds,searchSeconds,story,effects);
}

@override
String toString() {
    return 'Level(schemaVersion: $schemaVersion, id: $id, worldId: $worldId, title: $title, scene: $scene, objects: $objects, decor: $decor, timeLimitSeconds: $timeLimitSeconds, searchSeconds: $searchSeconds, story: $story, effects: $effects)';
}


}

/// @nodoc
abstract mixin class _$LevelCopyWith<$Res> implements $LevelCopyWith<$Res> {
  factory _$LevelCopyWith(_Level value, $Res Function(_Level) _then) = __$LevelCopyWithImpl;
@override @useResult
$Res call({
 int schemaVersion, String id, String worldId, String title, SceneImage scene, List<HiddenObject> objects, List<HiddenObject> decor, int? timeLimitSeconds, int? searchSeconds, LevelStory? story, SceneEffects? effects
});


@override $SceneImageCopyWith<$Res> get scene;@override $LevelStoryCopyWith<$Res>? get story;@override $SceneEffectsCopyWith<$Res>? get effects;

}
/// @nodoc
class __$LevelCopyWithImpl<$Res>
    implements _$LevelCopyWith<$Res> {
  __$LevelCopyWithImpl(this._self, this._then);

  final _Level _self;
  final $Res Function(_Level) _then;

/// Create a copy of Level
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? schemaVersion = null,Object? id = null,Object? worldId = null,Object? title = null,Object? scene = null,Object? objects = null,Object? decor = null,Object? timeLimitSeconds = freezed,Object? searchSeconds = freezed,Object? story = freezed,Object? effects = freezed,}) {
  return _then(_Level(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,worldId: null == worldId ? _self.worldId : worldId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,scene: null == scene ? _self.scene : scene // ignore: cast_nullable_to_non_nullable
as SceneImage,objects: null == objects ? _self._objects : objects // ignore: cast_nullable_to_non_nullable
as List<HiddenObject>,decor: null == decor ? _self._decor : decor // ignore: cast_nullable_to_non_nullable
as List<HiddenObject>,timeLimitSeconds: freezed == timeLimitSeconds ? _self.timeLimitSeconds : timeLimitSeconds // ignore: cast_nullable_to_non_nullable
as int?,searchSeconds: freezed == searchSeconds ? _self.searchSeconds : searchSeconds // ignore: cast_nullable_to_non_nullable
as int?,story: freezed == story ? _self.story : story // ignore: cast_nullable_to_non_nullable
as LevelStory?,effects: freezed == effects ? _self.effects : effects // ignore: cast_nullable_to_non_nullable
as SceneEffects?,
  ));
}

/// Create a copy of Level
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SceneImageCopyWith<$Res> get scene {
  
  return $SceneImageCopyWith<$Res>(_self.scene, (value) {
    return _then(_self.copyWith(scene: value));
  });
}/// Create a copy of Level
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LevelStoryCopyWith<$Res>? get story {
    if (_self.story == null) {
    return null;
  }

  return $LevelStoryCopyWith<$Res>(_self.story!, (value) {
    return _then(_self.copyWith(story: value));
  });
}/// Create a copy of Level
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SceneEffectsCopyWith<$Res>? get effects {
    if (_self.effects == null) {
    return null;
  }

  return $SceneEffectsCopyWith<$Res>(_self.effects!, (value) {
    return _then(_self.copyWith(effects: value));
  });
}
}


/// @nodoc
mixin _$SceneImage {

 String get asset; int get width; int get height;/// Whether the picture, and every object picture, is drawn flipped left
/// to right. The positions in the level are already flipped to match.
 bool get mirrored;
/// Create a copy of SceneImage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SceneImageCopyWith<SceneImage> get copyWith => _$SceneImageCopyWithImpl<SceneImage>(this as SceneImage, _$identity);

  /// Serializes this SceneImage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SceneImage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SceneImage&&(identical(other.asset, _this.asset) || other.asset == _this.asset)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.mirrored, _this.mirrored) || other.mirrored == _this.mirrored));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SceneImage;
  return Object.hash(runtimeType,_this.asset,_this.width,_this.height,_this.mirrored);
}

@override
String toString() {
  final _this = this as SceneImage;
  return 'SceneImage(asset: ${_this.asset}, width: ${_this.width}, height: ${_this.height}, mirrored: ${_this.mirrored})';
}


}

/// @nodoc
abstract mixin class $SceneImageCopyWith<$Res>  {
  factory $SceneImageCopyWith(SceneImage value, $Res Function(SceneImage) _then) = _$SceneImageCopyWithImpl;
@useResult
$Res call({
 String asset, int width, int height, bool mirrored
});




}
/// @nodoc
class _$SceneImageCopyWithImpl<$Res>
    implements $SceneImageCopyWith<$Res> {
  _$SceneImageCopyWithImpl(this._self, this._then);

  final SceneImage _self;
  final $Res Function(SceneImage) _then;

/// Create a copy of SceneImage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? asset = null,Object? width = null,Object? height = null,Object? mirrored = null,}) {
  return _then(SceneImage(
asset: null == asset ? _self.asset : asset // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,mirrored: null == mirrored ? _self.mirrored : mirrored // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SceneImage].
extension SceneImagePatterns on SceneImage {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SceneImage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SceneImage() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SceneImage value)  $default,){
final _that = this;
switch (_that) {
case _SceneImage():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SceneImage value)?  $default,){
final _that = this;
switch (_that) {
case _SceneImage() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String asset,  int width,  int height,  bool mirrored)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SceneImage() when $default != null:
return $default(_that.asset,_that.width,_that.height,_that.mirrored);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String asset,  int width,  int height,  bool mirrored)  $default,) {final _that = this;
switch (_that) {
case _SceneImage():
return $default(_that.asset,_that.width,_that.height,_that.mirrored);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String asset,  int width,  int height,  bool mirrored)?  $default,) {final _that = this;
switch (_that) {
case _SceneImage() when $default != null:
return $default(_that.asset,_that.width,_that.height,_that.mirrored);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SceneImage implements SceneImage {
  const _SceneImage({required this.asset, required this.width, required this.height, this.mirrored = false});
  factory _SceneImage.fromJson(Map<String, dynamic> json) => _$SceneImageFromJson(json);

@override final  String asset;
@override final  int width;
@override final  int height;
/// Whether the picture, and every object picture, is drawn flipped left
/// to right. The positions in the level are already flipped to match.
@override@JsonKey() final  bool mirrored;

/// Create a copy of SceneImage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SceneImageCopyWith<_SceneImage> get copyWith => __$SceneImageCopyWithImpl<_SceneImage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SceneImageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SceneImage&&(identical(other.asset, asset) || other.asset == asset)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.mirrored, mirrored) || other.mirrored == mirrored));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,asset,width,height,mirrored);
}

@override
String toString() {
    return 'SceneImage(asset: $asset, width: $width, height: $height, mirrored: $mirrored)';
}


}

/// @nodoc
abstract mixin class _$SceneImageCopyWith<$Res> implements $SceneImageCopyWith<$Res> {
  factory _$SceneImageCopyWith(_SceneImage value, $Res Function(_SceneImage) _then) = __$SceneImageCopyWithImpl;
@override @useResult
$Res call({
 String asset, int width, int height, bool mirrored
});




}
/// @nodoc
class __$SceneImageCopyWithImpl<$Res>
    implements _$SceneImageCopyWith<$Res> {
  __$SceneImageCopyWithImpl(this._self, this._then);

  final _SceneImage _self;
  final $Res Function(_SceneImage) _then;

/// Create a copy of SceneImage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? asset = null,Object? width = null,Object? height = null,Object? mirrored = null,}) {
  return _then(_SceneImage(
asset: null == asset ? _self.asset : asset // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,mirrored: null == mirrored ? _self.mirrored : mirrored // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$HiddenObject {

 String get id; String get name;/// Polygon around the object, in coordinates normalized to the scene
/// (0..1), so it stays correct whatever resolution the image ships at.
 List<NormalizedPoint> get hitArea;/// Riddle that describes the object in the story mode, e.g. "Kapıları
/// açan küçük metal". The name is shown when absent.
 String? get clue;/// Asset path of a small picture of the object on a transparent
/// background, shown in the tray so the player can search by shape.
/// The tray falls back to the name alone when absent.
 String? get icon;/// The object as its own layer over the scene, which leaves the scene
/// once found. Without one the object is part of the scene picture and
/// stays there, outlined.
 ObjectSprite? get sprite;
/// Create a copy of HiddenObject
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HiddenObjectCopyWith<HiddenObject> get copyWith => _$HiddenObjectCopyWithImpl<HiddenObject>(this as HiddenObject, _$identity);

  /// Serializes this HiddenObject to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HiddenObject;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HiddenObject&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.hitArea, _this.hitArea)&&(identical(other.clue, _this.clue) || other.clue == _this.clue)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.sprite, _this.sprite) || other.sprite == _this.sprite));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HiddenObject;
  return Object.hash(runtimeType,_this.id,_this.name,const DeepCollectionEquality().hash(_this.hitArea),_this.clue,_this.icon,_this.sprite);
}

@override
String toString() {
  final _this = this as HiddenObject;
  return 'HiddenObject(id: ${_this.id}, name: ${_this.name}, hitArea: ${_this.hitArea}, clue: ${_this.clue}, icon: ${_this.icon}, sprite: ${_this.sprite})';
}


}

/// @nodoc
abstract mixin class $HiddenObjectCopyWith<$Res>  {
  factory $HiddenObjectCopyWith(HiddenObject value, $Res Function(HiddenObject) _then) = _$HiddenObjectCopyWithImpl;
@useResult
$Res call({
 String id, String name, List<NormalizedPoint> hitArea, String? clue, String? icon, ObjectSprite? sprite
});


$ObjectSpriteCopyWith<$Res>? get sprite;

}
/// @nodoc
class _$HiddenObjectCopyWithImpl<$Res>
    implements $HiddenObjectCopyWith<$Res> {
  _$HiddenObjectCopyWithImpl(this._self, this._then);

  final HiddenObject _self;
  final $Res Function(HiddenObject) _then;

/// Create a copy of HiddenObject
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? hitArea = null,Object? clue = freezed,Object? icon = freezed,Object? sprite = freezed,}) {
  return _then(HiddenObject(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,hitArea: null == hitArea ? _self.hitArea : hitArea // ignore: cast_nullable_to_non_nullable
as List<NormalizedPoint>,clue: freezed == clue ? _self.clue : clue // ignore: cast_nullable_to_non_nullable
as String?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,sprite: freezed == sprite ? _self.sprite : sprite // ignore: cast_nullable_to_non_nullable
as ObjectSprite?,
  ));
}
/// Create a copy of HiddenObject
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectSpriteCopyWith<$Res>? get sprite {
    if (_self.sprite == null) {
    return null;
  }

  return $ObjectSpriteCopyWith<$Res>(_self.sprite!, (value) {
    return _then(_self.copyWith(sprite: value));
  });
}
}


/// Adds pattern-matching-related methods to [HiddenObject].
extension HiddenObjectPatterns on HiddenObject {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HiddenObject value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HiddenObject() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HiddenObject value)  $default,){
final _that = this;
switch (_that) {
case _HiddenObject():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HiddenObject value)?  $default,){
final _that = this;
switch (_that) {
case _HiddenObject() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  List<NormalizedPoint> hitArea,  String? clue,  String? icon,  ObjectSprite? sprite)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HiddenObject() when $default != null:
return $default(_that.id,_that.name,_that.hitArea,_that.clue,_that.icon,_that.sprite);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  List<NormalizedPoint> hitArea,  String? clue,  String? icon,  ObjectSprite? sprite)  $default,) {final _that = this;
switch (_that) {
case _HiddenObject():
return $default(_that.id,_that.name,_that.hitArea,_that.clue,_that.icon,_that.sprite);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  List<NormalizedPoint> hitArea,  String? clue,  String? icon,  ObjectSprite? sprite)?  $default,) {final _that = this;
switch (_that) {
case _HiddenObject() when $default != null:
return $default(_that.id,_that.name,_that.hitArea,_that.clue,_that.icon,_that.sprite);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HiddenObject implements HiddenObject {
  const _HiddenObject({required this.id, required this.name, required  List<NormalizedPoint> hitArea, this.clue, this.icon, this.sprite}): _hitArea = hitArea;
  factory _HiddenObject.fromJson(Map<String, dynamic> json) => _$HiddenObjectFromJson(json);

@override final  String id;
@override final  String name;
/// Polygon around the object, in coordinates normalized to the scene
/// (0..1), so it stays correct whatever resolution the image ships at.
 final  List<NormalizedPoint> _hitArea;
/// Polygon around the object, in coordinates normalized to the scene
/// (0..1), so it stays correct whatever resolution the image ships at.
@override List<NormalizedPoint> get hitArea {
  if (_hitArea is EqualUnmodifiableListView) return _hitArea;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_hitArea);
}

/// Riddle that describes the object in the story mode, e.g. "Kapıları
/// açan küçük metal". The name is shown when absent.
@override final  String? clue;
/// Asset path of a small picture of the object on a transparent
/// background, shown in the tray so the player can search by shape.
/// The tray falls back to the name alone when absent.
@override final  String? icon;
/// The object as its own layer over the scene, which leaves the scene
/// once found. Without one the object is part of the scene picture and
/// stays there, outlined.
@override final  ObjectSprite? sprite;

/// Create a copy of HiddenObject
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HiddenObjectCopyWith<_HiddenObject> get copyWith => __$HiddenObjectCopyWithImpl<_HiddenObject>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HiddenObjectToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HiddenObject&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.hitArea, _hitArea)&&(identical(other.clue, clue) || other.clue == clue)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.sprite, sprite) || other.sprite == sprite));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,const DeepCollectionEquality().hash(_hitArea),clue,icon,sprite);
}

@override
String toString() {
    return 'HiddenObject(id: $id, name: $name, hitArea: $hitArea, clue: $clue, icon: $icon, sprite: $sprite)';
}


}

/// @nodoc
abstract mixin class _$HiddenObjectCopyWith<$Res> implements $HiddenObjectCopyWith<$Res> {
  factory _$HiddenObjectCopyWith(_HiddenObject value, $Res Function(_HiddenObject) _then) = __$HiddenObjectCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, List<NormalizedPoint> hitArea, String? clue, String? icon, ObjectSprite? sprite
});


@override $ObjectSpriteCopyWith<$Res>? get sprite;

}
/// @nodoc
class __$HiddenObjectCopyWithImpl<$Res>
    implements _$HiddenObjectCopyWith<$Res> {
  __$HiddenObjectCopyWithImpl(this._self, this._then);

  final _HiddenObject _self;
  final $Res Function(_HiddenObject) _then;

/// Create a copy of HiddenObject
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? hitArea = null,Object? clue = freezed,Object? icon = freezed,Object? sprite = freezed,}) {
  return _then(_HiddenObject(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,hitArea: null == hitArea ? _self._hitArea : hitArea // ignore: cast_nullable_to_non_nullable
as List<NormalizedPoint>,clue: freezed == clue ? _self.clue : clue // ignore: cast_nullable_to_non_nullable
as String?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,sprite: freezed == sprite ? _self.sprite : sprite // ignore: cast_nullable_to_non_nullable
as ObjectSprite?,
  ));
}

/// Create a copy of HiddenObject
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectSpriteCopyWith<$Res>? get sprite {
    if (_self.sprite == null) {
    return null;
  }

  return $ObjectSpriteCopyWith<$Res>(_self.sprite!, (value) {
    return _then(_self.copyWith(sprite: value));
  });
}
}


/// @nodoc
mixin _$ObjectSprite {

 String get asset; double get left; double get top; double get width; double get height;/// Drawing order: higher layers are nearer and drawn over lower ones.
 int get layer;
/// Create a copy of ObjectSprite
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ObjectSpriteCopyWith<ObjectSprite> get copyWith => _$ObjectSpriteCopyWithImpl<ObjectSprite>(this as ObjectSprite, _$identity);

  /// Serializes this ObjectSprite to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ObjectSprite;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ObjectSprite&&(identical(other.asset, _this.asset) || other.asset == _this.asset)&&(identical(other.left, _this.left) || other.left == _this.left)&&(identical(other.top, _this.top) || other.top == _this.top)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.layer, _this.layer) || other.layer == _this.layer));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ObjectSprite;
  return Object.hash(runtimeType,_this.asset,_this.left,_this.top,_this.width,_this.height,_this.layer);
}

@override
String toString() {
  final _this = this as ObjectSprite;
  return 'ObjectSprite(asset: ${_this.asset}, left: ${_this.left}, top: ${_this.top}, width: ${_this.width}, height: ${_this.height}, layer: ${_this.layer})';
}


}

/// @nodoc
abstract mixin class $ObjectSpriteCopyWith<$Res>  {
  factory $ObjectSpriteCopyWith(ObjectSprite value, $Res Function(ObjectSprite) _then) = _$ObjectSpriteCopyWithImpl;
@useResult
$Res call({
 String asset, double left, double top, double width, double height, int layer
});




}
/// @nodoc
class _$ObjectSpriteCopyWithImpl<$Res>
    implements $ObjectSpriteCopyWith<$Res> {
  _$ObjectSpriteCopyWithImpl(this._self, this._then);

  final ObjectSprite _self;
  final $Res Function(ObjectSprite) _then;

/// Create a copy of ObjectSprite
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? asset = null,Object? left = null,Object? top = null,Object? width = null,Object? height = null,Object? layer = null,}) {
  return _then(ObjectSprite(
asset: null == asset ? _self.asset : asset // ignore: cast_nullable_to_non_nullable
as String,left: null == left ? _self.left : left // ignore: cast_nullable_to_non_nullable
as double,top: null == top ? _self.top : top // ignore: cast_nullable_to_non_nullable
as double,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,layer: null == layer ? _self.layer : layer // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ObjectSprite].
extension ObjectSpritePatterns on ObjectSprite {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ObjectSprite value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ObjectSprite() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ObjectSprite value)  $default,){
final _that = this;
switch (_that) {
case _ObjectSprite():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ObjectSprite value)?  $default,){
final _that = this;
switch (_that) {
case _ObjectSprite() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String asset,  double left,  double top,  double width,  double height,  int layer)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ObjectSprite() when $default != null:
return $default(_that.asset,_that.left,_that.top,_that.width,_that.height,_that.layer);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String asset,  double left,  double top,  double width,  double height,  int layer)  $default,) {final _that = this;
switch (_that) {
case _ObjectSprite():
return $default(_that.asset,_that.left,_that.top,_that.width,_that.height,_that.layer);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String asset,  double left,  double top,  double width,  double height,  int layer)?  $default,) {final _that = this;
switch (_that) {
case _ObjectSprite() when $default != null:
return $default(_that.asset,_that.left,_that.top,_that.width,_that.height,_that.layer);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ObjectSprite implements ObjectSprite {
  const _ObjectSprite({required this.asset, required this.left, required this.top, required this.width, required this.height, this.layer = 0});
  factory _ObjectSprite.fromJson(Map<String, dynamic> json) => _$ObjectSpriteFromJson(json);

@override final  String asset;
@override final  double left;
@override final  double top;
@override final  double width;
@override final  double height;
/// Drawing order: higher layers are nearer and drawn over lower ones.
@override@JsonKey() final  int layer;

/// Create a copy of ObjectSprite
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ObjectSpriteCopyWith<_ObjectSprite> get copyWith => __$ObjectSpriteCopyWithImpl<_ObjectSprite>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ObjectSpriteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ObjectSprite&&(identical(other.asset, asset) || other.asset == asset)&&(identical(other.left, left) || other.left == left)&&(identical(other.top, top) || other.top == top)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.layer, layer) || other.layer == layer));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,asset,left,top,width,height,layer);
}

@override
String toString() {
    return 'ObjectSprite(asset: $asset, left: $left, top: $top, width: $width, height: $height, layer: $layer)';
}


}

/// @nodoc
abstract mixin class _$ObjectSpriteCopyWith<$Res> implements $ObjectSpriteCopyWith<$Res> {
  factory _$ObjectSpriteCopyWith(_ObjectSprite value, $Res Function(_ObjectSprite) _then) = __$ObjectSpriteCopyWithImpl;
@override @useResult
$Res call({
 String asset, double left, double top, double width, double height, int layer
});




}
/// @nodoc
class __$ObjectSpriteCopyWithImpl<$Res>
    implements _$ObjectSpriteCopyWith<$Res> {
  __$ObjectSpriteCopyWithImpl(this._self, this._then);

  final _ObjectSprite _self;
  final $Res Function(_ObjectSprite) _then;

/// Create a copy of ObjectSprite
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? asset = null,Object? left = null,Object? top = null,Object? width = null,Object? height = null,Object? layer = null,}) {
  return _then(_ObjectSprite(
asset: null == asset ? _self.asset : asset // ignore: cast_nullable_to_non_nullable
as String,left: null == left ? _self.left : left // ignore: cast_nullable_to_non_nullable
as double,top: null == top ? _self.top : top // ignore: cast_nullable_to_non_nullable
as double,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,layer: null == layer ? _self.layer : layer // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$SceneEffects {

/// How many specks of light (dust, fireflies) drift over the scene.
 int get motes;/// Lights in the picture (a candle, a glowing bottle) that flicker.
 List<SceneGlow> get glows;
/// Create a copy of SceneEffects
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SceneEffectsCopyWith<SceneEffects> get copyWith => _$SceneEffectsCopyWithImpl<SceneEffects>(this as SceneEffects, _$identity);

  /// Serializes this SceneEffects to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SceneEffects;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SceneEffects&&(identical(other.motes, _this.motes) || other.motes == _this.motes)&&const DeepCollectionEquality().equals(other.glows, _this.glows));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SceneEffects;
  return Object.hash(runtimeType,_this.motes,const DeepCollectionEquality().hash(_this.glows));
}

@override
String toString() {
  final _this = this as SceneEffects;
  return 'SceneEffects(motes: ${_this.motes}, glows: ${_this.glows})';
}


}

/// @nodoc
abstract mixin class $SceneEffectsCopyWith<$Res>  {
  factory $SceneEffectsCopyWith(SceneEffects value, $Res Function(SceneEffects) _then) = _$SceneEffectsCopyWithImpl;
@useResult
$Res call({
 int motes, List<SceneGlow> glows
});




}
/// @nodoc
class _$SceneEffectsCopyWithImpl<$Res>
    implements $SceneEffectsCopyWith<$Res> {
  _$SceneEffectsCopyWithImpl(this._self, this._then);

  final SceneEffects _self;
  final $Res Function(SceneEffects) _then;

/// Create a copy of SceneEffects
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? motes = null,Object? glows = null,}) {
  return _then(SceneEffects(
motes: null == motes ? _self.motes : motes // ignore: cast_nullable_to_non_nullable
as int,glows: null == glows ? _self.glows : glows // ignore: cast_nullable_to_non_nullable
as List<SceneGlow>,
  ));
}

}


/// Adds pattern-matching-related methods to [SceneEffects].
extension SceneEffectsPatterns on SceneEffects {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SceneEffects value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SceneEffects() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SceneEffects value)  $default,){
final _that = this;
switch (_that) {
case _SceneEffects():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SceneEffects value)?  $default,){
final _that = this;
switch (_that) {
case _SceneEffects() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int motes,  List<SceneGlow> glows)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SceneEffects() when $default != null:
return $default(_that.motes,_that.glows);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int motes,  List<SceneGlow> glows)  $default,) {final _that = this;
switch (_that) {
case _SceneEffects():
return $default(_that.motes,_that.glows);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int motes,  List<SceneGlow> glows)?  $default,) {final _that = this;
switch (_that) {
case _SceneEffects() when $default != null:
return $default(_that.motes,_that.glows);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SceneEffects implements SceneEffects {
  const _SceneEffects({this.motes = 0,  List<SceneGlow> glows = const <SceneGlow>[]}): _glows = glows;
  factory _SceneEffects.fromJson(Map<String, dynamic> json) => _$SceneEffectsFromJson(json);

/// How many specks of light (dust, fireflies) drift over the scene.
@override@JsonKey() final  int motes;
/// Lights in the picture (a candle, a glowing bottle) that flicker.
 final  List<SceneGlow> _glows;
/// Lights in the picture (a candle, a glowing bottle) that flicker.
@override@JsonKey() List<SceneGlow> get glows {
  if (_glows is EqualUnmodifiableListView) return _glows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_glows);
}


/// Create a copy of SceneEffects
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SceneEffectsCopyWith<_SceneEffects> get copyWith => __$SceneEffectsCopyWithImpl<_SceneEffects>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SceneEffectsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SceneEffects&&(identical(other.motes, motes) || other.motes == motes)&&const DeepCollectionEquality().equals(other.glows, _glows));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,motes,const DeepCollectionEquality().hash(_glows));
}

@override
String toString() {
    return 'SceneEffects(motes: $motes, glows: $glows)';
}


}

/// @nodoc
abstract mixin class _$SceneEffectsCopyWith<$Res> implements $SceneEffectsCopyWith<$Res> {
  factory _$SceneEffectsCopyWith(_SceneEffects value, $Res Function(_SceneEffects) _then) = __$SceneEffectsCopyWithImpl;
@override @useResult
$Res call({
 int motes, List<SceneGlow> glows
});




}
/// @nodoc
class __$SceneEffectsCopyWithImpl<$Res>
    implements _$SceneEffectsCopyWith<$Res> {
  __$SceneEffectsCopyWithImpl(this._self, this._then);

  final _SceneEffects _self;
  final $Res Function(_SceneEffects) _then;

/// Create a copy of SceneEffects
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? motes = null,Object? glows = null,}) {
  return _then(_SceneEffects(
motes: null == motes ? _self.motes : motes // ignore: cast_nullable_to_non_nullable
as int,glows: null == glows ? _self._glows : glows // ignore: cast_nullable_to_non_nullable
as List<SceneGlow>,
  ));
}


}


/// @nodoc
mixin _$SceneGlow {

 double get x; double get y; double get radius; String get color;
/// Create a copy of SceneGlow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SceneGlowCopyWith<SceneGlow> get copyWith => _$SceneGlowCopyWithImpl<SceneGlow>(this as SceneGlow, _$identity);

  /// Serializes this SceneGlow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SceneGlow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SceneGlow&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y)&&(identical(other.radius, _this.radius) || other.radius == _this.radius)&&(identical(other.color, _this.color) || other.color == _this.color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SceneGlow;
  return Object.hash(runtimeType,_this.x,_this.y,_this.radius,_this.color);
}

@override
String toString() {
  final _this = this as SceneGlow;
  return 'SceneGlow(x: ${_this.x}, y: ${_this.y}, radius: ${_this.radius}, color: ${_this.color})';
}


}

/// @nodoc
abstract mixin class $SceneGlowCopyWith<$Res>  {
  factory $SceneGlowCopyWith(SceneGlow value, $Res Function(SceneGlow) _then) = _$SceneGlowCopyWithImpl;
@useResult
$Res call({
 double x, double y, double radius, String color
});




}
/// @nodoc
class _$SceneGlowCopyWithImpl<$Res>
    implements $SceneGlowCopyWith<$Res> {
  _$SceneGlowCopyWithImpl(this._self, this._then);

  final SceneGlow _self;
  final $Res Function(SceneGlow) _then;

/// Create a copy of SceneGlow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? x = null,Object? y = null,Object? radius = null,Object? color = null,}) {
  return _then(SceneGlow(
x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,radius: null == radius ? _self.radius : radius // ignore: cast_nullable_to_non_nullable
as double,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SceneGlow].
extension SceneGlowPatterns on SceneGlow {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SceneGlow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SceneGlow() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SceneGlow value)  $default,){
final _that = this;
switch (_that) {
case _SceneGlow():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SceneGlow value)?  $default,){
final _that = this;
switch (_that) {
case _SceneGlow() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double x,  double y,  double radius,  String color)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SceneGlow() when $default != null:
return $default(_that.x,_that.y,_that.radius,_that.color);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double x,  double y,  double radius,  String color)  $default,) {final _that = this;
switch (_that) {
case _SceneGlow():
return $default(_that.x,_that.y,_that.radius,_that.color);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double x,  double y,  double radius,  String color)?  $default,) {final _that = this;
switch (_that) {
case _SceneGlow() when $default != null:
return $default(_that.x,_that.y,_that.radius,_that.color);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SceneGlow implements SceneGlow {
  const _SceneGlow({required this.x, required this.y, required this.radius, required this.color});
  factory _SceneGlow.fromJson(Map<String, dynamic> json) => _$SceneGlowFromJson(json);

@override final  double x;
@override final  double y;
@override final  double radius;
@override final  String color;

/// Create a copy of SceneGlow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SceneGlowCopyWith<_SceneGlow> get copyWith => __$SceneGlowCopyWithImpl<_SceneGlow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SceneGlowToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SceneGlow&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y)&&(identical(other.radius, radius) || other.radius == radius)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,x,y,radius,color);
}

@override
String toString() {
    return 'SceneGlow(x: $x, y: $y, radius: $radius, color: $color)';
}


}

/// @nodoc
abstract mixin class _$SceneGlowCopyWith<$Res> implements $SceneGlowCopyWith<$Res> {
  factory _$SceneGlowCopyWith(_SceneGlow value, $Res Function(_SceneGlow) _then) = __$SceneGlowCopyWithImpl;
@override @useResult
$Res call({
 double x, double y, double radius, String color
});




}
/// @nodoc
class __$SceneGlowCopyWithImpl<$Res>
    implements _$SceneGlowCopyWith<$Res> {
  __$SceneGlowCopyWithImpl(this._self, this._then);

  final _SceneGlow _self;
  final $Res Function(_SceneGlow) _then;

/// Create a copy of SceneGlow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? x = null,Object? y = null,Object? radius = null,Object? color = null,}) {
  return _then(_SceneGlow(
x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,radius: null == radius ? _self.radius : radius // ignore: cast_nullable_to_non_nullable
as double,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$LevelStory {

 String get intro; String get outro; String? get outroTitle;/// When the place was made, e.g. "MS 390" or "6. yüzyıl".
 String? get era;/// Who made it, e.g. "Yaptıran: İmparator II. Wilhelm".
 String? get builder;/// A question that makes the player curious, shown with [era] at the
/// end of the level before this one. It does not give the place away.
 String? get teaser;/// A little-known thing about the place, for those who tap it on the map
/// once it is finished.
 String? get more;
/// Create a copy of LevelStory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LevelStoryCopyWith<LevelStory> get copyWith => _$LevelStoryCopyWithImpl<LevelStory>(this as LevelStory, _$identity);

  /// Serializes this LevelStory to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LevelStory;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LevelStory&&(identical(other.intro, _this.intro) || other.intro == _this.intro)&&(identical(other.outro, _this.outro) || other.outro == _this.outro)&&(identical(other.outroTitle, _this.outroTitle) || other.outroTitle == _this.outroTitle)&&(identical(other.era, _this.era) || other.era == _this.era)&&(identical(other.builder, _this.builder) || other.builder == _this.builder)&&(identical(other.teaser, _this.teaser) || other.teaser == _this.teaser)&&(identical(other.more, _this.more) || other.more == _this.more));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LevelStory;
  return Object.hash(runtimeType,_this.intro,_this.outro,_this.outroTitle,_this.era,_this.builder,_this.teaser,_this.more);
}

@override
String toString() {
  final _this = this as LevelStory;
  return 'LevelStory(intro: ${_this.intro}, outro: ${_this.outro}, outroTitle: ${_this.outroTitle}, era: ${_this.era}, builder: ${_this.builder}, teaser: ${_this.teaser}, more: ${_this.more})';
}


}

/// @nodoc
abstract mixin class $LevelStoryCopyWith<$Res>  {
  factory $LevelStoryCopyWith(LevelStory value, $Res Function(LevelStory) _then) = _$LevelStoryCopyWithImpl;
@useResult
$Res call({
 String intro, String outro, String? outroTitle, String? era, String? builder, String? teaser, String? more
});




}
/// @nodoc
class _$LevelStoryCopyWithImpl<$Res>
    implements $LevelStoryCopyWith<$Res> {
  _$LevelStoryCopyWithImpl(this._self, this._then);

  final LevelStory _self;
  final $Res Function(LevelStory) _then;

/// Create a copy of LevelStory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? intro = null,Object? outro = null,Object? outroTitle = freezed,Object? era = freezed,Object? builder = freezed,Object? teaser = freezed,Object? more = freezed,}) {
  return _then(LevelStory(
intro: null == intro ? _self.intro : intro // ignore: cast_nullable_to_non_nullable
as String,outro: null == outro ? _self.outro : outro // ignore: cast_nullable_to_non_nullable
as String,outroTitle: freezed == outroTitle ? _self.outroTitle : outroTitle // ignore: cast_nullable_to_non_nullable
as String?,era: freezed == era ? _self.era : era // ignore: cast_nullable_to_non_nullable
as String?,builder: freezed == builder ? _self.builder : builder // ignore: cast_nullable_to_non_nullable
as String?,teaser: freezed == teaser ? _self.teaser : teaser // ignore: cast_nullable_to_non_nullable
as String?,more: freezed == more ? _self.more : more // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [LevelStory].
extension LevelStoryPatterns on LevelStory {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LevelStory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LevelStory() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LevelStory value)  $default,){
final _that = this;
switch (_that) {
case _LevelStory():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LevelStory value)?  $default,){
final _that = this;
switch (_that) {
case _LevelStory() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String intro,  String outro,  String? outroTitle,  String? era,  String? builder,  String? teaser,  String? more)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LevelStory() when $default != null:
return $default(_that.intro,_that.outro,_that.outroTitle,_that.era,_that.builder,_that.teaser,_that.more);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String intro,  String outro,  String? outroTitle,  String? era,  String? builder,  String? teaser,  String? more)  $default,) {final _that = this;
switch (_that) {
case _LevelStory():
return $default(_that.intro,_that.outro,_that.outroTitle,_that.era,_that.builder,_that.teaser,_that.more);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String intro,  String outro,  String? outroTitle,  String? era,  String? builder,  String? teaser,  String? more)?  $default,) {final _that = this;
switch (_that) {
case _LevelStory() when $default != null:
return $default(_that.intro,_that.outro,_that.outroTitle,_that.era,_that.builder,_that.teaser,_that.more);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LevelStory implements LevelStory {
  const _LevelStory({required this.intro, required this.outro, this.outroTitle, this.era, this.builder, this.teaser, this.more});
  factory _LevelStory.fromJson(Map<String, dynamic> json) => _$LevelStoryFromJson(json);

@override final  String intro;
@override final  String outro;
@override final  String? outroTitle;
/// When the place was made, e.g. "MS 390" or "6. yüzyıl".
@override final  String? era;
/// Who made it, e.g. "Yaptıran: İmparator II. Wilhelm".
@override final  String? builder;
/// A question that makes the player curious, shown with [era] at the
/// end of the level before this one. It does not give the place away.
@override final  String? teaser;
/// A little-known thing about the place, for those who tap it on the map
/// once it is finished.
@override final  String? more;

/// Create a copy of LevelStory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LevelStoryCopyWith<_LevelStory> get copyWith => __$LevelStoryCopyWithImpl<_LevelStory>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LevelStoryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LevelStory&&(identical(other.intro, intro) || other.intro == intro)&&(identical(other.outro, outro) || other.outro == outro)&&(identical(other.outroTitle, outroTitle) || other.outroTitle == outroTitle)&&(identical(other.era, era) || other.era == era)&&(identical(other.builder, builder) || other.builder == builder)&&(identical(other.teaser, teaser) || other.teaser == teaser)&&(identical(other.more, more) || other.more == more));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,intro,outro,outroTitle,era,builder,teaser,more);
}

@override
String toString() {
    return 'LevelStory(intro: $intro, outro: $outro, outroTitle: $outroTitle, era: $era, builder: $builder, teaser: $teaser, more: $more)';
}


}

/// @nodoc
abstract mixin class _$LevelStoryCopyWith<$Res> implements $LevelStoryCopyWith<$Res> {
  factory _$LevelStoryCopyWith(_LevelStory value, $Res Function(_LevelStory) _then) = __$LevelStoryCopyWithImpl;
@override @useResult
$Res call({
 String intro, String outro, String? outroTitle, String? era, String? builder, String? teaser, String? more
});




}
/// @nodoc
class __$LevelStoryCopyWithImpl<$Res>
    implements _$LevelStoryCopyWith<$Res> {
  __$LevelStoryCopyWithImpl(this._self, this._then);

  final _LevelStory _self;
  final $Res Function(_LevelStory) _then;

/// Create a copy of LevelStory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? intro = null,Object? outro = null,Object? outroTitle = freezed,Object? era = freezed,Object? builder = freezed,Object? teaser = freezed,Object? more = freezed,}) {
  return _then(_LevelStory(
intro: null == intro ? _self.intro : intro // ignore: cast_nullable_to_non_nullable
as String,outro: null == outro ? _self.outro : outro // ignore: cast_nullable_to_non_nullable
as String,outroTitle: freezed == outroTitle ? _self.outroTitle : outroTitle // ignore: cast_nullable_to_non_nullable
as String?,era: freezed == era ? _self.era : era // ignore: cast_nullable_to_non_nullable
as String?,builder: freezed == builder ? _self.builder : builder // ignore: cast_nullable_to_non_nullable
as String?,teaser: freezed == teaser ? _self.teaser : teaser // ignore: cast_nullable_to_non_nullable
as String?,more: freezed == more ? _self.more : more // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$NormalizedPoint {

 double get x; double get y;
/// Create a copy of NormalizedPoint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NormalizedPointCopyWith<NormalizedPoint> get copyWith => _$NormalizedPointCopyWithImpl<NormalizedPoint>(this as NormalizedPoint, _$identity);

  /// Serializes this NormalizedPoint to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NormalizedPoint;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NormalizedPoint&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NormalizedPoint;
  return Object.hash(runtimeType,_this.x,_this.y);
}

@override
String toString() {
  final _this = this as NormalizedPoint;
  return 'NormalizedPoint(x: ${_this.x}, y: ${_this.y})';
}


}

/// @nodoc
abstract mixin class $NormalizedPointCopyWith<$Res>  {
  factory $NormalizedPointCopyWith(NormalizedPoint value, $Res Function(NormalizedPoint) _then) = _$NormalizedPointCopyWithImpl;
@useResult
$Res call({
 double x, double y
});




}
/// @nodoc
class _$NormalizedPointCopyWithImpl<$Res>
    implements $NormalizedPointCopyWith<$Res> {
  _$NormalizedPointCopyWithImpl(this._self, this._then);

  final NormalizedPoint _self;
  final $Res Function(NormalizedPoint) _then;

/// Create a copy of NormalizedPoint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? x = null,Object? y = null,}) {
  return _then(NormalizedPoint(
x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [NormalizedPoint].
extension NormalizedPointPatterns on NormalizedPoint {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NormalizedPoint value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NormalizedPoint() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NormalizedPoint value)  $default,){
final _that = this;
switch (_that) {
case _NormalizedPoint():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NormalizedPoint value)?  $default,){
final _that = this;
switch (_that) {
case _NormalizedPoint() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double x,  double y)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NormalizedPoint() when $default != null:
return $default(_that.x,_that.y);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double x,  double y)  $default,) {final _that = this;
switch (_that) {
case _NormalizedPoint():
return $default(_that.x,_that.y);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double x,  double y)?  $default,) {final _that = this;
switch (_that) {
case _NormalizedPoint() when $default != null:
return $default(_that.x,_that.y);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NormalizedPoint implements NormalizedPoint {
  const _NormalizedPoint({required this.x, required this.y});
  factory _NormalizedPoint.fromJson(Map<String, dynamic> json) => _$NormalizedPointFromJson(json);

@override final  double x;
@override final  double y;

/// Create a copy of NormalizedPoint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NormalizedPointCopyWith<_NormalizedPoint> get copyWith => __$NormalizedPointCopyWithImpl<_NormalizedPoint>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NormalizedPointToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NormalizedPoint&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,x,y);
}

@override
String toString() {
    return 'NormalizedPoint(x: $x, y: $y)';
}


}

/// @nodoc
abstract mixin class _$NormalizedPointCopyWith<$Res> implements $NormalizedPointCopyWith<$Res> {
  factory _$NormalizedPointCopyWith(_NormalizedPoint value, $Res Function(_NormalizedPoint) _then) = __$NormalizedPointCopyWithImpl;
@override @useResult
$Res call({
 double x, double y
});




}
/// @nodoc
class __$NormalizedPointCopyWithImpl<$Res>
    implements _$NormalizedPointCopyWith<$Res> {
  __$NormalizedPointCopyWithImpl(this._self, this._then);

  final _NormalizedPoint _self;
  final $Res Function(_NormalizedPoint) _then;

/// Create a copy of NormalizedPoint
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? x = null,Object? y = null,}) {
  return _then(_NormalizedPoint(
x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
