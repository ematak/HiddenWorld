// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'level_catalog.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LevelCatalog {

 List<WorldEntry> get worlds;
/// Create a copy of LevelCatalog
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LevelCatalogCopyWith<LevelCatalog> get copyWith => _$LevelCatalogCopyWithImpl<LevelCatalog>(this as LevelCatalog, _$identity);

  /// Serializes this LevelCatalog to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LevelCatalog;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LevelCatalog&&const DeepCollectionEquality().equals(other.worlds, _this.worlds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LevelCatalog;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.worlds));
}

@override
String toString() {
  final _this = this as LevelCatalog;
  return 'LevelCatalog(worlds: ${_this.worlds})';
}


}

/// @nodoc
abstract mixin class $LevelCatalogCopyWith<$Res>  {
  factory $LevelCatalogCopyWith(LevelCatalog value, $Res Function(LevelCatalog) _then) = _$LevelCatalogCopyWithImpl;
@useResult
$Res call({
 List<WorldEntry> worlds
});




}
/// @nodoc
class _$LevelCatalogCopyWithImpl<$Res>
    implements $LevelCatalogCopyWith<$Res> {
  _$LevelCatalogCopyWithImpl(this._self, this._then);

  final LevelCatalog _self;
  final $Res Function(LevelCatalog) _then;

/// Create a copy of LevelCatalog
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? worlds = null,}) {
  return _then(LevelCatalog(
worlds: null == worlds ? _self.worlds : worlds // ignore: cast_nullable_to_non_nullable
as List<WorldEntry>,
  ));
}

}


/// Adds pattern-matching-related methods to [LevelCatalog].
extension LevelCatalogPatterns on LevelCatalog {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LevelCatalog value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LevelCatalog() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LevelCatalog value)  $default,){
final _that = this;
switch (_that) {
case _LevelCatalog():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LevelCatalog value)?  $default,){
final _that = this;
switch (_that) {
case _LevelCatalog() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<WorldEntry> worlds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LevelCatalog() when $default != null:
return $default(_that.worlds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<WorldEntry> worlds)  $default,) {final _that = this;
switch (_that) {
case _LevelCatalog():
return $default(_that.worlds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<WorldEntry> worlds)?  $default,) {final _that = this;
switch (_that) {
case _LevelCatalog() when $default != null:
return $default(_that.worlds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LevelCatalog extends LevelCatalog {
  const _LevelCatalog({required  List<WorldEntry> worlds}): _worlds = worlds,super._();
  factory _LevelCatalog.fromJson(Map<String, dynamic> json) => _$LevelCatalogFromJson(json);

 final  List<WorldEntry> _worlds;
@override List<WorldEntry> get worlds {
  if (_worlds is EqualUnmodifiableListView) return _worlds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_worlds);
}


/// Create a copy of LevelCatalog
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LevelCatalogCopyWith<_LevelCatalog> get copyWith => __$LevelCatalogCopyWithImpl<_LevelCatalog>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LevelCatalogToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LevelCatalog&&const DeepCollectionEquality().equals(other.worlds, _worlds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_worlds));
}

@override
String toString() {
    return 'LevelCatalog(worlds: $worlds)';
}


}

/// @nodoc
abstract mixin class _$LevelCatalogCopyWith<$Res> implements $LevelCatalogCopyWith<$Res> {
  factory _$LevelCatalogCopyWith(_LevelCatalog value, $Res Function(_LevelCatalog) _then) = __$LevelCatalogCopyWithImpl;
@override @useResult
$Res call({
 List<WorldEntry> worlds
});




}
/// @nodoc
class __$LevelCatalogCopyWithImpl<$Res>
    implements _$LevelCatalogCopyWith<$Res> {
  __$LevelCatalogCopyWithImpl(this._self, this._then);

  final _LevelCatalog _self;
  final $Res Function(_LevelCatalog) _then;

/// Create a copy of LevelCatalog
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? worlds = null,}) {
  return _then(_LevelCatalog(
worlds: null == worlds ? _self._worlds : worlds // ignore: cast_nullable_to_non_nullable
as List<WorldEntry>,
  ));
}


}


/// @nodoc
mixin _$WorldEntry {

 String get id; String get title; List<LevelEntry> get levels;
/// Create a copy of WorldEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorldEntryCopyWith<WorldEntry> get copyWith => _$WorldEntryCopyWithImpl<WorldEntry>(this as WorldEntry, _$identity);

  /// Serializes this WorldEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorldEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorldEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&const DeepCollectionEquality().equals(other.levels, _this.levels));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorldEntry;
  return Object.hash(runtimeType,_this.id,_this.title,const DeepCollectionEquality().hash(_this.levels));
}

@override
String toString() {
  final _this = this as WorldEntry;
  return 'WorldEntry(id: ${_this.id}, title: ${_this.title}, levels: ${_this.levels})';
}


}

/// @nodoc
abstract mixin class $WorldEntryCopyWith<$Res>  {
  factory $WorldEntryCopyWith(WorldEntry value, $Res Function(WorldEntry) _then) = _$WorldEntryCopyWithImpl;
@useResult
$Res call({
 String id, String title, List<LevelEntry> levels
});




}
/// @nodoc
class _$WorldEntryCopyWithImpl<$Res>
    implements $WorldEntryCopyWith<$Res> {
  _$WorldEntryCopyWithImpl(this._self, this._then);

  final WorldEntry _self;
  final $Res Function(WorldEntry) _then;

/// Create a copy of WorldEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? levels = null,}) {
  return _then(WorldEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,levels: null == levels ? _self.levels : levels // ignore: cast_nullable_to_non_nullable
as List<LevelEntry>,
  ));
}

}


/// Adds pattern-matching-related methods to [WorldEntry].
extension WorldEntryPatterns on WorldEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorldEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorldEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorldEntry value)  $default,){
final _that = this;
switch (_that) {
case _WorldEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorldEntry value)?  $default,){
final _that = this;
switch (_that) {
case _WorldEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  List<LevelEntry> levels)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorldEntry() when $default != null:
return $default(_that.id,_that.title,_that.levels);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  List<LevelEntry> levels)  $default,) {final _that = this;
switch (_that) {
case _WorldEntry():
return $default(_that.id,_that.title,_that.levels);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  List<LevelEntry> levels)?  $default,) {final _that = this;
switch (_that) {
case _WorldEntry() when $default != null:
return $default(_that.id,_that.title,_that.levels);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorldEntry implements WorldEntry {
  const _WorldEntry({required this.id, required this.title, required  List<LevelEntry> levels}): _levels = levels;
  factory _WorldEntry.fromJson(Map<String, dynamic> json) => _$WorldEntryFromJson(json);

@override final  String id;
@override final  String title;
 final  List<LevelEntry> _levels;
@override List<LevelEntry> get levels {
  if (_levels is EqualUnmodifiableListView) return _levels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_levels);
}


/// Create a copy of WorldEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorldEntryCopyWith<_WorldEntry> get copyWith => __$WorldEntryCopyWithImpl<_WorldEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorldEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorldEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&const DeepCollectionEquality().equals(other.levels, _levels));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,const DeepCollectionEquality().hash(_levels));
}

@override
String toString() {
    return 'WorldEntry(id: $id, title: $title, levels: $levels)';
}


}

/// @nodoc
abstract mixin class _$WorldEntryCopyWith<$Res> implements $WorldEntryCopyWith<$Res> {
  factory _$WorldEntryCopyWith(_WorldEntry value, $Res Function(_WorldEntry) _then) = __$WorldEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, List<LevelEntry> levels
});




}
/// @nodoc
class __$WorldEntryCopyWithImpl<$Res>
    implements _$WorldEntryCopyWith<$Res> {
  __$WorldEntryCopyWithImpl(this._self, this._then);

  final _WorldEntry _self;
  final $Res Function(_WorldEntry) _then;

/// Create a copy of WorldEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? levels = null,}) {
  return _then(_WorldEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,levels: null == levels ? _self._levels : levels // ignore: cast_nullable_to_non_nullable
as List<LevelEntry>,
  ));
}


}


/// @nodoc
mixin _$LevelEntry {

 String get id; String get title;/// Asset path of the level's JSON file.
 String get asset;/// For a level that reuses a scene: the ids of the scene's objects to
/// find, in the scene file at [asset]; the others become scenery. Null
/// to find every object, the file then being the level itself.
 List<String>? get find;/// Plays the scene flipped left to right, so a scene that comes back
/// has every object in a new place.
 bool get mirror;
/// Create a copy of LevelEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LevelEntryCopyWith<LevelEntry> get copyWith => _$LevelEntryCopyWithImpl<LevelEntry>(this as LevelEntry, _$identity);

  /// Serializes this LevelEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LevelEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LevelEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.asset, _this.asset) || other.asset == _this.asset)&&const DeepCollectionEquality().equals(other.find, _this.find)&&(identical(other.mirror, _this.mirror) || other.mirror == _this.mirror));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LevelEntry;
  return Object.hash(runtimeType,_this.id,_this.title,_this.asset,const DeepCollectionEquality().hash(_this.find),_this.mirror);
}

@override
String toString() {
  final _this = this as LevelEntry;
  return 'LevelEntry(id: ${_this.id}, title: ${_this.title}, asset: ${_this.asset}, find: ${_this.find}, mirror: ${_this.mirror})';
}


}

/// @nodoc
abstract mixin class $LevelEntryCopyWith<$Res>  {
  factory $LevelEntryCopyWith(LevelEntry value, $Res Function(LevelEntry) _then) = _$LevelEntryCopyWithImpl;
@useResult
$Res call({
 String id, String title, String asset, List<String>? find, bool mirror
});




}
/// @nodoc
class _$LevelEntryCopyWithImpl<$Res>
    implements $LevelEntryCopyWith<$Res> {
  _$LevelEntryCopyWithImpl(this._self, this._then);

  final LevelEntry _self;
  final $Res Function(LevelEntry) _then;

/// Create a copy of LevelEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? asset = null,Object? find = freezed,Object? mirror = null,}) {
  return _then(LevelEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,asset: null == asset ? _self.asset : asset // ignore: cast_nullable_to_non_nullable
as String,find: freezed == find ? _self.find : find // ignore: cast_nullable_to_non_nullable
as List<String>?,mirror: null == mirror ? _self.mirror : mirror // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [LevelEntry].
extension LevelEntryPatterns on LevelEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LevelEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LevelEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LevelEntry value)  $default,){
final _that = this;
switch (_that) {
case _LevelEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LevelEntry value)?  $default,){
final _that = this;
switch (_that) {
case _LevelEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String asset,  List<String>? find,  bool mirror)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LevelEntry() when $default != null:
return $default(_that.id,_that.title,_that.asset,_that.find,_that.mirror);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String asset,  List<String>? find,  bool mirror)  $default,) {final _that = this;
switch (_that) {
case _LevelEntry():
return $default(_that.id,_that.title,_that.asset,_that.find,_that.mirror);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String asset,  List<String>? find,  bool mirror)?  $default,) {final _that = this;
switch (_that) {
case _LevelEntry() when $default != null:
return $default(_that.id,_that.title,_that.asset,_that.find,_that.mirror);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LevelEntry implements LevelEntry {
  const _LevelEntry({required this.id, required this.title, required this.asset,  List<String>? find, this.mirror = false}): _find = find;
  factory _LevelEntry.fromJson(Map<String, dynamic> json) => _$LevelEntryFromJson(json);

@override final  String id;
@override final  String title;
/// Asset path of the level's JSON file.
@override final  String asset;
/// For a level that reuses a scene: the ids of the scene's objects to
/// find, in the scene file at [asset]; the others become scenery. Null
/// to find every object, the file then being the level itself.
 final  List<String>? _find;
/// For a level that reuses a scene: the ids of the scene's objects to
/// find, in the scene file at [asset]; the others become scenery. Null
/// to find every object, the file then being the level itself.
@override List<String>? get find {
  final value = _find;
  if (value == null) return null;
  if (_find is EqualUnmodifiableListView) return _find;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Plays the scene flipped left to right, so a scene that comes back
/// has every object in a new place.
@override@JsonKey() final  bool mirror;

/// Create a copy of LevelEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LevelEntryCopyWith<_LevelEntry> get copyWith => __$LevelEntryCopyWithImpl<_LevelEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LevelEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LevelEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.asset, asset) || other.asset == asset)&&const DeepCollectionEquality().equals(other.find, _find)&&(identical(other.mirror, mirror) || other.mirror == mirror));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,asset,const DeepCollectionEquality().hash(_find),mirror);
}

@override
String toString() {
    return 'LevelEntry(id: $id, title: $title, asset: $asset, find: $find, mirror: $mirror)';
}


}

/// @nodoc
abstract mixin class _$LevelEntryCopyWith<$Res> implements $LevelEntryCopyWith<$Res> {
  factory _$LevelEntryCopyWith(_LevelEntry value, $Res Function(_LevelEntry) _then) = __$LevelEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String asset, List<String>? find, bool mirror
});




}
/// @nodoc
class __$LevelEntryCopyWithImpl<$Res>
    implements _$LevelEntryCopyWith<$Res> {
  __$LevelEntryCopyWithImpl(this._self, this._then);

  final _LevelEntry _self;
  final $Res Function(_LevelEntry) _then;

/// Create a copy of LevelEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? asset = null,Object? find = freezed,Object? mirror = null,}) {
  return _then(_LevelEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,asset: null == asset ? _self.asset : asset // ignore: cast_nullable_to_non_nullable
as String,find: freezed == find ? _self._find : find // ignore: cast_nullable_to_non_nullable
as List<String>?,mirror: null == mirror ? _self.mirror : mirror // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
