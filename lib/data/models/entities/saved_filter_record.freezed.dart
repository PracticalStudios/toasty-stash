// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'saved_filter_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SavedFindFilterRecord {

 String? get q; int? get page; int? get perPage; String? get sort;/// `ASC` / `DESC`.
 String? get direction;
/// Create a copy of SavedFindFilterRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedFindFilterRecordCopyWith<SavedFindFilterRecord> get copyWith => _$SavedFindFilterRecordCopyWithImpl<SavedFindFilterRecord>(this as SavedFindFilterRecord, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SavedFindFilterRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedFindFilterRecord&&(identical(other.q, _this.q) || other.q == _this.q)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.perPage, _this.perPage) || other.perPage == _this.perPage)&&(identical(other.sort, _this.sort) || other.sort == _this.sort)&&(identical(other.direction, _this.direction) || other.direction == _this.direction));
}


@override
int get hashCode {
  final _this = this as SavedFindFilterRecord;
  return Object.hash(runtimeType,_this.q,_this.page,_this.perPage,_this.sort,_this.direction);
}

@override
String toString() {
  final _this = this as SavedFindFilterRecord;
  return 'SavedFindFilterRecord(q: ${_this.q}, page: ${_this.page}, perPage: ${_this.perPage}, sort: ${_this.sort}, direction: ${_this.direction})';
}


}

/// @nodoc
abstract mixin class $SavedFindFilterRecordCopyWith<$Res>  {
  factory $SavedFindFilterRecordCopyWith(SavedFindFilterRecord value, $Res Function(SavedFindFilterRecord) _then) = _$SavedFindFilterRecordCopyWithImpl;
@useResult
$Res call({
 String? q, int? page, int? perPage, String? sort, String? direction
});




}
/// @nodoc
class _$SavedFindFilterRecordCopyWithImpl<$Res>
    implements $SavedFindFilterRecordCopyWith<$Res> {
  _$SavedFindFilterRecordCopyWithImpl(this._self, this._then);

  final SavedFindFilterRecord _self;
  final $Res Function(SavedFindFilterRecord) _then;

/// Create a copy of SavedFindFilterRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? q = freezed,Object? page = freezed,Object? perPage = freezed,Object? sort = freezed,Object? direction = freezed,}) {
  return _then(SavedFindFilterRecord(
q: freezed == q ? _self.q : q // ignore: cast_nullable_to_non_nullable
as String?,page: freezed == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int?,perPage: freezed == perPage ? _self.perPage : perPage // ignore: cast_nullable_to_non_nullable
as int?,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as String?,direction: freezed == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SavedFindFilterRecord].
extension SavedFindFilterRecordPatterns on SavedFindFilterRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SavedFindFilterRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedFindFilterRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SavedFindFilterRecord value)  $default,){
final _that = this;
switch (_that) {
case _SavedFindFilterRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SavedFindFilterRecord value)?  $default,){
final _that = this;
switch (_that) {
case _SavedFindFilterRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? q,  int? page,  int? perPage,  String? sort,  String? direction)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SavedFindFilterRecord() when $default != null:
return $default(_that.q,_that.page,_that.perPage,_that.sort,_that.direction);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? q,  int? page,  int? perPage,  String? sort,  String? direction)  $default,) {final _that = this;
switch (_that) {
case _SavedFindFilterRecord():
return $default(_that.q,_that.page,_that.perPage,_that.sort,_that.direction);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? q,  int? page,  int? perPage,  String? sort,  String? direction)?  $default,) {final _that = this;
switch (_that) {
case _SavedFindFilterRecord() when $default != null:
return $default(_that.q,_that.page,_that.perPage,_that.sort,_that.direction);case _:
  return null;

}
}

}

/// @nodoc


class _SavedFindFilterRecord implements SavedFindFilterRecord {
  const _SavedFindFilterRecord({this.q, this.page, this.perPage, this.sort, this.direction});
  

@override final  String? q;
@override final  int? page;
@override final  int? perPage;
@override final  String? sort;
/// `ASC` / `DESC`.
@override final  String? direction;

/// Create a copy of SavedFindFilterRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedFindFilterRecordCopyWith<_SavedFindFilterRecord> get copyWith => __$SavedFindFilterRecordCopyWithImpl<_SavedFindFilterRecord>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedFindFilterRecord&&(identical(other.q, q) || other.q == q)&&(identical(other.page, page) || other.page == page)&&(identical(other.perPage, perPage) || other.perPage == perPage)&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.direction, direction) || other.direction == direction));
}


@override
int get hashCode {
    return Object.hash(runtimeType,q,page,perPage,sort,direction);
}

@override
String toString() {
    return 'SavedFindFilterRecord(q: $q, page: $page, perPage: $perPage, sort: $sort, direction: $direction)';
}


}

/// @nodoc
abstract mixin class _$SavedFindFilterRecordCopyWith<$Res> implements $SavedFindFilterRecordCopyWith<$Res> {
  factory _$SavedFindFilterRecordCopyWith(_SavedFindFilterRecord value, $Res Function(_SavedFindFilterRecord) _then) = __$SavedFindFilterRecordCopyWithImpl;
@override @useResult
$Res call({
 String? q, int? page, int? perPage, String? sort, String? direction
});




}
/// @nodoc
class __$SavedFindFilterRecordCopyWithImpl<$Res>
    implements _$SavedFindFilterRecordCopyWith<$Res> {
  __$SavedFindFilterRecordCopyWithImpl(this._self, this._then);

  final _SavedFindFilterRecord _self;
  final $Res Function(_SavedFindFilterRecord) _then;

/// Create a copy of SavedFindFilterRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? q = freezed,Object? page = freezed,Object? perPage = freezed,Object? sort = freezed,Object? direction = freezed,}) {
  return _then(_SavedFindFilterRecord(
q: freezed == q ? _self.q : q // ignore: cast_nullable_to_non_nullable
as String?,page: freezed == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int?,perPage: freezed == perPage ? _self.perPage : perPage // ignore: cast_nullable_to_non_nullable
as int?,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as String?,direction: freezed == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$SavedFilterRecord {

 String get id;/// Raw `FilterMode` (`SCENES`, `GROUPS`, `MOVIES`, ...).
 String get mode; String get name; SavedFindFilterRecord? get findFilter;/// `*FilterType` JSON exactly as stored.
 Map<String, dynamic>? get objectFilter; Map<String, dynamic>? get uiOptions;
/// Create a copy of SavedFilterRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedFilterRecordCopyWith<SavedFilterRecord> get copyWith => _$SavedFilterRecordCopyWithImpl<SavedFilterRecord>(this as SavedFilterRecord, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SavedFilterRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedFilterRecord&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.findFilter, _this.findFilter) || other.findFilter == _this.findFilter)&&const DeepCollectionEquality().equals(other.objectFilter, _this.objectFilter)&&const DeepCollectionEquality().equals(other.uiOptions, _this.uiOptions));
}


@override
int get hashCode {
  final _this = this as SavedFilterRecord;
  return Object.hash(runtimeType,_this.id,_this.mode,_this.name,_this.findFilter,const DeepCollectionEquality().hash(_this.objectFilter),const DeepCollectionEquality().hash(_this.uiOptions));
}

@override
String toString() {
  final _this = this as SavedFilterRecord;
  return 'SavedFilterRecord(id: ${_this.id}, mode: ${_this.mode}, name: ${_this.name}, findFilter: ${_this.findFilter}, objectFilter: ${_this.objectFilter}, uiOptions: ${_this.uiOptions})';
}


}

/// @nodoc
abstract mixin class $SavedFilterRecordCopyWith<$Res>  {
  factory $SavedFilterRecordCopyWith(SavedFilterRecord value, $Res Function(SavedFilterRecord) _then) = _$SavedFilterRecordCopyWithImpl;
@useResult
$Res call({
 String id, String mode, String name, SavedFindFilterRecord? findFilter, Map<String, dynamic>? objectFilter, Map<String, dynamic>? uiOptions
});


$SavedFindFilterRecordCopyWith<$Res>? get findFilter;

}
/// @nodoc
class _$SavedFilterRecordCopyWithImpl<$Res>
    implements $SavedFilterRecordCopyWith<$Res> {
  _$SavedFilterRecordCopyWithImpl(this._self, this._then);

  final SavedFilterRecord _self;
  final $Res Function(SavedFilterRecord) _then;

/// Create a copy of SavedFilterRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? mode = null,Object? name = null,Object? findFilter = freezed,Object? objectFilter = freezed,Object? uiOptions = freezed,}) {
  return _then(SavedFilterRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,findFilter: freezed == findFilter ? _self.findFilter : findFilter // ignore: cast_nullable_to_non_nullable
as SavedFindFilterRecord?,objectFilter: freezed == objectFilter ? _self.objectFilter : objectFilter // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,uiOptions: freezed == uiOptions ? _self.uiOptions : uiOptions // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}
/// Create a copy of SavedFilterRecord
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SavedFindFilterRecordCopyWith<$Res>? get findFilter {
    if (_self.findFilter == null) {
    return null;
  }

  return $SavedFindFilterRecordCopyWith<$Res>(_self.findFilter!, (value) {
    return _then(_self.copyWith(findFilter: value));
  });
}
}


/// Adds pattern-matching-related methods to [SavedFilterRecord].
extension SavedFilterRecordPatterns on SavedFilterRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SavedFilterRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedFilterRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SavedFilterRecord value)  $default,){
final _that = this;
switch (_that) {
case _SavedFilterRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SavedFilterRecord value)?  $default,){
final _that = this;
switch (_that) {
case _SavedFilterRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String mode,  String name,  SavedFindFilterRecord? findFilter,  Map<String, dynamic>? objectFilter,  Map<String, dynamic>? uiOptions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SavedFilterRecord() when $default != null:
return $default(_that.id,_that.mode,_that.name,_that.findFilter,_that.objectFilter,_that.uiOptions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String mode,  String name,  SavedFindFilterRecord? findFilter,  Map<String, dynamic>? objectFilter,  Map<String, dynamic>? uiOptions)  $default,) {final _that = this;
switch (_that) {
case _SavedFilterRecord():
return $default(_that.id,_that.mode,_that.name,_that.findFilter,_that.objectFilter,_that.uiOptions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String mode,  String name,  SavedFindFilterRecord? findFilter,  Map<String, dynamic>? objectFilter,  Map<String, dynamic>? uiOptions)?  $default,) {final _that = this;
switch (_that) {
case _SavedFilterRecord() when $default != null:
return $default(_that.id,_that.mode,_that.name,_that.findFilter,_that.objectFilter,_that.uiOptions);case _:
  return null;

}
}

}

/// @nodoc


class _SavedFilterRecord extends SavedFilterRecord {
  const _SavedFilterRecord({required this.id, required this.mode, required this.name, this.findFilter,  Map<String, dynamic>? objectFilter,  Map<String, dynamic>? uiOptions}): _objectFilter = objectFilter,_uiOptions = uiOptions,super._();
  

@override final  String id;
/// Raw `FilterMode` (`SCENES`, `GROUPS`, `MOVIES`, ...).
@override final  String mode;
@override final  String name;
@override final  SavedFindFilterRecord? findFilter;
/// `*FilterType` JSON exactly as stored.
 final  Map<String, dynamic>? _objectFilter;
/// `*FilterType` JSON exactly as stored.
@override Map<String, dynamic>? get objectFilter {
  final value = _objectFilter;
  if (value == null) return null;
  if (_objectFilter is EqualUnmodifiableMapView) return _objectFilter;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  Map<String, dynamic>? _uiOptions;
@override Map<String, dynamic>? get uiOptions {
  final value = _uiOptions;
  if (value == null) return null;
  if (_uiOptions is EqualUnmodifiableMapView) return _uiOptions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of SavedFilterRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedFilterRecordCopyWith<_SavedFilterRecord> get copyWith => __$SavedFilterRecordCopyWithImpl<_SavedFilterRecord>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedFilterRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.name, name) || other.name == name)&&(identical(other.findFilter, findFilter) || other.findFilter == findFilter)&&const DeepCollectionEquality().equals(other.objectFilter, _objectFilter)&&const DeepCollectionEquality().equals(other.uiOptions, _uiOptions));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,mode,name,findFilter,const DeepCollectionEquality().hash(_objectFilter),const DeepCollectionEquality().hash(_uiOptions));
}

@override
String toString() {
    return 'SavedFilterRecord(id: $id, mode: $mode, name: $name, findFilter: $findFilter, objectFilter: $objectFilter, uiOptions: $uiOptions)';
}


}

/// @nodoc
abstract mixin class _$SavedFilterRecordCopyWith<$Res> implements $SavedFilterRecordCopyWith<$Res> {
  factory _$SavedFilterRecordCopyWith(_SavedFilterRecord value, $Res Function(_SavedFilterRecord) _then) = __$SavedFilterRecordCopyWithImpl;
@override @useResult
$Res call({
 String id, String mode, String name, SavedFindFilterRecord? findFilter, Map<String, dynamic>? objectFilter, Map<String, dynamic>? uiOptions
});


@override $SavedFindFilterRecordCopyWith<$Res>? get findFilter;

}
/// @nodoc
class __$SavedFilterRecordCopyWithImpl<$Res>
    implements _$SavedFilterRecordCopyWith<$Res> {
  __$SavedFilterRecordCopyWithImpl(this._self, this._then);

  final _SavedFilterRecord _self;
  final $Res Function(_SavedFilterRecord) _then;

/// Create a copy of SavedFilterRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? mode = null,Object? name = null,Object? findFilter = freezed,Object? objectFilter = freezed,Object? uiOptions = freezed,}) {
  return _then(_SavedFilterRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,findFilter: freezed == findFilter ? _self.findFilter : findFilter // ignore: cast_nullable_to_non_nullable
as SavedFindFilterRecord?,objectFilter: freezed == objectFilter ? _self._objectFilter : objectFilter // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,uiOptions: freezed == uiOptions ? _self._uiOptions : uiOptions // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}

/// Create a copy of SavedFilterRecord
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SavedFindFilterRecordCopyWith<$Res>? get findFilter {
    if (_self.findFilter == null) {
    return null;
  }

  return $SavedFindFilterRecordCopyWith<$Res>(_self.findFilter!, (value) {
    return _then(_self.copyWith(findFilter: value));
  });
}
}

// dart format on
