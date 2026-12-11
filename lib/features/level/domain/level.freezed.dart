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
 int get schemaVersion; String get id; String get worldId; String get title; SceneImage get scene; List<HiddenObject> get objects;/// Time limit of the timed mode; derived from the object count if absent.
 int? get timeLimitSeconds;/// Story text for the story mode; levels without one play it as classic.
 LevelStory? get story;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Level&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.worldId, _this.worldId) || other.worldId == _this.worldId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.scene, _this.scene) || other.scene == _this.scene)&&const DeepCollectionEquality().equals(other.objects, _this.objects)&&(identical(other.timeLimitSeconds, _this.timeLimitSeconds) || other.timeLimitSeconds == _this.timeLimitSeconds)&&(identical(other.story, _this.story) || other.story == _this.story));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Level;
  return Object.hash(runtimeType,_this.schemaVersion,_this.id,_this.worldId,_this.title,_this.scene,const DeepCollectionEquality().hash(_this.objects),_this.timeLimitSeconds,_this.story);
}

@override
String toString() {
  final _this = this as Level;
  return 'Level(schemaVersion: ${_this.schemaVersion}, id: ${_this.id}, worldId: ${_this.worldId}, title: ${_this.title}, scene: ${_this.scene}, objects: ${_this.objects}, timeLimitSeconds: ${_this.timeLimitSeconds}, story: ${_this.story})';
}


}

/// @nodoc
abstract mixin class $LevelCopyWith<$Res>  {
  factory $LevelCopyWith(Level value, $Res Function(Level) _then) = _$LevelCopyWithImpl;
@useResult
$Res call({
 int schemaVersion, String id, String worldId, String title, SceneImage scene, List<HiddenObject> objects, int? timeLimitSeconds, LevelStory? story
});


$SceneImageCopyWith<$Res> get scene;$LevelStoryCopyWith<$Res>? get story;

}
/// @nodoc
class _$LevelCopyWithImpl<$Res>
    implements $LevelCopyWith<$Res> {
  _$LevelCopyWithImpl(this._self, this._then);

  final Level _self;
  final $Res Function(Level) _then;

/// Create a copy of Level
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? schemaVersion = null,Object? id = null,Object? worldId = null,Object? title = null,Object? scene = null,Object? objects = null,Object? timeLimitSeconds = freezed,Object? story = freezed,}) {
  return _then(Level(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,worldId: null == worldId ? _self.worldId : worldId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,scene: null == scene ? _self.scene : scene // ignore: cast_nullable_to_non_nullable
as SceneImage,objects: null == objects ? _self.objects : objects // ignore: cast_nullable_to_non_nullable
as List<HiddenObject>,timeLimitSeconds: freezed == timeLimitSeconds ? _self.timeLimitSeconds : timeLimitSeconds // ignore: cast_nullable_to_non_nullable
as int?,story: freezed == story ? _self.story : story // ignore: cast_nullable_to_non_nullable
as LevelStory?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int schemaVersion,  String id,  String worldId,  String title,  SceneImage scene,  List<HiddenObject> objects,  int? timeLimitSeconds,  LevelStory? story)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Level() when $default != null:
return $default(_that.schemaVersion,_that.id,_that.worldId,_that.title,_that.scene,_that.objects,_that.timeLimitSeconds,_that.story);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int schemaVersion,  String id,  String worldId,  String title,  SceneImage scene,  List<HiddenObject> objects,  int? timeLimitSeconds,  LevelStory? story)  $default,) {final _that = this;
switch (_that) {
case _Level():
return $default(_that.schemaVersion,_that.id,_that.worldId,_that.title,_that.scene,_that.objects,_that.timeLimitSeconds,_that.story);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int schemaVersion,  String id,  String worldId,  String title,  SceneImage scene,  List<HiddenObject> objects,  int? timeLimitSeconds,  LevelStory? story)?  $default,) {final _that = this;
switch (_that) {
case _Level() when $default != null:
return $default(_that.schemaVersion,_that.id,_that.worldId,_that.title,_that.scene,_that.objects,_that.timeLimitSeconds,_that.story);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Level implements Level {
  const _Level({required this.schemaVersion, required this.id, required this.worldId, required this.title, required this.scene, required  List<HiddenObject> objects, this.timeLimitSeconds, this.story}): _objects = objects;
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

/// Time limit of the timed mode; derived from the object count if absent.
@override final  int? timeLimitSeconds;
/// Story text for the story mode; levels without one play it as classic.
@override final  LevelStory? story;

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Level&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.id, id) || other.id == id)&&(identical(other.worldId, worldId) || other.worldId == worldId)&&(identical(other.title, title) || other.title == title)&&(identical(other.scene, scene) || other.scene == scene)&&const DeepCollectionEquality().equals(other.objects, _objects)&&(identical(other.timeLimitSeconds, timeLimitSeconds) || other.timeLimitSeconds == timeLimitSeconds)&&(identical(other.story, story) || other.story == story));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,schemaVersion,id,worldId,title,scene,const DeepCollectionEquality().hash(_objects),timeLimitSeconds,story);
}

@override
String toString() {
    return 'Level(schemaVersion: $schemaVersion, id: $id, worldId: $worldId, title: $title, scene: $scene, objects: $objects, timeLimitSeconds: $timeLimitSeconds, story: $story)';
}


}

/// @nodoc
abstract mixin class _$LevelCopyWith<$Res> implements $LevelCopyWith<$Res> {
  factory _$LevelCopyWith(_Level value, $Res Function(_Level) _then) = __$LevelCopyWithImpl;
@override @useResult
$Res call({
 int schemaVersion, String id, String worldId, String title, SceneImage scene, List<HiddenObject> objects, int? timeLimitSeconds, LevelStory? story
});


@override $SceneImageCopyWith<$Res> get scene;@override $LevelStoryCopyWith<$Res>? get story;

}
/// @nodoc
class __$LevelCopyWithImpl<$Res>
    implements _$LevelCopyWith<$Res> {
  __$LevelCopyWithImpl(this._self, this._then);

  final _Level _self;
  final $Res Function(_Level) _then;

/// Create a copy of Level
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? schemaVersion = null,Object? id = null,Object? worldId = null,Object? title = null,Object? scene = null,Object? objects = null,Object? timeLimitSeconds = freezed,Object? story = freezed,}) {
  return _then(_Level(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,worldId: null == worldId ? _self.worldId : worldId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,scene: null == scene ? _self.scene : scene // ignore: cast_nullable_to_non_nullable
as SceneImage,objects: null == objects ? _self._objects : objects // ignore: cast_nullable_to_non_nullable
as List<HiddenObject>,timeLimitSeconds: freezed == timeLimitSeconds ? _self.timeLimitSeconds : timeLimitSeconds // ignore: cast_nullable_to_non_nullable
as int?,story: freezed == story ? _self.story : story // ignore: cast_nullable_to_non_nullable
as LevelStory?,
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
}
}


/// @nodoc
mixin _$SceneImage {

 String get asset; int get width; int get height;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SceneImage&&(identical(other.asset, _this.asset) || other.asset == _this.asset)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SceneImage;
  return Object.hash(runtimeType,_this.asset,_this.width,_this.height);
}

@override
String toString() {
  final _this = this as SceneImage;
  return 'SceneImage(asset: ${_this.asset}, width: ${_this.width}, height: ${_this.height})';
}


}

/// @nodoc
abstract mixin class $SceneImageCopyWith<$Res>  {
  factory $SceneImageCopyWith(SceneImage value, $Res Function(SceneImage) _then) = _$SceneImageCopyWithImpl;
@useResult
$Res call({
 String asset, int width, int height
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
@pragma('vm:prefer-inline') @override $Res call({Object? asset = null,Object? width = null,Object? height = null,}) {
  return _then(SceneImage(
asset: null == asset ? _self.asset : asset // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String asset,  int width,  int height)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SceneImage() when $default != null:
return $default(_that.asset,_that.width,_that.height);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String asset,  int width,  int height)  $default,) {final _that = this;
switch (_that) {
case _SceneImage():
return $default(_that.asset,_that.width,_that.height);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String asset,  int width,  int height)?  $default,) {final _that = this;
switch (_that) {
case _SceneImage() when $default != null:
return $default(_that.asset,_that.width,_that.height);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SceneImage implements SceneImage {
  const _SceneImage({required this.asset, required this.width, required this.height});
  factory _SceneImage.fromJson(Map<String, dynamic> json) => _$SceneImageFromJson(json);

@override final  String asset;
@override final  int width;
@override final  int height;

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SceneImage&&(identical(other.asset, asset) || other.asset == asset)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,asset,width,height);
}

@override
String toString() {
    return 'SceneImage(asset: $asset, width: $width, height: $height)';
}


}

/// @nodoc
abstract mixin class _$SceneImageCopyWith<$Res> implements $SceneImageCopyWith<$Res> {
  factory _$SceneImageCopyWith(_SceneImage value, $Res Function(_SceneImage) _then) = __$SceneImageCopyWithImpl;
@override @useResult
$Res call({
 String asset, int width, int height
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
@override @pragma('vm:prefer-inline') $Res call({Object? asset = null,Object? width = null,Object? height = null,}) {
  return _then(_SceneImage(
asset: null == asset ? _self.asset : asset // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$HiddenObject {

 String get id; String get name;/// Polygon around the object, in coordinates normalized to the scene
/// (0..1), so it stays correct whatever resolution the image ships at.
 List<NormalizedPoint> get hitArea;/// Riddle that describes the object in the story mode, e.g. "Kapıları
/// açan küçük metal". The name is shown when absent.
 String? get clue;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HiddenObject&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.hitArea, _this.hitArea)&&(identical(other.clue, _this.clue) || other.clue == _this.clue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HiddenObject;
  return Object.hash(runtimeType,_this.id,_this.name,const DeepCollectionEquality().hash(_this.hitArea),_this.clue);
}

@override
String toString() {
  final _this = this as HiddenObject;
  return 'HiddenObject(id: ${_this.id}, name: ${_this.name}, hitArea: ${_this.hitArea}, clue: ${_this.clue})';
}


}

/// @nodoc
abstract mixin class $HiddenObjectCopyWith<$Res>  {
  factory $HiddenObjectCopyWith(HiddenObject value, $Res Function(HiddenObject) _then) = _$HiddenObjectCopyWithImpl;
@useResult
$Res call({
 String id, String name, List<NormalizedPoint> hitArea, String? clue
});




}
/// @nodoc
class _$HiddenObjectCopyWithImpl<$Res>
    implements $HiddenObjectCopyWith<$Res> {
  _$HiddenObjectCopyWithImpl(this._self, this._then);

  final HiddenObject _self;
  final $Res Function(HiddenObject) _then;

/// Create a copy of HiddenObject
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? hitArea = null,Object? clue = freezed,}) {
  return _then(HiddenObject(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,hitArea: null == hitArea ? _self.hitArea : hitArea // ignore: cast_nullable_to_non_nullable
as List<NormalizedPoint>,clue: freezed == clue ? _self.clue : clue // ignore: cast_nullable_to_non_nullable
as String?,
  ));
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  List<NormalizedPoint> hitArea,  String? clue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HiddenObject() when $default != null:
return $default(_that.id,_that.name,_that.hitArea,_that.clue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  List<NormalizedPoint> hitArea,  String? clue)  $default,) {final _that = this;
switch (_that) {
case _HiddenObject():
return $default(_that.id,_that.name,_that.hitArea,_that.clue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  List<NormalizedPoint> hitArea,  String? clue)?  $default,) {final _that = this;
switch (_that) {
case _HiddenObject() when $default != null:
return $default(_that.id,_that.name,_that.hitArea,_that.clue);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HiddenObject implements HiddenObject {
  const _HiddenObject({required this.id, required this.name, required  List<NormalizedPoint> hitArea, this.clue}): _hitArea = hitArea;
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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HiddenObject&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.hitArea, _hitArea)&&(identical(other.clue, clue) || other.clue == clue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,const DeepCollectionEquality().hash(_hitArea),clue);
}

@override
String toString() {
    return 'HiddenObject(id: $id, name: $name, hitArea: $hitArea, clue: $clue)';
}


}

/// @nodoc
abstract mixin class _$HiddenObjectCopyWith<$Res> implements $HiddenObjectCopyWith<$Res> {
  factory _$HiddenObjectCopyWith(_HiddenObject value, $Res Function(_HiddenObject) _then) = __$HiddenObjectCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, List<NormalizedPoint> hitArea, String? clue
});




}
/// @nodoc
class __$HiddenObjectCopyWithImpl<$Res>
    implements _$HiddenObjectCopyWith<$Res> {
  __$HiddenObjectCopyWithImpl(this._self, this._then);

  final _HiddenObject _self;
  final $Res Function(_HiddenObject) _then;

/// Create a copy of HiddenObject
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? hitArea = null,Object? clue = freezed,}) {
  return _then(_HiddenObject(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,hitArea: null == hitArea ? _self._hitArea : hitArea // ignore: cast_nullable_to_non_nullable
as List<NormalizedPoint>,clue: freezed == clue ? _self.clue : clue // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$LevelStory {

 String get intro; String get outro;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LevelStory&&(identical(other.intro, _this.intro) || other.intro == _this.intro)&&(identical(other.outro, _this.outro) || other.outro == _this.outro));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LevelStory;
  return Object.hash(runtimeType,_this.intro,_this.outro);
}

@override
String toString() {
  final _this = this as LevelStory;
  return 'LevelStory(intro: ${_this.intro}, outro: ${_this.outro})';
}


}

/// @nodoc
abstract mixin class $LevelStoryCopyWith<$Res>  {
  factory $LevelStoryCopyWith(LevelStory value, $Res Function(LevelStory) _then) = _$LevelStoryCopyWithImpl;
@useResult
$Res call({
 String intro, String outro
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
@pragma('vm:prefer-inline') @override $Res call({Object? intro = null,Object? outro = null,}) {
  return _then(LevelStory(
intro: null == intro ? _self.intro : intro // ignore: cast_nullable_to_non_nullable
as String,outro: null == outro ? _self.outro : outro // ignore: cast_nullable_to_non_nullable
as String,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String intro,  String outro)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LevelStory() when $default != null:
return $default(_that.intro,_that.outro);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String intro,  String outro)  $default,) {final _that = this;
switch (_that) {
case _LevelStory():
return $default(_that.intro,_that.outro);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String intro,  String outro)?  $default,) {final _that = this;
switch (_that) {
case _LevelStory() when $default != null:
return $default(_that.intro,_that.outro);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LevelStory implements LevelStory {
  const _LevelStory({required this.intro, required this.outro});
  factory _LevelStory.fromJson(Map<String, dynamic> json) => _$LevelStoryFromJson(json);

@override final  String intro;
@override final  String outro;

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LevelStory&&(identical(other.intro, intro) || other.intro == intro)&&(identical(other.outro, outro) || other.outro == outro));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,intro,outro);
}

@override
String toString() {
    return 'LevelStory(intro: $intro, outro: $outro)';
}


}

/// @nodoc
abstract mixin class _$LevelStoryCopyWith<$Res> implements $LevelStoryCopyWith<$Res> {
  factory _$LevelStoryCopyWith(_LevelStory value, $Res Function(_LevelStory) _then) = __$LevelStoryCopyWithImpl;
@override @useResult
$Res call({
 String intro, String outro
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
@override @pragma('vm:prefer-inline') $Res call({Object? intro = null,Object? outro = null,}) {
  return _then(_LevelStory(
intro: null == intro ? _self.intro : intro // ignore: cast_nullable_to_non_nullable
as String,outro: null == outro ? _self.outro : outro // ignore: cast_nullable_to_non_nullable
as String,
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
