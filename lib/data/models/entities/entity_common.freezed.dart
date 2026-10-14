// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'entity_common.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EntityPage<T> {

 List<T> get items; int get page; int get perPage;/// Total matching items on the server (independent of paging).
 int get count;/// Totals that came with the count (scene duration / size, image
/// megapixels / size); empty for other entities.
 ListTotals get totals;
/// Create a copy of EntityPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EntityPageCopyWith<T, EntityPage<T>> get copyWith => _$EntityPageCopyWithImpl<T, EntityPage<T>>(this as EntityPage<T>, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EntityPage<T>;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EntityPage<T>&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.perPage, _this.perPage) || other.perPage == _this.perPage)&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.totals, _this.totals) || other.totals == _this.totals));
}


@override
int get hashCode {
  final _this = this as EntityPage<T>;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.page,_this.perPage,_this.count,_this.totals);
}

@override
String toString() {
  final _this = this as EntityPage<T>;
  return 'EntityPage<$T>(items: ${_this.items}, page: ${_this.page}, perPage: ${_this.perPage}, count: ${_this.count}, totals: ${_this.totals})';
}


}

/// @nodoc
abstract mixin class $EntityPageCopyWith<T,$Res>  {
  factory $EntityPageCopyWith(EntityPage<T> value, $Res Function(EntityPage<T>) _then) = _$EntityPageCopyWithImpl;
@useResult
$Res call({
 List<T> items, int page, int perPage, int count, ListTotals totals
});


$ListTotalsCopyWith<$Res> get totals;

}
/// @nodoc
class _$EntityPageCopyWithImpl<T,$Res>
    implements $EntityPageCopyWith<T, $Res> {
  _$EntityPageCopyWithImpl(this._self, this._then);

  final EntityPage<T> _self;
  final $Res Function(EntityPage<T>) _then;

/// Create a copy of EntityPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? page = null,Object? perPage = null,Object? count = null,Object? totals = null,}) {
  return _then(EntityPage(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<T>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,perPage: null == perPage ? _self.perPage : perPage // ignore: cast_nullable_to_non_nullable
as int,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as ListTotals,
  ));
}
/// Create a copy of EntityPage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ListTotalsCopyWith<$Res> get totals {
  
  return $ListTotalsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}
}


/// Adds pattern-matching-related methods to [EntityPage].
extension EntityPagePatterns<T> on EntityPage<T> {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EntityPage<T> value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EntityPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EntityPage<T> value)  $default,){
final _that = this;
switch (_that) {
case _EntityPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EntityPage<T> value)?  $default,){
final _that = this;
switch (_that) {
case _EntityPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<T> items,  int page,  int perPage,  int count,  ListTotals totals)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EntityPage() when $default != null:
return $default(_that.items,_that.page,_that.perPage,_that.count,_that.totals);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<T> items,  int page,  int perPage,  int count,  ListTotals totals)  $default,) {final _that = this;
switch (_that) {
case _EntityPage():
return $default(_that.items,_that.page,_that.perPage,_that.count,_that.totals);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<T> items,  int page,  int perPage,  int count,  ListTotals totals)?  $default,) {final _that = this;
switch (_that) {
case _EntityPage() when $default != null:
return $default(_that.items,_that.page,_that.perPage,_that.count,_that.totals);case _:
  return null;

}
}

}

/// @nodoc


class _EntityPage<T> extends EntityPage<T> {
  const _EntityPage({required  List<T> items, required this.page, required this.perPage, required this.count, this.totals = const ListTotals()}): _items = items,super._();
  

 final  List<T> _items;
@override List<T> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int page;
@override final  int perPage;
/// Total matching items on the server (independent of paging).
@override final  int count;
/// Totals that came with the count (scene duration / size, image
/// megapixels / size); empty for other entities.
@override@JsonKey() final  ListTotals totals;

/// Create a copy of EntityPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EntityPageCopyWith<T, _EntityPage<T>> get copyWith => __$EntityPageCopyWithImpl<T, _EntityPage<T>>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EntityPage<T>&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.page, page) || other.page == page)&&(identical(other.perPage, perPage) || other.perPage == perPage)&&(identical(other.count, count) || other.count == count)&&(identical(other.totals, totals) || other.totals == totals));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),page,perPage,count,totals);
}

@override
String toString() {
    return 'EntityPage<$T>(items: $items, page: $page, perPage: $perPage, count: $count, totals: $totals)';
}


}

/// @nodoc
abstract mixin class _$EntityPageCopyWith<T,$Res> implements $EntityPageCopyWith<T, $Res> {
  factory _$EntityPageCopyWith(_EntityPage<T> value, $Res Function(_EntityPage<T>) _then) = __$EntityPageCopyWithImpl;
@override @useResult
$Res call({
 List<T> items, int page, int perPage, int count, ListTotals totals
});


@override $ListTotalsCopyWith<$Res> get totals;

}
/// @nodoc
class __$EntityPageCopyWithImpl<T,$Res>
    implements _$EntityPageCopyWith<T, $Res> {
  __$EntityPageCopyWithImpl(this._self, this._then);

  final _EntityPage<T> _self;
  final $Res Function(_EntityPage<T>) _then;

/// Create a copy of EntityPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? page = null,Object? perPage = null,Object? count = null,Object? totals = null,}) {
  return _then(_EntityPage<T>(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<T>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,perPage: null == perPage ? _self.perPage : perPage // ignore: cast_nullable_to_non_nullable
as int,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as ListTotals,
  ));
}

/// Create a copy of EntityPage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ListTotalsCopyWith<$Res> get totals {
  
  return $ListTotalsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}
}

/// @nodoc
mixin _$ListTotals {

 int get count;/// Scenes only: summed duration in seconds.
 double? get durationSeconds;/// Scenes / images: summed file size in bytes.
 double? get sizeBytes;/// Images only: summed megapixels.
 double? get megapixels;
/// Create a copy of ListTotals
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListTotalsCopyWith<ListTotals> get copyWith => _$ListTotalsCopyWithImpl<ListTotals>(this as ListTotals, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ListTotals;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListTotals&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.durationSeconds, _this.durationSeconds) || other.durationSeconds == _this.durationSeconds)&&(identical(other.sizeBytes, _this.sizeBytes) || other.sizeBytes == _this.sizeBytes)&&(identical(other.megapixels, _this.megapixels) || other.megapixels == _this.megapixels));
}


@override
int get hashCode {
  final _this = this as ListTotals;
  return Object.hash(runtimeType,_this.count,_this.durationSeconds,_this.sizeBytes,_this.megapixels);
}

@override
String toString() {
  final _this = this as ListTotals;
  return 'ListTotals(count: ${_this.count}, durationSeconds: ${_this.durationSeconds}, sizeBytes: ${_this.sizeBytes}, megapixels: ${_this.megapixels})';
}


}

/// @nodoc
abstract mixin class $ListTotalsCopyWith<$Res>  {
  factory $ListTotalsCopyWith(ListTotals value, $Res Function(ListTotals) _then) = _$ListTotalsCopyWithImpl;
@useResult
$Res call({
 int count, double? durationSeconds, double? sizeBytes, double? megapixels
});




}
/// @nodoc
class _$ListTotalsCopyWithImpl<$Res>
    implements $ListTotalsCopyWith<$Res> {
  _$ListTotalsCopyWithImpl(this._self, this._then);

  final ListTotals _self;
  final $Res Function(ListTotals) _then;

/// Create a copy of ListTotals
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? count = null,Object? durationSeconds = freezed,Object? sizeBytes = freezed,Object? megapixels = freezed,}) {
  return _then(ListTotals(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,durationSeconds: freezed == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as double?,sizeBytes: freezed == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as double?,megapixels: freezed == megapixels ? _self.megapixels : megapixels // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [ListTotals].
extension ListTotalsPatterns on ListTotals {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListTotals value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListTotals() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListTotals value)  $default,){
final _that = this;
switch (_that) {
case _ListTotals():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListTotals value)?  $default,){
final _that = this;
switch (_that) {
case _ListTotals() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int count,  double? durationSeconds,  double? sizeBytes,  double? megapixels)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListTotals() when $default != null:
return $default(_that.count,_that.durationSeconds,_that.sizeBytes,_that.megapixels);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int count,  double? durationSeconds,  double? sizeBytes,  double? megapixels)  $default,) {final _that = this;
switch (_that) {
case _ListTotals():
return $default(_that.count,_that.durationSeconds,_that.sizeBytes,_that.megapixels);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int count,  double? durationSeconds,  double? sizeBytes,  double? megapixels)?  $default,) {final _that = this;
switch (_that) {
case _ListTotals() when $default != null:
return $default(_that.count,_that.durationSeconds,_that.sizeBytes,_that.megapixels);case _:
  return null;

}
}

}

/// @nodoc


class _ListTotals implements ListTotals {
  const _ListTotals({this.count = 0, this.durationSeconds, this.sizeBytes, this.megapixels});
  

@override@JsonKey() final  int count;
/// Scenes only: summed duration in seconds.
@override final  double? durationSeconds;
/// Scenes / images: summed file size in bytes.
@override final  double? sizeBytes;
/// Images only: summed megapixels.
@override final  double? megapixels;

/// Create a copy of ListTotals
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListTotalsCopyWith<_ListTotals> get copyWith => __$ListTotalsCopyWithImpl<_ListTotals>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListTotals&&(identical(other.count, count) || other.count == count)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.megapixels, megapixels) || other.megapixels == megapixels));
}


@override
int get hashCode {
    return Object.hash(runtimeType,count,durationSeconds,sizeBytes,megapixels);
}

@override
String toString() {
    return 'ListTotals(count: $count, durationSeconds: $durationSeconds, sizeBytes: $sizeBytes, megapixels: $megapixels)';
}


}

/// @nodoc
abstract mixin class _$ListTotalsCopyWith<$Res> implements $ListTotalsCopyWith<$Res> {
  factory _$ListTotalsCopyWith(_ListTotals value, $Res Function(_ListTotals) _then) = __$ListTotalsCopyWithImpl;
@override @useResult
$Res call({
 int count, double? durationSeconds, double? sizeBytes, double? megapixels
});




}
/// @nodoc
class __$ListTotalsCopyWithImpl<$Res>
    implements _$ListTotalsCopyWith<$Res> {
  __$ListTotalsCopyWithImpl(this._self, this._then);

  final _ListTotals _self;
  final $Res Function(_ListTotals) _then;

/// Create a copy of ListTotals
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? count = null,Object? durationSeconds = freezed,Object? sizeBytes = freezed,Object? megapixels = freezed,}) {
  return _then(_ListTotals(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,durationSeconds: freezed == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as double?,sizeBytes: freezed == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as double?,megapixels: freezed == megapixels ? _self.megapixels : megapixels // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

/// @nodoc
mixin _$PartialDate {

 String get raw;
/// Create a copy of PartialDate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PartialDateCopyWith<PartialDate> get copyWith => _$PartialDateCopyWithImpl<PartialDate>(this as PartialDate, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PartialDate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PartialDate&&(identical(other.raw, _this.raw) || other.raw == _this.raw));
}


@override
int get hashCode {
  final _this = this as PartialDate;
  return Object.hash(runtimeType,_this.raw);
}

@override
String toString() {
  final _this = this as PartialDate;
  return 'PartialDate(raw: ${_this.raw})';
}


}

/// @nodoc
abstract mixin class $PartialDateCopyWith<$Res>  {
  factory $PartialDateCopyWith(PartialDate value, $Res Function(PartialDate) _then) = _$PartialDateCopyWithImpl;
@useResult
$Res call({
 String raw
});




}
/// @nodoc
class _$PartialDateCopyWithImpl<$Res>
    implements $PartialDateCopyWith<$Res> {
  _$PartialDateCopyWithImpl(this._self, this._then);

  final PartialDate _self;
  final $Res Function(PartialDate) _then;

/// Create a copy of PartialDate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? raw = null,}) {
  return _then(PartialDate(
null == raw ? _self.raw : raw // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PartialDate].
extension PartialDatePatterns on PartialDate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PartialDate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PartialDate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PartialDate value)  $default,){
final _that = this;
switch (_that) {
case _PartialDate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PartialDate value)?  $default,){
final _that = this;
switch (_that) {
case _PartialDate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String raw)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PartialDate() when $default != null:
return $default(_that.raw);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String raw)  $default,) {final _that = this;
switch (_that) {
case _PartialDate():
return $default(_that.raw);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String raw)?  $default,) {final _that = this;
switch (_that) {
case _PartialDate() when $default != null:
return $default(_that.raw);case _:
  return null;

}
}

}

/// @nodoc


class _PartialDate extends PartialDate {
  const _PartialDate(this.raw): super._();
  

@override final  String raw;

/// Create a copy of PartialDate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PartialDateCopyWith<_PartialDate> get copyWith => __$PartialDateCopyWithImpl<_PartialDate>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PartialDate&&(identical(other.raw, raw) || other.raw == raw));
}


@override
int get hashCode {
    return Object.hash(runtimeType,raw);
}

@override
String toString() {
    return 'PartialDate(raw: $raw)';
}


}

/// @nodoc
abstract mixin class _$PartialDateCopyWith<$Res> implements $PartialDateCopyWith<$Res> {
  factory _$PartialDateCopyWith(_PartialDate value, $Res Function(_PartialDate) _then) = __$PartialDateCopyWithImpl;
@override @useResult
$Res call({
 String raw
});




}
/// @nodoc
class __$PartialDateCopyWithImpl<$Res>
    implements _$PartialDateCopyWith<$Res> {
  __$PartialDateCopyWithImpl(this._self, this._then);

  final _PartialDate _self;
  final $Res Function(_PartialDate) _then;

/// Create a copy of PartialDate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? raw = null,}) {
  return _then(_PartialDate(
null == raw ? _self.raw : raw // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$EntityRef {

 String get id; String get name; String? get imageUrl;
/// Create a copy of EntityRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EntityRefCopyWith<EntityRef> get copyWith => _$EntityRefCopyWithImpl<EntityRef>(this as EntityRef, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EntityRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EntityRef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl));
}


@override
int get hashCode {
  final _this = this as EntityRef;
  return Object.hash(runtimeType,_this.id,_this.name,_this.imageUrl);
}

@override
String toString() {
  final _this = this as EntityRef;
  return 'EntityRef(id: ${_this.id}, name: ${_this.name}, imageUrl: ${_this.imageUrl})';
}


}

/// @nodoc
abstract mixin class $EntityRefCopyWith<$Res>  {
  factory $EntityRefCopyWith(EntityRef value, $Res Function(EntityRef) _then) = _$EntityRefCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? imageUrl
});




}
/// @nodoc
class _$EntityRefCopyWithImpl<$Res>
    implements $EntityRefCopyWith<$Res> {
  _$EntityRefCopyWithImpl(this._self, this._then);

  final EntityRef _self;
  final $Res Function(EntityRef) _then;

/// Create a copy of EntityRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? imageUrl = freezed,}) {
  return _then(EntityRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [EntityRef].
extension EntityRefPatterns on EntityRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EntityRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EntityRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EntityRef value)  $default,){
final _that = this;
switch (_that) {
case _EntityRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EntityRef value)?  $default,){
final _that = this;
switch (_that) {
case _EntityRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EntityRef() when $default != null:
return $default(_that.id,_that.name,_that.imageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _EntityRef():
return $default(_that.id,_that.name,_that.imageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _EntityRef() when $default != null:
return $default(_that.id,_that.name,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc


class _EntityRef implements EntityRef {
  const _EntityRef({required this.id, required this.name, this.imageUrl});
  

@override final  String id;
@override final  String name;
@override final  String? imageUrl;

/// Create a copy of EntityRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EntityRefCopyWith<_EntityRef> get copyWith => __$EntityRefCopyWithImpl<_EntityRef>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EntityRef&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,imageUrl);
}

@override
String toString() {
    return 'EntityRef(id: $id, name: $name, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$EntityRefCopyWith<$Res> implements $EntityRefCopyWith<$Res> {
  factory _$EntityRefCopyWith(_EntityRef value, $Res Function(_EntityRef) _then) = __$EntityRefCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? imageUrl
});




}
/// @nodoc
class __$EntityRefCopyWithImpl<$Res>
    implements _$EntityRefCopyWith<$Res> {
  __$EntityRefCopyWithImpl(this._self, this._then);

  final _EntityRef _self;
  final $Res Function(_EntityRef) _then;

/// Create a copy of EntityRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? imageUrl = freezed,}) {
  return _then(_EntityRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$PerformerRef {

 String get id; String get name; String? get disambiguation;/// Server enum name (`FEMALE`, `MALE`, `TRANSGENDER_FEMALE`, ...).
 String? get gender; bool get favorite; String? get imageUrl;
/// Create a copy of PerformerRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PerformerRefCopyWith<PerformerRef> get copyWith => _$PerformerRefCopyWithImpl<PerformerRef>(this as PerformerRef, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PerformerRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PerformerRef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.disambiguation, _this.disambiguation) || other.disambiguation == _this.disambiguation)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.favorite, _this.favorite) || other.favorite == _this.favorite)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl));
}


@override
int get hashCode {
  final _this = this as PerformerRef;
  return Object.hash(runtimeType,_this.id,_this.name,_this.disambiguation,_this.gender,_this.favorite,_this.imageUrl);
}

@override
String toString() {
  final _this = this as PerformerRef;
  return 'PerformerRef(id: ${_this.id}, name: ${_this.name}, disambiguation: ${_this.disambiguation}, gender: ${_this.gender}, favorite: ${_this.favorite}, imageUrl: ${_this.imageUrl})';
}


}

/// @nodoc
abstract mixin class $PerformerRefCopyWith<$Res>  {
  factory $PerformerRefCopyWith(PerformerRef value, $Res Function(PerformerRef) _then) = _$PerformerRefCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? disambiguation, String? gender, bool favorite, String? imageUrl
});




}
/// @nodoc
class _$PerformerRefCopyWithImpl<$Res>
    implements $PerformerRefCopyWith<$Res> {
  _$PerformerRefCopyWithImpl(this._self, this._then);

  final PerformerRef _self;
  final $Res Function(PerformerRef) _then;

/// Create a copy of PerformerRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? disambiguation = freezed,Object? gender = freezed,Object? favorite = null,Object? imageUrl = freezed,}) {
  return _then(PerformerRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,disambiguation: freezed == disambiguation ? _self.disambiguation : disambiguation // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PerformerRef].
extension PerformerRefPatterns on PerformerRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PerformerRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PerformerRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PerformerRef value)  $default,){
final _that = this;
switch (_that) {
case _PerformerRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PerformerRef value)?  $default,){
final _that = this;
switch (_that) {
case _PerformerRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? disambiguation,  String? gender,  bool favorite,  String? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PerformerRef() when $default != null:
return $default(_that.id,_that.name,_that.disambiguation,_that.gender,_that.favorite,_that.imageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? disambiguation,  String? gender,  bool favorite,  String? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _PerformerRef():
return $default(_that.id,_that.name,_that.disambiguation,_that.gender,_that.favorite,_that.imageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? disambiguation,  String? gender,  bool favorite,  String? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _PerformerRef() when $default != null:
return $default(_that.id,_that.name,_that.disambiguation,_that.gender,_that.favorite,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc


class _PerformerRef implements PerformerRef {
  const _PerformerRef({required this.id, required this.name, this.disambiguation, this.gender, this.favorite = false, this.imageUrl});
  

@override final  String id;
@override final  String name;
@override final  String? disambiguation;
/// Server enum name (`FEMALE`, `MALE`, `TRANSGENDER_FEMALE`, ...).
@override final  String? gender;
@override@JsonKey() final  bool favorite;
@override final  String? imageUrl;

/// Create a copy of PerformerRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PerformerRefCopyWith<_PerformerRef> get copyWith => __$PerformerRefCopyWithImpl<_PerformerRef>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PerformerRef&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.disambiguation, disambiguation) || other.disambiguation == disambiguation)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.favorite, favorite) || other.favorite == favorite)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,disambiguation,gender,favorite,imageUrl);
}

@override
String toString() {
    return 'PerformerRef(id: $id, name: $name, disambiguation: $disambiguation, gender: $gender, favorite: $favorite, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$PerformerRefCopyWith<$Res> implements $PerformerRefCopyWith<$Res> {
  factory _$PerformerRefCopyWith(_PerformerRef value, $Res Function(_PerformerRef) _then) = __$PerformerRefCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? disambiguation, String? gender, bool favorite, String? imageUrl
});




}
/// @nodoc
class __$PerformerRefCopyWithImpl<$Res>
    implements _$PerformerRefCopyWith<$Res> {
  __$PerformerRefCopyWithImpl(this._self, this._then);

  final _PerformerRef _self;
  final $Res Function(_PerformerRef) _then;

/// Create a copy of PerformerRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? disambiguation = freezed,Object? gender = freezed,Object? favorite = null,Object? imageUrl = freezed,}) {
  return _then(_PerformerRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,disambiguation: freezed == disambiguation ? _self.disambiguation : disambiguation // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,favorite: null == favorite ? _self.favorite : favorite // ignore: cast_nullable_to_non_nullable
as bool,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$StashIdLink {

 String get endpoint; String get stashId; DateTime? get updatedAt;
/// Create a copy of StashIdLink
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StashIdLinkCopyWith<StashIdLink> get copyWith => _$StashIdLinkCopyWithImpl<StashIdLink>(this as StashIdLink, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StashIdLink;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StashIdLink&&(identical(other.endpoint, _this.endpoint) || other.endpoint == _this.endpoint)&&(identical(other.stashId, _this.stashId) || other.stashId == _this.stashId)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}


@override
int get hashCode {
  final _this = this as StashIdLink;
  return Object.hash(runtimeType,_this.endpoint,_this.stashId,_this.updatedAt);
}

@override
String toString() {
  final _this = this as StashIdLink;
  return 'StashIdLink(endpoint: ${_this.endpoint}, stashId: ${_this.stashId}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $StashIdLinkCopyWith<$Res>  {
  factory $StashIdLinkCopyWith(StashIdLink value, $Res Function(StashIdLink) _then) = _$StashIdLinkCopyWithImpl;
@useResult
$Res call({
 String endpoint, String stashId, DateTime? updatedAt
});




}
/// @nodoc
class _$StashIdLinkCopyWithImpl<$Res>
    implements $StashIdLinkCopyWith<$Res> {
  _$StashIdLinkCopyWithImpl(this._self, this._then);

  final StashIdLink _self;
  final $Res Function(StashIdLink) _then;

/// Create a copy of StashIdLink
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? endpoint = null,Object? stashId = null,Object? updatedAt = freezed,}) {
  return _then(StashIdLink(
endpoint: null == endpoint ? _self.endpoint : endpoint // ignore: cast_nullable_to_non_nullable
as String,stashId: null == stashId ? _self.stashId : stashId // ignore: cast_nullable_to_non_nullable
as String,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [StashIdLink].
extension StashIdLinkPatterns on StashIdLink {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StashIdLink value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StashIdLink() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StashIdLink value)  $default,){
final _that = this;
switch (_that) {
case _StashIdLink():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StashIdLink value)?  $default,){
final _that = this;
switch (_that) {
case _StashIdLink() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String endpoint,  String stashId,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StashIdLink() when $default != null:
return $default(_that.endpoint,_that.stashId,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String endpoint,  String stashId,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _StashIdLink():
return $default(_that.endpoint,_that.stashId,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String endpoint,  String stashId,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _StashIdLink() when $default != null:
return $default(_that.endpoint,_that.stashId,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _StashIdLink implements StashIdLink {
  const _StashIdLink({required this.endpoint, required this.stashId, this.updatedAt});
  

@override final  String endpoint;
@override final  String stashId;
@override final  DateTime? updatedAt;

/// Create a copy of StashIdLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StashIdLinkCopyWith<_StashIdLink> get copyWith => __$StashIdLinkCopyWithImpl<_StashIdLink>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StashIdLink&&(identical(other.endpoint, endpoint) || other.endpoint == endpoint)&&(identical(other.stashId, stashId) || other.stashId == stashId)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,endpoint,stashId,updatedAt);
}

@override
String toString() {
    return 'StashIdLink(endpoint: $endpoint, stashId: $stashId, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$StashIdLinkCopyWith<$Res> implements $StashIdLinkCopyWith<$Res> {
  factory _$StashIdLinkCopyWith(_StashIdLink value, $Res Function(_StashIdLink) _then) = __$StashIdLinkCopyWithImpl;
@override @useResult
$Res call({
 String endpoint, String stashId, DateTime? updatedAt
});




}
/// @nodoc
class __$StashIdLinkCopyWithImpl<$Res>
    implements _$StashIdLinkCopyWith<$Res> {
  __$StashIdLinkCopyWithImpl(this._self, this._then);

  final _StashIdLink _self;
  final $Res Function(_StashIdLink) _then;

/// Create a copy of StashIdLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? endpoint = null,Object? stashId = null,Object? updatedAt = freezed,}) {
  return _then(_StashIdLink(
endpoint: null == endpoint ? _self.endpoint : endpoint // ignore: cast_nullable_to_non_nullable
as String,stashId: null == stashId ? _self.stashId : stashId // ignore: cast_nullable_to_non_nullable
as String,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$MediaFileInfo {

 String get id; VisualFileKind get kind; String get basename; String? get path; String? get format; int get width; int get height;/// Videos only.
 double? get durationSeconds; String? get videoCodec; String? get audioCodec; double? get frameRate; int? get bitRate; int? get sizeBytes; DateTime? get modTime;/// Fingerprint type (`oshash`, `md5`, `phash`) -> value.
 Map<String, String> get fingerprints; String? get parentFolderPath;
/// Create a copy of MediaFileInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaFileInfoCopyWith<MediaFileInfo> get copyWith => _$MediaFileInfoCopyWithImpl<MediaFileInfo>(this as MediaFileInfo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MediaFileInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaFileInfo&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.basename, _this.basename) || other.basename == _this.basename)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.durationSeconds, _this.durationSeconds) || other.durationSeconds == _this.durationSeconds)&&(identical(other.videoCodec, _this.videoCodec) || other.videoCodec == _this.videoCodec)&&(identical(other.audioCodec, _this.audioCodec) || other.audioCodec == _this.audioCodec)&&(identical(other.frameRate, _this.frameRate) || other.frameRate == _this.frameRate)&&(identical(other.bitRate, _this.bitRate) || other.bitRate == _this.bitRate)&&(identical(other.sizeBytes, _this.sizeBytes) || other.sizeBytes == _this.sizeBytes)&&(identical(other.modTime, _this.modTime) || other.modTime == _this.modTime)&&const DeepCollectionEquality().equals(other.fingerprints, _this.fingerprints)&&(identical(other.parentFolderPath, _this.parentFolderPath) || other.parentFolderPath == _this.parentFolderPath));
}


@override
int get hashCode {
  final _this = this as MediaFileInfo;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.basename,_this.path,_this.format,_this.width,_this.height,_this.durationSeconds,_this.videoCodec,_this.audioCodec,_this.frameRate,_this.bitRate,_this.sizeBytes,_this.modTime,const DeepCollectionEquality().hash(_this.fingerprints),_this.parentFolderPath);
}

@override
String toString() {
  final _this = this as MediaFileInfo;
  return 'MediaFileInfo(id: ${_this.id}, kind: ${_this.kind}, basename: ${_this.basename}, path: ${_this.path}, format: ${_this.format}, width: ${_this.width}, height: ${_this.height}, durationSeconds: ${_this.durationSeconds}, videoCodec: ${_this.videoCodec}, audioCodec: ${_this.audioCodec}, frameRate: ${_this.frameRate}, bitRate: ${_this.bitRate}, sizeBytes: ${_this.sizeBytes}, modTime: ${_this.modTime}, fingerprints: ${_this.fingerprints}, parentFolderPath: ${_this.parentFolderPath})';
}


}

/// @nodoc
abstract mixin class $MediaFileInfoCopyWith<$Res>  {
  factory $MediaFileInfoCopyWith(MediaFileInfo value, $Res Function(MediaFileInfo) _then) = _$MediaFileInfoCopyWithImpl;
@useResult
$Res call({
 String id, VisualFileKind kind, String basename, String? path, String? format, int width, int height, double? durationSeconds, String? videoCodec, String? audioCodec, double? frameRate, int? bitRate, int? sizeBytes, DateTime? modTime, Map<String, String> fingerprints, String? parentFolderPath
});




}
/// @nodoc
class _$MediaFileInfoCopyWithImpl<$Res>
    implements $MediaFileInfoCopyWith<$Res> {
  _$MediaFileInfoCopyWithImpl(this._self, this._then);

  final MediaFileInfo _self;
  final $Res Function(MediaFileInfo) _then;

/// Create a copy of MediaFileInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? basename = null,Object? path = freezed,Object? format = freezed,Object? width = null,Object? height = null,Object? durationSeconds = freezed,Object? videoCodec = freezed,Object? audioCodec = freezed,Object? frameRate = freezed,Object? bitRate = freezed,Object? sizeBytes = freezed,Object? modTime = freezed,Object? fingerprints = null,Object? parentFolderPath = freezed,}) {
  return _then(MediaFileInfo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as VisualFileKind,basename: null == basename ? _self.basename : basename // ignore: cast_nullable_to_non_nullable
as String,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,format: freezed == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String?,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,durationSeconds: freezed == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as double?,videoCodec: freezed == videoCodec ? _self.videoCodec : videoCodec // ignore: cast_nullable_to_non_nullable
as String?,audioCodec: freezed == audioCodec ? _self.audioCodec : audioCodec // ignore: cast_nullable_to_non_nullable
as String?,frameRate: freezed == frameRate ? _self.frameRate : frameRate // ignore: cast_nullable_to_non_nullable
as double?,bitRate: freezed == bitRate ? _self.bitRate : bitRate // ignore: cast_nullable_to_non_nullable
as int?,sizeBytes: freezed == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int?,modTime: freezed == modTime ? _self.modTime : modTime // ignore: cast_nullable_to_non_nullable
as DateTime?,fingerprints: null == fingerprints ? _self.fingerprints : fingerprints // ignore: cast_nullable_to_non_nullable
as Map<String, String>,parentFolderPath: freezed == parentFolderPath ? _self.parentFolderPath : parentFolderPath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MediaFileInfo].
extension MediaFileInfoPatterns on MediaFileInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MediaFileInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MediaFileInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MediaFileInfo value)  $default,){
final _that = this;
switch (_that) {
case _MediaFileInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MediaFileInfo value)?  $default,){
final _that = this;
switch (_that) {
case _MediaFileInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  VisualFileKind kind,  String basename,  String? path,  String? format,  int width,  int height,  double? durationSeconds,  String? videoCodec,  String? audioCodec,  double? frameRate,  int? bitRate,  int? sizeBytes,  DateTime? modTime,  Map<String, String> fingerprints,  String? parentFolderPath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MediaFileInfo() when $default != null:
return $default(_that.id,_that.kind,_that.basename,_that.path,_that.format,_that.width,_that.height,_that.durationSeconds,_that.videoCodec,_that.audioCodec,_that.frameRate,_that.bitRate,_that.sizeBytes,_that.modTime,_that.fingerprints,_that.parentFolderPath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  VisualFileKind kind,  String basename,  String? path,  String? format,  int width,  int height,  double? durationSeconds,  String? videoCodec,  String? audioCodec,  double? frameRate,  int? bitRate,  int? sizeBytes,  DateTime? modTime,  Map<String, String> fingerprints,  String? parentFolderPath)  $default,) {final _that = this;
switch (_that) {
case _MediaFileInfo():
return $default(_that.id,_that.kind,_that.basename,_that.path,_that.format,_that.width,_that.height,_that.durationSeconds,_that.videoCodec,_that.audioCodec,_that.frameRate,_that.bitRate,_that.sizeBytes,_that.modTime,_that.fingerprints,_that.parentFolderPath);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  VisualFileKind kind,  String basename,  String? path,  String? format,  int width,  int height,  double? durationSeconds,  String? videoCodec,  String? audioCodec,  double? frameRate,  int? bitRate,  int? sizeBytes,  DateTime? modTime,  Map<String, String> fingerprints,  String? parentFolderPath)?  $default,) {final _that = this;
switch (_that) {
case _MediaFileInfo() when $default != null:
return $default(_that.id,_that.kind,_that.basename,_that.path,_that.format,_that.width,_that.height,_that.durationSeconds,_that.videoCodec,_that.audioCodec,_that.frameRate,_that.bitRate,_that.sizeBytes,_that.modTime,_that.fingerprints,_that.parentFolderPath);case _:
  return null;

}
}

}

/// @nodoc


class _MediaFileInfo implements MediaFileInfo {
  const _MediaFileInfo({required this.id, required this.kind, required this.basename, this.path, this.format, this.width = 0, this.height = 0, this.durationSeconds, this.videoCodec, this.audioCodec, this.frameRate, this.bitRate, this.sizeBytes, this.modTime,  Map<String, String> fingerprints = const <String, String>{}, this.parentFolderPath}): _fingerprints = fingerprints;
  

@override final  String id;
@override final  VisualFileKind kind;
@override final  String basename;
@override final  String? path;
@override final  String? format;
@override@JsonKey() final  int width;
@override@JsonKey() final  int height;
/// Videos only.
@override final  double? durationSeconds;
@override final  String? videoCodec;
@override final  String? audioCodec;
@override final  double? frameRate;
@override final  int? bitRate;
@override final  int? sizeBytes;
@override final  DateTime? modTime;
/// Fingerprint type (`oshash`, `md5`, `phash`) -> value.
 final  Map<String, String> _fingerprints;
/// Fingerprint type (`oshash`, `md5`, `phash`) -> value.
@override@JsonKey() Map<String, String> get fingerprints {
  if (_fingerprints is EqualUnmodifiableMapView) return _fingerprints;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_fingerprints);
}

@override final  String? parentFolderPath;

/// Create a copy of MediaFileInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MediaFileInfoCopyWith<_MediaFileInfo> get copyWith => __$MediaFileInfoCopyWithImpl<_MediaFileInfo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MediaFileInfo&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.basename, basename) || other.basename == basename)&&(identical(other.path, path) || other.path == path)&&(identical(other.format, format) || other.format == format)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.videoCodec, videoCodec) || other.videoCodec == videoCodec)&&(identical(other.audioCodec, audioCodec) || other.audioCodec == audioCodec)&&(identical(other.frameRate, frameRate) || other.frameRate == frameRate)&&(identical(other.bitRate, bitRate) || other.bitRate == bitRate)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.modTime, modTime) || other.modTime == modTime)&&const DeepCollectionEquality().equals(other.fingerprints, _fingerprints)&&(identical(other.parentFolderPath, parentFolderPath) || other.parentFolderPath == parentFolderPath));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,basename,path,format,width,height,durationSeconds,videoCodec,audioCodec,frameRate,bitRate,sizeBytes,modTime,const DeepCollectionEquality().hash(_fingerprints),parentFolderPath);
}

@override
String toString() {
    return 'MediaFileInfo(id: $id, kind: $kind, basename: $basename, path: $path, format: $format, width: $width, height: $height, durationSeconds: $durationSeconds, videoCodec: $videoCodec, audioCodec: $audioCodec, frameRate: $frameRate, bitRate: $bitRate, sizeBytes: $sizeBytes, modTime: $modTime, fingerprints: $fingerprints, parentFolderPath: $parentFolderPath)';
}


}

/// @nodoc
abstract mixin class _$MediaFileInfoCopyWith<$Res> implements $MediaFileInfoCopyWith<$Res> {
  factory _$MediaFileInfoCopyWith(_MediaFileInfo value, $Res Function(_MediaFileInfo) _then) = __$MediaFileInfoCopyWithImpl;
@override @useResult
$Res call({
 String id, VisualFileKind kind, String basename, String? path, String? format, int width, int height, double? durationSeconds, String? videoCodec, String? audioCodec, double? frameRate, int? bitRate, int? sizeBytes, DateTime? modTime, Map<String, String> fingerprints, String? parentFolderPath
});




}
/// @nodoc
class __$MediaFileInfoCopyWithImpl<$Res>
    implements _$MediaFileInfoCopyWith<$Res> {
  __$MediaFileInfoCopyWithImpl(this._self, this._then);

  final _MediaFileInfo _self;
  final $Res Function(_MediaFileInfo) _then;

/// Create a copy of MediaFileInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? basename = null,Object? path = freezed,Object? format = freezed,Object? width = null,Object? height = null,Object? durationSeconds = freezed,Object? videoCodec = freezed,Object? audioCodec = freezed,Object? frameRate = freezed,Object? bitRate = freezed,Object? sizeBytes = freezed,Object? modTime = freezed,Object? fingerprints = null,Object? parentFolderPath = freezed,}) {
  return _then(_MediaFileInfo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as VisualFileKind,basename: null == basename ? _self.basename : basename // ignore: cast_nullable_to_non_nullable
as String,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,format: freezed == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String?,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,durationSeconds: freezed == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as double?,videoCodec: freezed == videoCodec ? _self.videoCodec : videoCodec // ignore: cast_nullable_to_non_nullable
as String?,audioCodec: freezed == audioCodec ? _self.audioCodec : audioCodec // ignore: cast_nullable_to_non_nullable
as String?,frameRate: freezed == frameRate ? _self.frameRate : frameRate // ignore: cast_nullable_to_non_nullable
as double?,bitRate: freezed == bitRate ? _self.bitRate : bitRate // ignore: cast_nullable_to_non_nullable
as int?,sizeBytes: freezed == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int?,modTime: freezed == modTime ? _self.modTime : modTime // ignore: cast_nullable_to_non_nullable
as DateTime?,fingerprints: null == fingerprints ? _self._fingerprints : fingerprints // ignore: cast_nullable_to_non_nullable
as Map<String, String>,parentFolderPath: freezed == parentFolderPath ? _self.parentFolderPath : parentFolderPath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$GalleryFileInfo {

 String get id; String get basename; String? get path; int? get sizeBytes; DateTime? get modTime; Map<String, String> get fingerprints; String? get parentFolderPath;
/// Create a copy of GalleryFileInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GalleryFileInfoCopyWith<GalleryFileInfo> get copyWith => _$GalleryFileInfoCopyWithImpl<GalleryFileInfo>(this as GalleryFileInfo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GalleryFileInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GalleryFileInfo&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.basename, _this.basename) || other.basename == _this.basename)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.sizeBytes, _this.sizeBytes) || other.sizeBytes == _this.sizeBytes)&&(identical(other.modTime, _this.modTime) || other.modTime == _this.modTime)&&const DeepCollectionEquality().equals(other.fingerprints, _this.fingerprints)&&(identical(other.parentFolderPath, _this.parentFolderPath) || other.parentFolderPath == _this.parentFolderPath));
}


@override
int get hashCode {
  final _this = this as GalleryFileInfo;
  return Object.hash(runtimeType,_this.id,_this.basename,_this.path,_this.sizeBytes,_this.modTime,const DeepCollectionEquality().hash(_this.fingerprints),_this.parentFolderPath);
}

@override
String toString() {
  final _this = this as GalleryFileInfo;
  return 'GalleryFileInfo(id: ${_this.id}, basename: ${_this.basename}, path: ${_this.path}, sizeBytes: ${_this.sizeBytes}, modTime: ${_this.modTime}, fingerprints: ${_this.fingerprints}, parentFolderPath: ${_this.parentFolderPath})';
}


}

/// @nodoc
abstract mixin class $GalleryFileInfoCopyWith<$Res>  {
  factory $GalleryFileInfoCopyWith(GalleryFileInfo value, $Res Function(GalleryFileInfo) _then) = _$GalleryFileInfoCopyWithImpl;
@useResult
$Res call({
 String id, String basename, String? path, int? sizeBytes, DateTime? modTime, Map<String, String> fingerprints, String? parentFolderPath
});




}
/// @nodoc
class _$GalleryFileInfoCopyWithImpl<$Res>
    implements $GalleryFileInfoCopyWith<$Res> {
  _$GalleryFileInfoCopyWithImpl(this._self, this._then);

  final GalleryFileInfo _self;
  final $Res Function(GalleryFileInfo) _then;

/// Create a copy of GalleryFileInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? basename = null,Object? path = freezed,Object? sizeBytes = freezed,Object? modTime = freezed,Object? fingerprints = null,Object? parentFolderPath = freezed,}) {
  return _then(GalleryFileInfo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,basename: null == basename ? _self.basename : basename // ignore: cast_nullable_to_non_nullable
as String,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,sizeBytes: freezed == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int?,modTime: freezed == modTime ? _self.modTime : modTime // ignore: cast_nullable_to_non_nullable
as DateTime?,fingerprints: null == fingerprints ? _self.fingerprints : fingerprints // ignore: cast_nullable_to_non_nullable
as Map<String, String>,parentFolderPath: freezed == parentFolderPath ? _self.parentFolderPath : parentFolderPath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GalleryFileInfo].
extension GalleryFileInfoPatterns on GalleryFileInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GalleryFileInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GalleryFileInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GalleryFileInfo value)  $default,){
final _that = this;
switch (_that) {
case _GalleryFileInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GalleryFileInfo value)?  $default,){
final _that = this;
switch (_that) {
case _GalleryFileInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String basename,  String? path,  int? sizeBytes,  DateTime? modTime,  Map<String, String> fingerprints,  String? parentFolderPath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GalleryFileInfo() when $default != null:
return $default(_that.id,_that.basename,_that.path,_that.sizeBytes,_that.modTime,_that.fingerprints,_that.parentFolderPath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String basename,  String? path,  int? sizeBytes,  DateTime? modTime,  Map<String, String> fingerprints,  String? parentFolderPath)  $default,) {final _that = this;
switch (_that) {
case _GalleryFileInfo():
return $default(_that.id,_that.basename,_that.path,_that.sizeBytes,_that.modTime,_that.fingerprints,_that.parentFolderPath);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String basename,  String? path,  int? sizeBytes,  DateTime? modTime,  Map<String, String> fingerprints,  String? parentFolderPath)?  $default,) {final _that = this;
switch (_that) {
case _GalleryFileInfo() when $default != null:
return $default(_that.id,_that.basename,_that.path,_that.sizeBytes,_that.modTime,_that.fingerprints,_that.parentFolderPath);case _:
  return null;

}
}

}

/// @nodoc


class _GalleryFileInfo implements GalleryFileInfo {
  const _GalleryFileInfo({required this.id, required this.basename, this.path, this.sizeBytes, this.modTime,  Map<String, String> fingerprints = const <String, String>{}, this.parentFolderPath}): _fingerprints = fingerprints;
  

@override final  String id;
@override final  String basename;
@override final  String? path;
@override final  int? sizeBytes;
@override final  DateTime? modTime;
 final  Map<String, String> _fingerprints;
@override@JsonKey() Map<String, String> get fingerprints {
  if (_fingerprints is EqualUnmodifiableMapView) return _fingerprints;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_fingerprints);
}

@override final  String? parentFolderPath;

/// Create a copy of GalleryFileInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GalleryFileInfoCopyWith<_GalleryFileInfo> get copyWith => __$GalleryFileInfoCopyWithImpl<_GalleryFileInfo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GalleryFileInfo&&(identical(other.id, id) || other.id == id)&&(identical(other.basename, basename) || other.basename == basename)&&(identical(other.path, path) || other.path == path)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.modTime, modTime) || other.modTime == modTime)&&const DeepCollectionEquality().equals(other.fingerprints, _fingerprints)&&(identical(other.parentFolderPath, parentFolderPath) || other.parentFolderPath == parentFolderPath));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,basename,path,sizeBytes,modTime,const DeepCollectionEquality().hash(_fingerprints),parentFolderPath);
}

@override
String toString() {
    return 'GalleryFileInfo(id: $id, basename: $basename, path: $path, sizeBytes: $sizeBytes, modTime: $modTime, fingerprints: $fingerprints, parentFolderPath: $parentFolderPath)';
}


}

/// @nodoc
abstract mixin class _$GalleryFileInfoCopyWith<$Res> implements $GalleryFileInfoCopyWith<$Res> {
  factory _$GalleryFileInfoCopyWith(_GalleryFileInfo value, $Res Function(_GalleryFileInfo) _then) = __$GalleryFileInfoCopyWithImpl;
@override @useResult
$Res call({
 String id, String basename, String? path, int? sizeBytes, DateTime? modTime, Map<String, String> fingerprints, String? parentFolderPath
});




}
/// @nodoc
class __$GalleryFileInfoCopyWithImpl<$Res>
    implements _$GalleryFileInfoCopyWith<$Res> {
  __$GalleryFileInfoCopyWithImpl(this._self, this._then);

  final _GalleryFileInfo _self;
  final $Res Function(_GalleryFileInfo) _then;

/// Create a copy of GalleryFileInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? basename = null,Object? path = freezed,Object? sizeBytes = freezed,Object? modTime = freezed,Object? fingerprints = null,Object? parentFolderPath = freezed,}) {
  return _then(_GalleryFileInfo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,basename: null == basename ? _self.basename : basename // ignore: cast_nullable_to_non_nullable
as String,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,sizeBytes: freezed == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int?,modTime: freezed == modTime ? _self.modTime : modTime // ignore: cast_nullable_to_non_nullable
as DateTime?,fingerprints: null == fingerprints ? _self._fingerprints : fingerprints // ignore: cast_nullable_to_non_nullable
as Map<String, String>,parentFolderPath: freezed == parentFolderPath ? _self.parentFolderPath : parentFolderPath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$GroupRelation {

 EntityRef get group; String? get description;
/// Create a copy of GroupRelation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupRelationCopyWith<GroupRelation> get copyWith => _$GroupRelationCopyWithImpl<GroupRelation>(this as GroupRelation, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GroupRelation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupRelation&&(identical(other.group, _this.group) || other.group == _this.group)&&(identical(other.description, _this.description) || other.description == _this.description));
}


@override
int get hashCode {
  final _this = this as GroupRelation;
  return Object.hash(runtimeType,_this.group,_this.description);
}

@override
String toString() {
  final _this = this as GroupRelation;
  return 'GroupRelation(group: ${_this.group}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $GroupRelationCopyWith<$Res>  {
  factory $GroupRelationCopyWith(GroupRelation value, $Res Function(GroupRelation) _then) = _$GroupRelationCopyWithImpl;
@useResult
$Res call({
 EntityRef group, String? description
});


$EntityRefCopyWith<$Res> get group;

}
/// @nodoc
class _$GroupRelationCopyWithImpl<$Res>
    implements $GroupRelationCopyWith<$Res> {
  _$GroupRelationCopyWithImpl(this._self, this._then);

  final GroupRelation _self;
  final $Res Function(GroupRelation) _then;

/// Create a copy of GroupRelation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? group = null,Object? description = freezed,}) {
  return _then(GroupRelation(
group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as EntityRef,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of GroupRelation
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntityRefCopyWith<$Res> get group {
  
  return $EntityRefCopyWith<$Res>(_self.group, (value) {
    return _then(_self.copyWith(group: value));
  });
}
}


/// Adds pattern-matching-related methods to [GroupRelation].
extension GroupRelationPatterns on GroupRelation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupRelation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupRelation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupRelation value)  $default,){
final _that = this;
switch (_that) {
case _GroupRelation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupRelation value)?  $default,){
final _that = this;
switch (_that) {
case _GroupRelation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( EntityRef group,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupRelation() when $default != null:
return $default(_that.group,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( EntityRef group,  String? description)  $default,) {final _that = this;
switch (_that) {
case _GroupRelation():
return $default(_that.group,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( EntityRef group,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _GroupRelation() when $default != null:
return $default(_that.group,_that.description);case _:
  return null;

}
}

}

/// @nodoc


class _GroupRelation implements GroupRelation {
  const _GroupRelation({required this.group, this.description});
  

@override final  EntityRef group;
@override final  String? description;

/// Create a copy of GroupRelation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupRelationCopyWith<_GroupRelation> get copyWith => __$GroupRelationCopyWithImpl<_GroupRelation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupRelation&&(identical(other.group, group) || other.group == group)&&(identical(other.description, description) || other.description == description));
}


@override
int get hashCode {
    return Object.hash(runtimeType,group,description);
}

@override
String toString() {
    return 'GroupRelation(group: $group, description: $description)';
}


}

/// @nodoc
abstract mixin class _$GroupRelationCopyWith<$Res> implements $GroupRelationCopyWith<$Res> {
  factory _$GroupRelationCopyWith(_GroupRelation value, $Res Function(_GroupRelation) _then) = __$GroupRelationCopyWithImpl;
@override @useResult
$Res call({
 EntityRef group, String? description
});


@override $EntityRefCopyWith<$Res> get group;

}
/// @nodoc
class __$GroupRelationCopyWithImpl<$Res>
    implements _$GroupRelationCopyWith<$Res> {
  __$GroupRelationCopyWithImpl(this._self, this._then);

  final _GroupRelation _self;
  final $Res Function(_GroupRelation) _then;

/// Create a copy of GroupRelation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? group = null,Object? description = freezed,}) {
  return _then(_GroupRelation(
group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as EntityRef,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of GroupRelation
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntityRefCopyWith<$Res> get group {
  
  return $EntityRefCopyWith<$Res>(_self.group, (value) {
    return _then(_self.copyWith(group: value));
  });
}
}

// dart format on
