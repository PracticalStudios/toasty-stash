// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'server_info.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ServerVersionInfo {

/// e.g. `v0.31.1`; null on dev builds of Stash.
 String? get version; String get hash; String get buildTime;
/// Create a copy of ServerVersionInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServerVersionInfoCopyWith<ServerVersionInfo> get copyWith => _$ServerVersionInfoCopyWithImpl<ServerVersionInfo>(this as ServerVersionInfo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServerVersionInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServerVersionInfo&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.hash, _this.hash) || other.hash == _this.hash)&&(identical(other.buildTime, _this.buildTime) || other.buildTime == _this.buildTime));
}


@override
int get hashCode {
  final _this = this as ServerVersionInfo;
  return Object.hash(runtimeType,_this.version,_this.hash,_this.buildTime);
}

@override
String toString() {
  final _this = this as ServerVersionInfo;
  return 'ServerVersionInfo(version: ${_this.version}, hash: ${_this.hash}, buildTime: ${_this.buildTime})';
}


}

/// @nodoc
abstract mixin class $ServerVersionInfoCopyWith<$Res>  {
  factory $ServerVersionInfoCopyWith(ServerVersionInfo value, $Res Function(ServerVersionInfo) _then) = _$ServerVersionInfoCopyWithImpl;
@useResult
$Res call({
 String? version, String hash, String buildTime
});




}
/// @nodoc
class _$ServerVersionInfoCopyWithImpl<$Res>
    implements $ServerVersionInfoCopyWith<$Res> {
  _$ServerVersionInfoCopyWithImpl(this._self, this._then);

  final ServerVersionInfo _self;
  final $Res Function(ServerVersionInfo) _then;

/// Create a copy of ServerVersionInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = freezed,Object? hash = null,Object? buildTime = null,}) {
  return _then(ServerVersionInfo(
version: freezed == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String?,hash: null == hash ? _self.hash : hash // ignore: cast_nullable_to_non_nullable
as String,buildTime: null == buildTime ? _self.buildTime : buildTime // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ServerVersionInfo].
extension ServerVersionInfoPatterns on ServerVersionInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServerVersionInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServerVersionInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServerVersionInfo value)  $default,){
final _that = this;
switch (_that) {
case _ServerVersionInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServerVersionInfo value)?  $default,){
final _that = this;
switch (_that) {
case _ServerVersionInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? version,  String hash,  String buildTime)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServerVersionInfo() when $default != null:
return $default(_that.version,_that.hash,_that.buildTime);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? version,  String hash,  String buildTime)  $default,) {final _that = this;
switch (_that) {
case _ServerVersionInfo():
return $default(_that.version,_that.hash,_that.buildTime);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? version,  String hash,  String buildTime)?  $default,) {final _that = this;
switch (_that) {
case _ServerVersionInfo() when $default != null:
return $default(_that.version,_that.hash,_that.buildTime);case _:
  return null;

}
}

}

/// @nodoc


class _ServerVersionInfo implements ServerVersionInfo {
  const _ServerVersionInfo({required this.version, required this.hash, required this.buildTime});
  

/// e.g. `v0.31.1`; null on dev builds of Stash.
@override final  String? version;
@override final  String hash;
@override final  String buildTime;

/// Create a copy of ServerVersionInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServerVersionInfoCopyWith<_ServerVersionInfo> get copyWith => __$ServerVersionInfoCopyWithImpl<_ServerVersionInfo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServerVersionInfo&&(identical(other.version, version) || other.version == version)&&(identical(other.hash, hash) || other.hash == hash)&&(identical(other.buildTime, buildTime) || other.buildTime == buildTime));
}


@override
int get hashCode {
    return Object.hash(runtimeType,version,hash,buildTime);
}

@override
String toString() {
    return 'ServerVersionInfo(version: $version, hash: $hash, buildTime: $buildTime)';
}


}

/// @nodoc
abstract mixin class _$ServerVersionInfoCopyWith<$Res> implements $ServerVersionInfoCopyWith<$Res> {
  factory _$ServerVersionInfoCopyWith(_ServerVersionInfo value, $Res Function(_ServerVersionInfo) _then) = __$ServerVersionInfoCopyWithImpl;
@override @useResult
$Res call({
 String? version, String hash, String buildTime
});




}
/// @nodoc
class __$ServerVersionInfoCopyWithImpl<$Res>
    implements _$ServerVersionInfoCopyWith<$Res> {
  __$ServerVersionInfoCopyWithImpl(this._self, this._then);

  final _ServerVersionInfo _self;
  final $Res Function(_ServerVersionInfo) _then;

/// Create a copy of ServerVersionInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = freezed,Object? hash = null,Object? buildTime = null,}) {
  return _then(_ServerVersionInfo(
version: freezed == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String?,hash: null == hash ? _self.hash : hash // ignore: cast_nullable_to_non_nullable
as String,buildTime: null == buildTime ? _self.buildTime : buildTime // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$SystemStatusInfo {

 ServerSetupState get state; int get appSchema; int? get databaseSchema; String get os;
/// Create a copy of SystemStatusInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SystemStatusInfoCopyWith<SystemStatusInfo> get copyWith => _$SystemStatusInfoCopyWithImpl<SystemStatusInfo>(this as SystemStatusInfo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SystemStatusInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SystemStatusInfo&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.appSchema, _this.appSchema) || other.appSchema == _this.appSchema)&&(identical(other.databaseSchema, _this.databaseSchema) || other.databaseSchema == _this.databaseSchema)&&(identical(other.os, _this.os) || other.os == _this.os));
}


@override
int get hashCode {
  final _this = this as SystemStatusInfo;
  return Object.hash(runtimeType,_this.state,_this.appSchema,_this.databaseSchema,_this.os);
}

@override
String toString() {
  final _this = this as SystemStatusInfo;
  return 'SystemStatusInfo(state: ${_this.state}, appSchema: ${_this.appSchema}, databaseSchema: ${_this.databaseSchema}, os: ${_this.os})';
}


}

/// @nodoc
abstract mixin class $SystemStatusInfoCopyWith<$Res>  {
  factory $SystemStatusInfoCopyWith(SystemStatusInfo value, $Res Function(SystemStatusInfo) _then) = _$SystemStatusInfoCopyWithImpl;
@useResult
$Res call({
 ServerSetupState state, int appSchema, int? databaseSchema, String os
});




}
/// @nodoc
class _$SystemStatusInfoCopyWithImpl<$Res>
    implements $SystemStatusInfoCopyWith<$Res> {
  _$SystemStatusInfoCopyWithImpl(this._self, this._then);

  final SystemStatusInfo _self;
  final $Res Function(SystemStatusInfo) _then;

/// Create a copy of SystemStatusInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? state = null,Object? appSchema = null,Object? databaseSchema = freezed,Object? os = null,}) {
  return _then(SystemStatusInfo(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as ServerSetupState,appSchema: null == appSchema ? _self.appSchema : appSchema // ignore: cast_nullable_to_non_nullable
as int,databaseSchema: freezed == databaseSchema ? _self.databaseSchema : databaseSchema // ignore: cast_nullable_to_non_nullable
as int?,os: null == os ? _self.os : os // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SystemStatusInfo].
extension SystemStatusInfoPatterns on SystemStatusInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SystemStatusInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SystemStatusInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SystemStatusInfo value)  $default,){
final _that = this;
switch (_that) {
case _SystemStatusInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SystemStatusInfo value)?  $default,){
final _that = this;
switch (_that) {
case _SystemStatusInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ServerSetupState state,  int appSchema,  int? databaseSchema,  String os)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SystemStatusInfo() when $default != null:
return $default(_that.state,_that.appSchema,_that.databaseSchema,_that.os);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ServerSetupState state,  int appSchema,  int? databaseSchema,  String os)  $default,) {final _that = this;
switch (_that) {
case _SystemStatusInfo():
return $default(_that.state,_that.appSchema,_that.databaseSchema,_that.os);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ServerSetupState state,  int appSchema,  int? databaseSchema,  String os)?  $default,) {final _that = this;
switch (_that) {
case _SystemStatusInfo() when $default != null:
return $default(_that.state,_that.appSchema,_that.databaseSchema,_that.os);case _:
  return null;

}
}

}

/// @nodoc


class _SystemStatusInfo implements SystemStatusInfo {
  const _SystemStatusInfo({required this.state, required this.appSchema, this.databaseSchema, required this.os});
  

@override final  ServerSetupState state;
@override final  int appSchema;
@override final  int? databaseSchema;
@override final  String os;

/// Create a copy of SystemStatusInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SystemStatusInfoCopyWith<_SystemStatusInfo> get copyWith => __$SystemStatusInfoCopyWithImpl<_SystemStatusInfo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SystemStatusInfo&&(identical(other.state, state) || other.state == state)&&(identical(other.appSchema, appSchema) || other.appSchema == appSchema)&&(identical(other.databaseSchema, databaseSchema) || other.databaseSchema == databaseSchema)&&(identical(other.os, os) || other.os == os));
}


@override
int get hashCode {
    return Object.hash(runtimeType,state,appSchema,databaseSchema,os);
}

@override
String toString() {
    return 'SystemStatusInfo(state: $state, appSchema: $appSchema, databaseSchema: $databaseSchema, os: $os)';
}


}

/// @nodoc
abstract mixin class _$SystemStatusInfoCopyWith<$Res> implements $SystemStatusInfoCopyWith<$Res> {
  factory _$SystemStatusInfoCopyWith(_SystemStatusInfo value, $Res Function(_SystemStatusInfo) _then) = __$SystemStatusInfoCopyWithImpl;
@override @useResult
$Res call({
 ServerSetupState state, int appSchema, int? databaseSchema, String os
});




}
/// @nodoc
class __$SystemStatusInfoCopyWithImpl<$Res>
    implements _$SystemStatusInfoCopyWith<$Res> {
  __$SystemStatusInfoCopyWithImpl(this._self, this._then);

  final _SystemStatusInfo _self;
  final $Res Function(_SystemStatusInfo) _then;

/// Create a copy of SystemStatusInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? state = null,Object? appSchema = null,Object? databaseSchema = freezed,Object? os = null,}) {
  return _then(_SystemStatusInfo(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as ServerSetupState,appSchema: null == appSchema ? _self.appSchema : appSchema // ignore: cast_nullable_to_non_nullable
as int,databaseSchema: freezed == databaseSchema ? _self.databaseSchema : databaseSchema // ignore: cast_nullable_to_non_nullable
as int?,os: null == os ? _self.os : os // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$PluginSummary {

 String get id; String get name; bool get enabled;
/// Create a copy of PluginSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PluginSummaryCopyWith<PluginSummary> get copyWith => _$PluginSummaryCopyWithImpl<PluginSummary>(this as PluginSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PluginSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PluginSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled));
}


@override
int get hashCode {
  final _this = this as PluginSummary;
  return Object.hash(runtimeType,_this.id,_this.name,_this.enabled);
}

@override
String toString() {
  final _this = this as PluginSummary;
  return 'PluginSummary(id: ${_this.id}, name: ${_this.name}, enabled: ${_this.enabled})';
}


}

/// @nodoc
abstract mixin class $PluginSummaryCopyWith<$Res>  {
  factory $PluginSummaryCopyWith(PluginSummary value, $Res Function(PluginSummary) _then) = _$PluginSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String name, bool enabled
});




}
/// @nodoc
class _$PluginSummaryCopyWithImpl<$Res>
    implements $PluginSummaryCopyWith<$Res> {
  _$PluginSummaryCopyWithImpl(this._self, this._then);

  final PluginSummary _self;
  final $Res Function(PluginSummary) _then;

/// Create a copy of PluginSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? enabled = null,}) {
  return _then(PluginSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PluginSummary].
extension PluginSummaryPatterns on PluginSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PluginSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PluginSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PluginSummary value)  $default,){
final _that = this;
switch (_that) {
case _PluginSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PluginSummary value)?  $default,){
final _that = this;
switch (_that) {
case _PluginSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  bool enabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PluginSummary() when $default != null:
return $default(_that.id,_that.name,_that.enabled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  bool enabled)  $default,) {final _that = this;
switch (_that) {
case _PluginSummary():
return $default(_that.id,_that.name,_that.enabled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  bool enabled)?  $default,) {final _that = this;
switch (_that) {
case _PluginSummary() when $default != null:
return $default(_that.id,_that.name,_that.enabled);case _:
  return null;

}
}

}

/// @nodoc


class _PluginSummary implements PluginSummary {
  const _PluginSummary({required this.id, required this.name, required this.enabled});
  

@override final  String id;
@override final  String name;
@override final  bool enabled;

/// Create a copy of PluginSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PluginSummaryCopyWith<_PluginSummary> get copyWith => __$PluginSummaryCopyWithImpl<_PluginSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PluginSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.enabled, enabled) || other.enabled == enabled));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,enabled);
}

@override
String toString() {
    return 'PluginSummary(id: $id, name: $name, enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class _$PluginSummaryCopyWith<$Res> implements $PluginSummaryCopyWith<$Res> {
  factory _$PluginSummaryCopyWith(_PluginSummary value, $Res Function(_PluginSummary) _then) = __$PluginSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, bool enabled
});




}
/// @nodoc
class __$PluginSummaryCopyWithImpl<$Res>
    implements _$PluginSummaryCopyWith<$Res> {
  __$PluginSummaryCopyWithImpl(this._self, this._then);

  final _PluginSummary _self;
  final $Res Function(_PluginSummary) _then;

/// Create a copy of PluginSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? enabled = null,}) {
  return _then(_PluginSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ServerConfigSnapshot {

/// Empty when deleted files are removed permanently.
 String get trashPath;/// Server enum name, e.g. `FULL_HD`; null when unset.
 String? get maxStreamingTranscodeSize; bool get createGalleriesFromFolders; List<String> get stashBoxEndpoints; bool get sfwContentMode; List<String> get menuItems; bool get showStudioAsText; String? get language; bool get disableCustomizations; bool get deleteFileDefault; bool get deleteGeneratedDefault;/// Free-form `configuration.ui` map (front page rows, rating system,
/// ...). Kept raw; readers must tolerate unknown or missing keys.
 Map<String, dynamic> get ui; List<PluginSummary> get plugins;
/// Create a copy of ServerConfigSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServerConfigSnapshotCopyWith<ServerConfigSnapshot> get copyWith => _$ServerConfigSnapshotCopyWithImpl<ServerConfigSnapshot>(this as ServerConfigSnapshot, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServerConfigSnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServerConfigSnapshot&&(identical(other.trashPath, _this.trashPath) || other.trashPath == _this.trashPath)&&(identical(other.maxStreamingTranscodeSize, _this.maxStreamingTranscodeSize) || other.maxStreamingTranscodeSize == _this.maxStreamingTranscodeSize)&&(identical(other.createGalleriesFromFolders, _this.createGalleriesFromFolders) || other.createGalleriesFromFolders == _this.createGalleriesFromFolders)&&const DeepCollectionEquality().equals(other.stashBoxEndpoints, _this.stashBoxEndpoints)&&(identical(other.sfwContentMode, _this.sfwContentMode) || other.sfwContentMode == _this.sfwContentMode)&&const DeepCollectionEquality().equals(other.menuItems, _this.menuItems)&&(identical(other.showStudioAsText, _this.showStudioAsText) || other.showStudioAsText == _this.showStudioAsText)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.disableCustomizations, _this.disableCustomizations) || other.disableCustomizations == _this.disableCustomizations)&&(identical(other.deleteFileDefault, _this.deleteFileDefault) || other.deleteFileDefault == _this.deleteFileDefault)&&(identical(other.deleteGeneratedDefault, _this.deleteGeneratedDefault) || other.deleteGeneratedDefault == _this.deleteGeneratedDefault)&&const DeepCollectionEquality().equals(other.ui, _this.ui)&&const DeepCollectionEquality().equals(other.plugins, _this.plugins));
}


@override
int get hashCode {
  final _this = this as ServerConfigSnapshot;
  return Object.hash(runtimeType,_this.trashPath,_this.maxStreamingTranscodeSize,_this.createGalleriesFromFolders,const DeepCollectionEquality().hash(_this.stashBoxEndpoints),_this.sfwContentMode,const DeepCollectionEquality().hash(_this.menuItems),_this.showStudioAsText,_this.language,_this.disableCustomizations,_this.deleteFileDefault,_this.deleteGeneratedDefault,const DeepCollectionEquality().hash(_this.ui),const DeepCollectionEquality().hash(_this.plugins));
}

@override
String toString() {
  final _this = this as ServerConfigSnapshot;
  return 'ServerConfigSnapshot(trashPath: ${_this.trashPath}, maxStreamingTranscodeSize: ${_this.maxStreamingTranscodeSize}, createGalleriesFromFolders: ${_this.createGalleriesFromFolders}, stashBoxEndpoints: ${_this.stashBoxEndpoints}, sfwContentMode: ${_this.sfwContentMode}, menuItems: ${_this.menuItems}, showStudioAsText: ${_this.showStudioAsText}, language: ${_this.language}, disableCustomizations: ${_this.disableCustomizations}, deleteFileDefault: ${_this.deleteFileDefault}, deleteGeneratedDefault: ${_this.deleteGeneratedDefault}, ui: ${_this.ui}, plugins: ${_this.plugins})';
}


}

/// @nodoc
abstract mixin class $ServerConfigSnapshotCopyWith<$Res>  {
  factory $ServerConfigSnapshotCopyWith(ServerConfigSnapshot value, $Res Function(ServerConfigSnapshot) _then) = _$ServerConfigSnapshotCopyWithImpl;
@useResult
$Res call({
 String trashPath, String? maxStreamingTranscodeSize, bool createGalleriesFromFolders, List<String> stashBoxEndpoints, bool sfwContentMode, List<String> menuItems, bool showStudioAsText, String? language, bool disableCustomizations, bool deleteFileDefault, bool deleteGeneratedDefault, Map<String, dynamic> ui, List<PluginSummary> plugins
});




}
/// @nodoc
class _$ServerConfigSnapshotCopyWithImpl<$Res>
    implements $ServerConfigSnapshotCopyWith<$Res> {
  _$ServerConfigSnapshotCopyWithImpl(this._self, this._then);

  final ServerConfigSnapshot _self;
  final $Res Function(ServerConfigSnapshot) _then;

/// Create a copy of ServerConfigSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? trashPath = null,Object? maxStreamingTranscodeSize = freezed,Object? createGalleriesFromFolders = null,Object? stashBoxEndpoints = null,Object? sfwContentMode = null,Object? menuItems = null,Object? showStudioAsText = null,Object? language = freezed,Object? disableCustomizations = null,Object? deleteFileDefault = null,Object? deleteGeneratedDefault = null,Object? ui = null,Object? plugins = null,}) {
  return _then(ServerConfigSnapshot(
trashPath: null == trashPath ? _self.trashPath : trashPath // ignore: cast_nullable_to_non_nullable
as String,maxStreamingTranscodeSize: freezed == maxStreamingTranscodeSize ? _self.maxStreamingTranscodeSize : maxStreamingTranscodeSize // ignore: cast_nullable_to_non_nullable
as String?,createGalleriesFromFolders: null == createGalleriesFromFolders ? _self.createGalleriesFromFolders : createGalleriesFromFolders // ignore: cast_nullable_to_non_nullable
as bool,stashBoxEndpoints: null == stashBoxEndpoints ? _self.stashBoxEndpoints : stashBoxEndpoints // ignore: cast_nullable_to_non_nullable
as List<String>,sfwContentMode: null == sfwContentMode ? _self.sfwContentMode : sfwContentMode // ignore: cast_nullable_to_non_nullable
as bool,menuItems: null == menuItems ? _self.menuItems : menuItems // ignore: cast_nullable_to_non_nullable
as List<String>,showStudioAsText: null == showStudioAsText ? _self.showStudioAsText : showStudioAsText // ignore: cast_nullable_to_non_nullable
as bool,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,disableCustomizations: null == disableCustomizations ? _self.disableCustomizations : disableCustomizations // ignore: cast_nullable_to_non_nullable
as bool,deleteFileDefault: null == deleteFileDefault ? _self.deleteFileDefault : deleteFileDefault // ignore: cast_nullable_to_non_nullable
as bool,deleteGeneratedDefault: null == deleteGeneratedDefault ? _self.deleteGeneratedDefault : deleteGeneratedDefault // ignore: cast_nullable_to_non_nullable
as bool,ui: null == ui ? _self.ui : ui // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,plugins: null == plugins ? _self.plugins : plugins // ignore: cast_nullable_to_non_nullable
as List<PluginSummary>,
  ));
}

}


/// Adds pattern-matching-related methods to [ServerConfigSnapshot].
extension ServerConfigSnapshotPatterns on ServerConfigSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServerConfigSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServerConfigSnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServerConfigSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _ServerConfigSnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServerConfigSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _ServerConfigSnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String trashPath,  String? maxStreamingTranscodeSize,  bool createGalleriesFromFolders,  List<String> stashBoxEndpoints,  bool sfwContentMode,  List<String> menuItems,  bool showStudioAsText,  String? language,  bool disableCustomizations,  bool deleteFileDefault,  bool deleteGeneratedDefault,  Map<String, dynamic> ui,  List<PluginSummary> plugins)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServerConfigSnapshot() when $default != null:
return $default(_that.trashPath,_that.maxStreamingTranscodeSize,_that.createGalleriesFromFolders,_that.stashBoxEndpoints,_that.sfwContentMode,_that.menuItems,_that.showStudioAsText,_that.language,_that.disableCustomizations,_that.deleteFileDefault,_that.deleteGeneratedDefault,_that.ui,_that.plugins);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String trashPath,  String? maxStreamingTranscodeSize,  bool createGalleriesFromFolders,  List<String> stashBoxEndpoints,  bool sfwContentMode,  List<String> menuItems,  bool showStudioAsText,  String? language,  bool disableCustomizations,  bool deleteFileDefault,  bool deleteGeneratedDefault,  Map<String, dynamic> ui,  List<PluginSummary> plugins)  $default,) {final _that = this;
switch (_that) {
case _ServerConfigSnapshot():
return $default(_that.trashPath,_that.maxStreamingTranscodeSize,_that.createGalleriesFromFolders,_that.stashBoxEndpoints,_that.sfwContentMode,_that.menuItems,_that.showStudioAsText,_that.language,_that.disableCustomizations,_that.deleteFileDefault,_that.deleteGeneratedDefault,_that.ui,_that.plugins);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String trashPath,  String? maxStreamingTranscodeSize,  bool createGalleriesFromFolders,  List<String> stashBoxEndpoints,  bool sfwContentMode,  List<String> menuItems,  bool showStudioAsText,  String? language,  bool disableCustomizations,  bool deleteFileDefault,  bool deleteGeneratedDefault,  Map<String, dynamic> ui,  List<PluginSummary> plugins)?  $default,) {final _that = this;
switch (_that) {
case _ServerConfigSnapshot() when $default != null:
return $default(_that.trashPath,_that.maxStreamingTranscodeSize,_that.createGalleriesFromFolders,_that.stashBoxEndpoints,_that.sfwContentMode,_that.menuItems,_that.showStudioAsText,_that.language,_that.disableCustomizations,_that.deleteFileDefault,_that.deleteGeneratedDefault,_that.ui,_that.plugins);case _:
  return null;

}
}

}

/// @nodoc


class _ServerConfigSnapshot implements ServerConfigSnapshot {
  const _ServerConfigSnapshot({this.trashPath = '', this.maxStreamingTranscodeSize, this.createGalleriesFromFolders = false,  List<String> stashBoxEndpoints = const <String>[], this.sfwContentMode = false,  List<String> menuItems = const <String>[], this.showStudioAsText = false, this.language, this.disableCustomizations = false, this.deleteFileDefault = false, this.deleteGeneratedDefault = false,  Map<String, dynamic> ui = const <String, dynamic>{},  List<PluginSummary> plugins = const <PluginSummary>[]}): _stashBoxEndpoints = stashBoxEndpoints,_menuItems = menuItems,_ui = ui,_plugins = plugins;
  

/// Empty when deleted files are removed permanently.
@override@JsonKey() final  String trashPath;
/// Server enum name, e.g. `FULL_HD`; null when unset.
@override final  String? maxStreamingTranscodeSize;
@override@JsonKey() final  bool createGalleriesFromFolders;
 final  List<String> _stashBoxEndpoints;
@override@JsonKey() List<String> get stashBoxEndpoints {
  if (_stashBoxEndpoints is EqualUnmodifiableListView) return _stashBoxEndpoints;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stashBoxEndpoints);
}

@override@JsonKey() final  bool sfwContentMode;
 final  List<String> _menuItems;
@override@JsonKey() List<String> get menuItems {
  if (_menuItems is EqualUnmodifiableListView) return _menuItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_menuItems);
}

@override@JsonKey() final  bool showStudioAsText;
@override final  String? language;
@override@JsonKey() final  bool disableCustomizations;
@override@JsonKey() final  bool deleteFileDefault;
@override@JsonKey() final  bool deleteGeneratedDefault;
/// Free-form `configuration.ui` map (front page rows, rating system,
/// ...). Kept raw; readers must tolerate unknown or missing keys.
 final  Map<String, dynamic> _ui;
/// Free-form `configuration.ui` map (front page rows, rating system,
/// ...). Kept raw; readers must tolerate unknown or missing keys.
@override@JsonKey() Map<String, dynamic> get ui {
  if (_ui is EqualUnmodifiableMapView) return _ui;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_ui);
}

 final  List<PluginSummary> _plugins;
@override@JsonKey() List<PluginSummary> get plugins {
  if (_plugins is EqualUnmodifiableListView) return _plugins;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_plugins);
}


/// Create a copy of ServerConfigSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServerConfigSnapshotCopyWith<_ServerConfigSnapshot> get copyWith => __$ServerConfigSnapshotCopyWithImpl<_ServerConfigSnapshot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServerConfigSnapshot&&(identical(other.trashPath, trashPath) || other.trashPath == trashPath)&&(identical(other.maxStreamingTranscodeSize, maxStreamingTranscodeSize) || other.maxStreamingTranscodeSize == maxStreamingTranscodeSize)&&(identical(other.createGalleriesFromFolders, createGalleriesFromFolders) || other.createGalleriesFromFolders == createGalleriesFromFolders)&&const DeepCollectionEquality().equals(other.stashBoxEndpoints, _stashBoxEndpoints)&&(identical(other.sfwContentMode, sfwContentMode) || other.sfwContentMode == sfwContentMode)&&const DeepCollectionEquality().equals(other.menuItems, _menuItems)&&(identical(other.showStudioAsText, showStudioAsText) || other.showStudioAsText == showStudioAsText)&&(identical(other.language, language) || other.language == language)&&(identical(other.disableCustomizations, disableCustomizations) || other.disableCustomizations == disableCustomizations)&&(identical(other.deleteFileDefault, deleteFileDefault) || other.deleteFileDefault == deleteFileDefault)&&(identical(other.deleteGeneratedDefault, deleteGeneratedDefault) || other.deleteGeneratedDefault == deleteGeneratedDefault)&&const DeepCollectionEquality().equals(other.ui, _ui)&&const DeepCollectionEquality().equals(other.plugins, _plugins));
}


@override
int get hashCode {
    return Object.hash(runtimeType,trashPath,maxStreamingTranscodeSize,createGalleriesFromFolders,const DeepCollectionEquality().hash(_stashBoxEndpoints),sfwContentMode,const DeepCollectionEquality().hash(_menuItems),showStudioAsText,language,disableCustomizations,deleteFileDefault,deleteGeneratedDefault,const DeepCollectionEquality().hash(_ui),const DeepCollectionEquality().hash(_plugins));
}

@override
String toString() {
    return 'ServerConfigSnapshot(trashPath: $trashPath, maxStreamingTranscodeSize: $maxStreamingTranscodeSize, createGalleriesFromFolders: $createGalleriesFromFolders, stashBoxEndpoints: $stashBoxEndpoints, sfwContentMode: $sfwContentMode, menuItems: $menuItems, showStudioAsText: $showStudioAsText, language: $language, disableCustomizations: $disableCustomizations, deleteFileDefault: $deleteFileDefault, deleteGeneratedDefault: $deleteGeneratedDefault, ui: $ui, plugins: $plugins)';
}


}

/// @nodoc
abstract mixin class _$ServerConfigSnapshotCopyWith<$Res> implements $ServerConfigSnapshotCopyWith<$Res> {
  factory _$ServerConfigSnapshotCopyWith(_ServerConfigSnapshot value, $Res Function(_ServerConfigSnapshot) _then) = __$ServerConfigSnapshotCopyWithImpl;
@override @useResult
$Res call({
 String trashPath, String? maxStreamingTranscodeSize, bool createGalleriesFromFolders, List<String> stashBoxEndpoints, bool sfwContentMode, List<String> menuItems, bool showStudioAsText, String? language, bool disableCustomizations, bool deleteFileDefault, bool deleteGeneratedDefault, Map<String, dynamic> ui, List<PluginSummary> plugins
});




}
/// @nodoc
class __$ServerConfigSnapshotCopyWithImpl<$Res>
    implements _$ServerConfigSnapshotCopyWith<$Res> {
  __$ServerConfigSnapshotCopyWithImpl(this._self, this._then);

  final _ServerConfigSnapshot _self;
  final $Res Function(_ServerConfigSnapshot) _then;

/// Create a copy of ServerConfigSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? trashPath = null,Object? maxStreamingTranscodeSize = freezed,Object? createGalleriesFromFolders = null,Object? stashBoxEndpoints = null,Object? sfwContentMode = null,Object? menuItems = null,Object? showStudioAsText = null,Object? language = freezed,Object? disableCustomizations = null,Object? deleteFileDefault = null,Object? deleteGeneratedDefault = null,Object? ui = null,Object? plugins = null,}) {
  return _then(_ServerConfigSnapshot(
trashPath: null == trashPath ? _self.trashPath : trashPath // ignore: cast_nullable_to_non_nullable
as String,maxStreamingTranscodeSize: freezed == maxStreamingTranscodeSize ? _self.maxStreamingTranscodeSize : maxStreamingTranscodeSize // ignore: cast_nullable_to_non_nullable
as String?,createGalleriesFromFolders: null == createGalleriesFromFolders ? _self.createGalleriesFromFolders : createGalleriesFromFolders // ignore: cast_nullable_to_non_nullable
as bool,stashBoxEndpoints: null == stashBoxEndpoints ? _self._stashBoxEndpoints : stashBoxEndpoints // ignore: cast_nullable_to_non_nullable
as List<String>,sfwContentMode: null == sfwContentMode ? _self.sfwContentMode : sfwContentMode // ignore: cast_nullable_to_non_nullable
as bool,menuItems: null == menuItems ? _self._menuItems : menuItems // ignore: cast_nullable_to_non_nullable
as List<String>,showStudioAsText: null == showStudioAsText ? _self.showStudioAsText : showStudioAsText // ignore: cast_nullable_to_non_nullable
as bool,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,disableCustomizations: null == disableCustomizations ? _self.disableCustomizations : disableCustomizations // ignore: cast_nullable_to_non_nullable
as bool,deleteFileDefault: null == deleteFileDefault ? _self.deleteFileDefault : deleteFileDefault // ignore: cast_nullable_to_non_nullable
as bool,deleteGeneratedDefault: null == deleteGeneratedDefault ? _self.deleteGeneratedDefault : deleteGeneratedDefault // ignore: cast_nullable_to_non_nullable
as bool,ui: null == ui ? _self._ui : ui // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,plugins: null == plugins ? _self._plugins : plugins // ignore: cast_nullable_to_non_nullable
as List<PluginSummary>,
  ));
}


}

/// @nodoc
mixin _$LibraryStats {

 int get sceneCount; double get scenesSizeBytes; double get scenesDurationSeconds; int get imageCount; double get imagesSizeBytes; int get galleryCount; int get performerCount; int get studioCount; int get groupCount; int get tagCount; int get totalOCount; double get totalPlayDurationSeconds; int get totalPlayCount; int get scenesPlayed;
/// Create a copy of LibraryStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LibraryStatsCopyWith<LibraryStats> get copyWith => _$LibraryStatsCopyWithImpl<LibraryStats>(this as LibraryStats, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LibraryStats;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LibraryStats&&(identical(other.sceneCount, _this.sceneCount) || other.sceneCount == _this.sceneCount)&&(identical(other.scenesSizeBytes, _this.scenesSizeBytes) || other.scenesSizeBytes == _this.scenesSizeBytes)&&(identical(other.scenesDurationSeconds, _this.scenesDurationSeconds) || other.scenesDurationSeconds == _this.scenesDurationSeconds)&&(identical(other.imageCount, _this.imageCount) || other.imageCount == _this.imageCount)&&(identical(other.imagesSizeBytes, _this.imagesSizeBytes) || other.imagesSizeBytes == _this.imagesSizeBytes)&&(identical(other.galleryCount, _this.galleryCount) || other.galleryCount == _this.galleryCount)&&(identical(other.performerCount, _this.performerCount) || other.performerCount == _this.performerCount)&&(identical(other.studioCount, _this.studioCount) || other.studioCount == _this.studioCount)&&(identical(other.groupCount, _this.groupCount) || other.groupCount == _this.groupCount)&&(identical(other.tagCount, _this.tagCount) || other.tagCount == _this.tagCount)&&(identical(other.totalOCount, _this.totalOCount) || other.totalOCount == _this.totalOCount)&&(identical(other.totalPlayDurationSeconds, _this.totalPlayDurationSeconds) || other.totalPlayDurationSeconds == _this.totalPlayDurationSeconds)&&(identical(other.totalPlayCount, _this.totalPlayCount) || other.totalPlayCount == _this.totalPlayCount)&&(identical(other.scenesPlayed, _this.scenesPlayed) || other.scenesPlayed == _this.scenesPlayed));
}


@override
int get hashCode {
  final _this = this as LibraryStats;
  return Object.hash(runtimeType,_this.sceneCount,_this.scenesSizeBytes,_this.scenesDurationSeconds,_this.imageCount,_this.imagesSizeBytes,_this.galleryCount,_this.performerCount,_this.studioCount,_this.groupCount,_this.tagCount,_this.totalOCount,_this.totalPlayDurationSeconds,_this.totalPlayCount,_this.scenesPlayed);
}

@override
String toString() {
  final _this = this as LibraryStats;
  return 'LibraryStats(sceneCount: ${_this.sceneCount}, scenesSizeBytes: ${_this.scenesSizeBytes}, scenesDurationSeconds: ${_this.scenesDurationSeconds}, imageCount: ${_this.imageCount}, imagesSizeBytes: ${_this.imagesSizeBytes}, galleryCount: ${_this.galleryCount}, performerCount: ${_this.performerCount}, studioCount: ${_this.studioCount}, groupCount: ${_this.groupCount}, tagCount: ${_this.tagCount}, totalOCount: ${_this.totalOCount}, totalPlayDurationSeconds: ${_this.totalPlayDurationSeconds}, totalPlayCount: ${_this.totalPlayCount}, scenesPlayed: ${_this.scenesPlayed})';
}


}

/// @nodoc
abstract mixin class $LibraryStatsCopyWith<$Res>  {
  factory $LibraryStatsCopyWith(LibraryStats value, $Res Function(LibraryStats) _then) = _$LibraryStatsCopyWithImpl;
@useResult
$Res call({
 int sceneCount, double scenesSizeBytes, double scenesDurationSeconds, int imageCount, double imagesSizeBytes, int galleryCount, int performerCount, int studioCount, int groupCount, int tagCount, int totalOCount, double totalPlayDurationSeconds, int totalPlayCount, int scenesPlayed
});




}
/// @nodoc
class _$LibraryStatsCopyWithImpl<$Res>
    implements $LibraryStatsCopyWith<$Res> {
  _$LibraryStatsCopyWithImpl(this._self, this._then);

  final LibraryStats _self;
  final $Res Function(LibraryStats) _then;

/// Create a copy of LibraryStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sceneCount = null,Object? scenesSizeBytes = null,Object? scenesDurationSeconds = null,Object? imageCount = null,Object? imagesSizeBytes = null,Object? galleryCount = null,Object? performerCount = null,Object? studioCount = null,Object? groupCount = null,Object? tagCount = null,Object? totalOCount = null,Object? totalPlayDurationSeconds = null,Object? totalPlayCount = null,Object? scenesPlayed = null,}) {
  return _then(LibraryStats(
sceneCount: null == sceneCount ? _self.sceneCount : sceneCount // ignore: cast_nullable_to_non_nullable
as int,scenesSizeBytes: null == scenesSizeBytes ? _self.scenesSizeBytes : scenesSizeBytes // ignore: cast_nullable_to_non_nullable
as double,scenesDurationSeconds: null == scenesDurationSeconds ? _self.scenesDurationSeconds : scenesDurationSeconds // ignore: cast_nullable_to_non_nullable
as double,imageCount: null == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int,imagesSizeBytes: null == imagesSizeBytes ? _self.imagesSizeBytes : imagesSizeBytes // ignore: cast_nullable_to_non_nullable
as double,galleryCount: null == galleryCount ? _self.galleryCount : galleryCount // ignore: cast_nullable_to_non_nullable
as int,performerCount: null == performerCount ? _self.performerCount : performerCount // ignore: cast_nullable_to_non_nullable
as int,studioCount: null == studioCount ? _self.studioCount : studioCount // ignore: cast_nullable_to_non_nullable
as int,groupCount: null == groupCount ? _self.groupCount : groupCount // ignore: cast_nullable_to_non_nullable
as int,tagCount: null == tagCount ? _self.tagCount : tagCount // ignore: cast_nullable_to_non_nullable
as int,totalOCount: null == totalOCount ? _self.totalOCount : totalOCount // ignore: cast_nullable_to_non_nullable
as int,totalPlayDurationSeconds: null == totalPlayDurationSeconds ? _self.totalPlayDurationSeconds : totalPlayDurationSeconds // ignore: cast_nullable_to_non_nullable
as double,totalPlayCount: null == totalPlayCount ? _self.totalPlayCount : totalPlayCount // ignore: cast_nullable_to_non_nullable
as int,scenesPlayed: null == scenesPlayed ? _self.scenesPlayed : scenesPlayed // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [LibraryStats].
extension LibraryStatsPatterns on LibraryStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LibraryStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LibraryStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LibraryStats value)  $default,){
final _that = this;
switch (_that) {
case _LibraryStats():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LibraryStats value)?  $default,){
final _that = this;
switch (_that) {
case _LibraryStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int sceneCount,  double scenesSizeBytes,  double scenesDurationSeconds,  int imageCount,  double imagesSizeBytes,  int galleryCount,  int performerCount,  int studioCount,  int groupCount,  int tagCount,  int totalOCount,  double totalPlayDurationSeconds,  int totalPlayCount,  int scenesPlayed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LibraryStats() when $default != null:
return $default(_that.sceneCount,_that.scenesSizeBytes,_that.scenesDurationSeconds,_that.imageCount,_that.imagesSizeBytes,_that.galleryCount,_that.performerCount,_that.studioCount,_that.groupCount,_that.tagCount,_that.totalOCount,_that.totalPlayDurationSeconds,_that.totalPlayCount,_that.scenesPlayed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int sceneCount,  double scenesSizeBytes,  double scenesDurationSeconds,  int imageCount,  double imagesSizeBytes,  int galleryCount,  int performerCount,  int studioCount,  int groupCount,  int tagCount,  int totalOCount,  double totalPlayDurationSeconds,  int totalPlayCount,  int scenesPlayed)  $default,) {final _that = this;
switch (_that) {
case _LibraryStats():
return $default(_that.sceneCount,_that.scenesSizeBytes,_that.scenesDurationSeconds,_that.imageCount,_that.imagesSizeBytes,_that.galleryCount,_that.performerCount,_that.studioCount,_that.groupCount,_that.tagCount,_that.totalOCount,_that.totalPlayDurationSeconds,_that.totalPlayCount,_that.scenesPlayed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int sceneCount,  double scenesSizeBytes,  double scenesDurationSeconds,  int imageCount,  double imagesSizeBytes,  int galleryCount,  int performerCount,  int studioCount,  int groupCount,  int tagCount,  int totalOCount,  double totalPlayDurationSeconds,  int totalPlayCount,  int scenesPlayed)?  $default,) {final _that = this;
switch (_that) {
case _LibraryStats() when $default != null:
return $default(_that.sceneCount,_that.scenesSizeBytes,_that.scenesDurationSeconds,_that.imageCount,_that.imagesSizeBytes,_that.galleryCount,_that.performerCount,_that.studioCount,_that.groupCount,_that.tagCount,_that.totalOCount,_that.totalPlayDurationSeconds,_that.totalPlayCount,_that.scenesPlayed);case _:
  return null;

}
}

}

/// @nodoc


class _LibraryStats implements LibraryStats {
  const _LibraryStats({required this.sceneCount, required this.scenesSizeBytes, required this.scenesDurationSeconds, required this.imageCount, required this.imagesSizeBytes, required this.galleryCount, required this.performerCount, required this.studioCount, required this.groupCount, required this.tagCount, required this.totalOCount, required this.totalPlayDurationSeconds, required this.totalPlayCount, required this.scenesPlayed});
  

@override final  int sceneCount;
@override final  double scenesSizeBytes;
@override final  double scenesDurationSeconds;
@override final  int imageCount;
@override final  double imagesSizeBytes;
@override final  int galleryCount;
@override final  int performerCount;
@override final  int studioCount;
@override final  int groupCount;
@override final  int tagCount;
@override final  int totalOCount;
@override final  double totalPlayDurationSeconds;
@override final  int totalPlayCount;
@override final  int scenesPlayed;

/// Create a copy of LibraryStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LibraryStatsCopyWith<_LibraryStats> get copyWith => __$LibraryStatsCopyWithImpl<_LibraryStats>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LibraryStats&&(identical(other.sceneCount, sceneCount) || other.sceneCount == sceneCount)&&(identical(other.scenesSizeBytes, scenesSizeBytes) || other.scenesSizeBytes == scenesSizeBytes)&&(identical(other.scenesDurationSeconds, scenesDurationSeconds) || other.scenesDurationSeconds == scenesDurationSeconds)&&(identical(other.imageCount, imageCount) || other.imageCount == imageCount)&&(identical(other.imagesSizeBytes, imagesSizeBytes) || other.imagesSizeBytes == imagesSizeBytes)&&(identical(other.galleryCount, galleryCount) || other.galleryCount == galleryCount)&&(identical(other.performerCount, performerCount) || other.performerCount == performerCount)&&(identical(other.studioCount, studioCount) || other.studioCount == studioCount)&&(identical(other.groupCount, groupCount) || other.groupCount == groupCount)&&(identical(other.tagCount, tagCount) || other.tagCount == tagCount)&&(identical(other.totalOCount, totalOCount) || other.totalOCount == totalOCount)&&(identical(other.totalPlayDurationSeconds, totalPlayDurationSeconds) || other.totalPlayDurationSeconds == totalPlayDurationSeconds)&&(identical(other.totalPlayCount, totalPlayCount) || other.totalPlayCount == totalPlayCount)&&(identical(other.scenesPlayed, scenesPlayed) || other.scenesPlayed == scenesPlayed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sceneCount,scenesSizeBytes,scenesDurationSeconds,imageCount,imagesSizeBytes,galleryCount,performerCount,studioCount,groupCount,tagCount,totalOCount,totalPlayDurationSeconds,totalPlayCount,scenesPlayed);
}

@override
String toString() {
    return 'LibraryStats(sceneCount: $sceneCount, scenesSizeBytes: $scenesSizeBytes, scenesDurationSeconds: $scenesDurationSeconds, imageCount: $imageCount, imagesSizeBytes: $imagesSizeBytes, galleryCount: $galleryCount, performerCount: $performerCount, studioCount: $studioCount, groupCount: $groupCount, tagCount: $tagCount, totalOCount: $totalOCount, totalPlayDurationSeconds: $totalPlayDurationSeconds, totalPlayCount: $totalPlayCount, scenesPlayed: $scenesPlayed)';
}


}

/// @nodoc
abstract mixin class _$LibraryStatsCopyWith<$Res> implements $LibraryStatsCopyWith<$Res> {
  factory _$LibraryStatsCopyWith(_LibraryStats value, $Res Function(_LibraryStats) _then) = __$LibraryStatsCopyWithImpl;
@override @useResult
$Res call({
 int sceneCount, double scenesSizeBytes, double scenesDurationSeconds, int imageCount, double imagesSizeBytes, int galleryCount, int performerCount, int studioCount, int groupCount, int tagCount, int totalOCount, double totalPlayDurationSeconds, int totalPlayCount, int scenesPlayed
});




}
/// @nodoc
class __$LibraryStatsCopyWithImpl<$Res>
    implements _$LibraryStatsCopyWith<$Res> {
  __$LibraryStatsCopyWithImpl(this._self, this._then);

  final _LibraryStats _self;
  final $Res Function(_LibraryStats) _then;

/// Create a copy of LibraryStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sceneCount = null,Object? scenesSizeBytes = null,Object? scenesDurationSeconds = null,Object? imageCount = null,Object? imagesSizeBytes = null,Object? galleryCount = null,Object? performerCount = null,Object? studioCount = null,Object? groupCount = null,Object? tagCount = null,Object? totalOCount = null,Object? totalPlayDurationSeconds = null,Object? totalPlayCount = null,Object? scenesPlayed = null,}) {
  return _then(_LibraryStats(
sceneCount: null == sceneCount ? _self.sceneCount : sceneCount // ignore: cast_nullable_to_non_nullable
as int,scenesSizeBytes: null == scenesSizeBytes ? _self.scenesSizeBytes : scenesSizeBytes // ignore: cast_nullable_to_non_nullable
as double,scenesDurationSeconds: null == scenesDurationSeconds ? _self.scenesDurationSeconds : scenesDurationSeconds // ignore: cast_nullable_to_non_nullable
as double,imageCount: null == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int,imagesSizeBytes: null == imagesSizeBytes ? _self.imagesSizeBytes : imagesSizeBytes // ignore: cast_nullable_to_non_nullable
as double,galleryCount: null == galleryCount ? _self.galleryCount : galleryCount // ignore: cast_nullable_to_non_nullable
as int,performerCount: null == performerCount ? _self.performerCount : performerCount // ignore: cast_nullable_to_non_nullable
as int,studioCount: null == studioCount ? _self.studioCount : studioCount // ignore: cast_nullable_to_non_nullable
as int,groupCount: null == groupCount ? _self.groupCount : groupCount // ignore: cast_nullable_to_non_nullable
as int,tagCount: null == tagCount ? _self.tagCount : tagCount // ignore: cast_nullable_to_non_nullable
as int,totalOCount: null == totalOCount ? _self.totalOCount : totalOCount // ignore: cast_nullable_to_non_nullable
as int,totalPlayDurationSeconds: null == totalPlayDurationSeconds ? _self.totalPlayDurationSeconds : totalPlayDurationSeconds // ignore: cast_nullable_to_non_nullable
as double,totalPlayCount: null == totalPlayCount ? _self.totalPlayCount : totalPlayCount // ignore: cast_nullable_to_non_nullable
as int,scenesPlayed: null == scenesPlayed ? _self.scenesPlayed : scenesPlayed // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
