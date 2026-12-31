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
mixin _$DifferencePictures {

 String get parts; List<List<double>> get areas; List<List<int>> get cuts;
/// Create a copy of DifferencePictures
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DifferencePicturesCopyWith<DifferencePictures> get copyWith => _$DifferencePicturesCopyWithImpl<DifferencePictures>(this as DifferencePictures, _$identity);

  /// Serializes this DifferencePictures to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DifferencePictures;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DifferencePictures&&(identical(other.parts, _this.parts) || other.parts == _this.parts)&&const DeepCollectionEquality().equals(other.areas, _this.areas)&&const DeepCollectionEquality().equals(other.cuts, _this.cuts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DifferencePictures;
  return Object.hash(runtimeType,_this.parts,const DeepCollectionEquality().hash(_this.areas),const DeepCollectionEquality().hash(_this.cuts));
}

@override
String toString() {
  final _this = this as DifferencePictures;
  return 'DifferencePictures(parts: ${_this.parts}, areas: ${_this.areas}, cuts: ${_this.cuts})';
}


}

/// @nodoc
abstract mixin class $DifferencePicturesCopyWith<$Res>  {
  factory $DifferencePicturesCopyWith(DifferencePictures value, $Res Function(DifferencePictures) _then) = _$DifferencePicturesCopyWithImpl;
@useResult
$Res call({
 String parts, List<List<double>> areas, List<List<int>> cuts
});




}
/// @nodoc
class _$DifferencePicturesCopyWithImpl<$Res>
    implements $DifferencePicturesCopyWith<$Res> {
  _$DifferencePicturesCopyWithImpl(this._self, this._then);

  final DifferencePictures _self;
  final $Res Function(DifferencePictures) _then;

/// Create a copy of DifferencePictures
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? parts = null,Object? areas = null,Object? cuts = null,}) {
  return _then(DifferencePictures(
parts: null == parts ? _self.parts : parts // ignore: cast_nullable_to_non_nullable
as String,areas: null == areas ? _self.areas : areas // ignore: cast_nullable_to_non_nullable
as List<List<double>>,cuts: null == cuts ? _self.cuts : cuts // ignore: cast_nullable_to_non_nullable
as List<List<int>>,
  ));
}

}


/// Adds pattern-matching-related methods to [DifferencePictures].
extension DifferencePicturesPatterns on DifferencePictures {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DifferencePictures value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DifferencePictures() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DifferencePictures value)  $default,){
final _that = this;
switch (_that) {
case _DifferencePictures():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DifferencePictures value)?  $default,){
final _that = this;
switch (_that) {
case _DifferencePictures() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String parts,  List<List<double>> areas,  List<List<int>> cuts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DifferencePictures() when $default != null:
return $default(_that.parts,_that.areas,_that.cuts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String parts,  List<List<double>> areas,  List<List<int>> cuts)  $default,) {final _that = this;
switch (_that) {
case _DifferencePictures():
return $default(_that.parts,_that.areas,_that.cuts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String parts,  List<List<double>> areas,  List<List<int>> cuts)?  $default,) {final _that = this;
switch (_that) {
case _DifferencePictures() when $default != null:
return $default(_that.parts,_that.areas,_that.cuts);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DifferencePictures implements DifferencePictures {
  const _DifferencePictures({required this.parts, required  List<List<double>> areas, required  List<List<int>> cuts}): _areas = areas,_cuts = cuts;
  factory _DifferencePictures.fromJson(Map<String, dynamic> json) => _$DifferencePicturesFromJson(json);

@override final  String parts;
 final  List<List<double>> _areas;
@override List<List<double>> get areas {
  if (_areas is EqualUnmodifiableListView) return _areas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_areas);
}

 final  List<List<int>> _cuts;
@override List<List<int>> get cuts {
  if (_cuts is EqualUnmodifiableListView) return _cuts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cuts);
}


/// Create a copy of DifferencePictures
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DifferencePicturesCopyWith<_DifferencePictures> get copyWith => __$DifferencePicturesCopyWithImpl<_DifferencePictures>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DifferencePicturesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DifferencePictures&&(identical(other.parts, parts) || other.parts == parts)&&const DeepCollectionEquality().equals(other.areas, _areas)&&const DeepCollectionEquality().equals(other.cuts, _cuts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,parts,const DeepCollectionEquality().hash(_areas),const DeepCollectionEquality().hash(_cuts));
}

@override
String toString() {
    return 'DifferencePictures(parts: $parts, areas: $areas, cuts: $cuts)';
}


}

/// @nodoc
abstract mixin class _$DifferencePicturesCopyWith<$Res> implements $DifferencePicturesCopyWith<$Res> {
  factory _$DifferencePicturesCopyWith(_DifferencePictures value, $Res Function(_DifferencePictures) _then) = __$DifferencePicturesCopyWithImpl;
@override @useResult
$Res call({
 String parts, List<List<double>> areas, List<List<int>> cuts
});




}
/// @nodoc
class __$DifferencePicturesCopyWithImpl<$Res>
    implements _$DifferencePicturesCopyWith<$Res> {
  __$DifferencePicturesCopyWithImpl(this._self, this._then);

  final _DifferencePictures _self;
  final $Res Function(_DifferencePictures) _then;

/// Create a copy of DifferencePictures
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? parts = null,Object? areas = null,Object? cuts = null,}) {
  return _then(_DifferencePictures(
parts: null == parts ? _self.parts : parts // ignore: cast_nullable_to_non_nullable
as String,areas: null == areas ? _self._areas : areas // ignore: cast_nullable_to_non_nullable
as List<List<double>>,cuts: null == cuts ? _self._cuts : cuts // ignore: cast_nullable_to_non_nullable
as List<List<int>>,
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
 bool get mirror; LevelKind get kind;/// What this visit tells about the place; null for the story in the
/// level's file. With one, the file belongs to another level, of the
/// same place.
 LevelStory? get story;/// A picture of its own, shown instead of the scene's: a puzzle does not
/// show again what was searched. Null for the scene's.
 String? get picture;/// Set for [LevelKind.differences].
 DifferencePictures? get differences;/// Set for [LevelKind.tiles]: what is on the tiles, by asset path, with
/// their names. Every such level has its own.
 Map<String, String>? get tiles;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LevelEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.asset, _this.asset) || other.asset == _this.asset)&&const DeepCollectionEquality().equals(other.find, _this.find)&&(identical(other.mirror, _this.mirror) || other.mirror == _this.mirror)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.story, _this.story) || other.story == _this.story)&&(identical(other.picture, _this.picture) || other.picture == _this.picture)&&(identical(other.differences, _this.differences) || other.differences == _this.differences)&&const DeepCollectionEquality().equals(other.tiles, _this.tiles));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LevelEntry;
  return Object.hash(runtimeType,_this.id,_this.title,_this.asset,const DeepCollectionEquality().hash(_this.find),_this.mirror,_this.kind,_this.story,_this.picture,_this.differences,const DeepCollectionEquality().hash(_this.tiles));
}

@override
String toString() {
  final _this = this as LevelEntry;
  return 'LevelEntry(id: ${_this.id}, title: ${_this.title}, asset: ${_this.asset}, find: ${_this.find}, mirror: ${_this.mirror}, kind: ${_this.kind}, story: ${_this.story}, picture: ${_this.picture}, differences: ${_this.differences}, tiles: ${_this.tiles})';
}


}

/// @nodoc
abstract mixin class $LevelEntryCopyWith<$Res>  {
  factory $LevelEntryCopyWith(LevelEntry value, $Res Function(LevelEntry) _then) = _$LevelEntryCopyWithImpl;
@useResult
$Res call({
 String id, String title, String asset, List<String>? find, bool mirror, LevelKind kind, LevelStory? story, String? picture, DifferencePictures? differences, Map<String, String>? tiles
});


$LevelStoryCopyWith<$Res>? get story;$DifferencePicturesCopyWith<$Res>? get differences;

}
/// @nodoc
class _$LevelEntryCopyWithImpl<$Res>
    implements $LevelEntryCopyWith<$Res> {
  _$LevelEntryCopyWithImpl(this._self, this._then);

  final LevelEntry _self;
  final $Res Function(LevelEntry) _then;

/// Create a copy of LevelEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? asset = null,Object? find = freezed,Object? mirror = null,Object? kind = null,Object? story = freezed,Object? picture = freezed,Object? differences = freezed,Object? tiles = freezed,}) {
  return _then(LevelEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,asset: null == asset ? _self.asset : asset // ignore: cast_nullable_to_non_nullable
as String,find: freezed == find ? _self.find : find // ignore: cast_nullable_to_non_nullable
as List<String>?,mirror: null == mirror ? _self.mirror : mirror // ignore: cast_nullable_to_non_nullable
as bool,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as LevelKind,story: freezed == story ? _self.story : story // ignore: cast_nullable_to_non_nullable
as LevelStory?,picture: freezed == picture ? _self.picture : picture // ignore: cast_nullable_to_non_nullable
as String?,differences: freezed == differences ? _self.differences : differences // ignore: cast_nullable_to_non_nullable
as DifferencePictures?,tiles: freezed == tiles ? _self.tiles : tiles // ignore: cast_nullable_to_non_nullable
as Map<String, String>?,
  ));
}
/// Create a copy of LevelEntry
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
}/// Create a copy of LevelEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DifferencePicturesCopyWith<$Res>? get differences {
    if (_self.differences == null) {
    return null;
  }

  return $DifferencePicturesCopyWith<$Res>(_self.differences!, (value) {
    return _then(_self.copyWith(differences: value));
  });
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String asset,  List<String>? find,  bool mirror,  LevelKind kind,  LevelStory? story,  String? picture,  DifferencePictures? differences,  Map<String, String>? tiles)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LevelEntry() when $default != null:
return $default(_that.id,_that.title,_that.asset,_that.find,_that.mirror,_that.kind,_that.story,_that.picture,_that.differences,_that.tiles);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String asset,  List<String>? find,  bool mirror,  LevelKind kind,  LevelStory? story,  String? picture,  DifferencePictures? differences,  Map<String, String>? tiles)  $default,) {final _that = this;
switch (_that) {
case _LevelEntry():
return $default(_that.id,_that.title,_that.asset,_that.find,_that.mirror,_that.kind,_that.story,_that.picture,_that.differences,_that.tiles);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String asset,  List<String>? find,  bool mirror,  LevelKind kind,  LevelStory? story,  String? picture,  DifferencePictures? differences,  Map<String, String>? tiles)?  $default,) {final _that = this;
switch (_that) {
case _LevelEntry() when $default != null:
return $default(_that.id,_that.title,_that.asset,_that.find,_that.mirror,_that.kind,_that.story,_that.picture,_that.differences,_that.tiles);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LevelEntry implements LevelEntry {
  const _LevelEntry({required this.id, required this.title, required this.asset,  List<String>? find, this.mirror = false, this.kind = LevelKind.search, this.story, this.picture, this.differences,  Map<String, String>? tiles}): _find = find,_tiles = tiles;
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
@override@JsonKey() final  LevelKind kind;
/// What this visit tells about the place; null for the story in the
/// level's file. With one, the file belongs to another level, of the
/// same place.
@override final  LevelStory? story;
/// A picture of its own, shown instead of the scene's: a puzzle does not
/// show again what was searched. Null for the scene's.
@override final  String? picture;
/// Set for [LevelKind.differences].
@override final  DifferencePictures? differences;
/// Set for [LevelKind.tiles]: what is on the tiles, by asset path, with
/// their names. Every such level has its own.
 final  Map<String, String>? _tiles;
/// Set for [LevelKind.tiles]: what is on the tiles, by asset path, with
/// their names. Every such level has its own.
@override Map<String, String>? get tiles {
  final value = _tiles;
  if (value == null) return null;
  if (_tiles is EqualUnmodifiableMapView) return _tiles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LevelEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.asset, asset) || other.asset == asset)&&const DeepCollectionEquality().equals(other.find, _find)&&(identical(other.mirror, mirror) || other.mirror == mirror)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.story, story) || other.story == story)&&(identical(other.picture, picture) || other.picture == picture)&&(identical(other.differences, differences) || other.differences == differences)&&const DeepCollectionEquality().equals(other.tiles, _tiles));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,asset,const DeepCollectionEquality().hash(_find),mirror,kind,story,picture,differences,const DeepCollectionEquality().hash(_tiles));
}

@override
String toString() {
    return 'LevelEntry(id: $id, title: $title, asset: $asset, find: $find, mirror: $mirror, kind: $kind, story: $story, picture: $picture, differences: $differences, tiles: $tiles)';
}


}

/// @nodoc
abstract mixin class _$LevelEntryCopyWith<$Res> implements $LevelEntryCopyWith<$Res> {
  factory _$LevelEntryCopyWith(_LevelEntry value, $Res Function(_LevelEntry) _then) = __$LevelEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String asset, List<String>? find, bool mirror, LevelKind kind, LevelStory? story, String? picture, DifferencePictures? differences, Map<String, String>? tiles
});


@override $LevelStoryCopyWith<$Res>? get story;@override $DifferencePicturesCopyWith<$Res>? get differences;

}
/// @nodoc
class __$LevelEntryCopyWithImpl<$Res>
    implements _$LevelEntryCopyWith<$Res> {
  __$LevelEntryCopyWithImpl(this._self, this._then);

  final _LevelEntry _self;
  final $Res Function(_LevelEntry) _then;

/// Create a copy of LevelEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? asset = null,Object? find = freezed,Object? mirror = null,Object? kind = null,Object? story = freezed,Object? picture = freezed,Object? differences = freezed,Object? tiles = freezed,}) {
  return _then(_LevelEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,asset: null == asset ? _self.asset : asset // ignore: cast_nullable_to_non_nullable
as String,find: freezed == find ? _self._find : find // ignore: cast_nullable_to_non_nullable
as List<String>?,mirror: null == mirror ? _self.mirror : mirror // ignore: cast_nullable_to_non_nullable
as bool,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as LevelKind,story: freezed == story ? _self.story : story // ignore: cast_nullable_to_non_nullable
as LevelStory?,picture: freezed == picture ? _self.picture : picture // ignore: cast_nullable_to_non_nullable
as String?,differences: freezed == differences ? _self.differences : differences // ignore: cast_nullable_to_non_nullable
as DifferencePictures?,tiles: freezed == tiles ? _self._tiles : tiles // ignore: cast_nullable_to_non_nullable
as Map<String, String>?,
  ));
}

/// Create a copy of LevelEntry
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
}/// Create a copy of LevelEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DifferencePicturesCopyWith<$Res>? get differences {
    if (_self.differences == null) {
    return null;
  }

  return $DifferencePicturesCopyWith<$Res>(_self.differences!, (value) {
    return _then(_self.copyWith(differences: value));
  });
}
}

// dart format on
