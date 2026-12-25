// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stash_server.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ServerAddressEntry {

/// Normalized base URL (`scheme://host:port/path`).
 String get baseUrl;/// Self-signed certificate the user trusted for this address only.
 String? get trustedCertSha256;/// Optional user label.
 String? get label;/// When this address last answered as this server (UTC).
 DateTime? get lastGoodAt;/// The phone's /24 prefix (e.g. `192.168.1`) when [lastGoodAt] was
/// recorded; used by the ranking and the key-safety rule.
 String? get lastPrefix;
/// Create a copy of ServerAddressEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServerAddressEntryCopyWith<ServerAddressEntry> get copyWith => _$ServerAddressEntryCopyWithImpl<ServerAddressEntry>(this as ServerAddressEntry, _$identity);

  /// Serializes this ServerAddressEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ServerAddressEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServerAddressEntry&&(identical(other.baseUrl, _this.baseUrl) || other.baseUrl == _this.baseUrl)&&(identical(other.trustedCertSha256, _this.trustedCertSha256) || other.trustedCertSha256 == _this.trustedCertSha256)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.lastGoodAt, _this.lastGoodAt) || other.lastGoodAt == _this.lastGoodAt)&&(identical(other.lastPrefix, _this.lastPrefix) || other.lastPrefix == _this.lastPrefix));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ServerAddressEntry;
  return Object.hash(runtimeType,_this.baseUrl,_this.trustedCertSha256,_this.label,_this.lastGoodAt,_this.lastPrefix);
}

@override
String toString() {
  final _this = this as ServerAddressEntry;
  return 'ServerAddressEntry(baseUrl: ${_this.baseUrl}, trustedCertSha256: ${_this.trustedCertSha256}, label: ${_this.label}, lastGoodAt: ${_this.lastGoodAt}, lastPrefix: ${_this.lastPrefix})';
}


}

/// @nodoc
abstract mixin class $ServerAddressEntryCopyWith<$Res>  {
  factory $ServerAddressEntryCopyWith(ServerAddressEntry value, $Res Function(ServerAddressEntry) _then) = _$ServerAddressEntryCopyWithImpl;
@useResult
$Res call({
 String baseUrl, String? trustedCertSha256, String? label, DateTime? lastGoodAt, String? lastPrefix
});




}
/// @nodoc
class _$ServerAddressEntryCopyWithImpl<$Res>
    implements $ServerAddressEntryCopyWith<$Res> {
  _$ServerAddressEntryCopyWithImpl(this._self, this._then);

  final ServerAddressEntry _self;
  final $Res Function(ServerAddressEntry) _then;

/// Create a copy of ServerAddressEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? baseUrl = null,Object? trustedCertSha256 = freezed,Object? label = freezed,Object? lastGoodAt = freezed,Object? lastPrefix = freezed,}) {
  return _then(ServerAddressEntry(
baseUrl: null == baseUrl ? _self.baseUrl : baseUrl // ignore: cast_nullable_to_non_nullable
as String,trustedCertSha256: freezed == trustedCertSha256 ? _self.trustedCertSha256 : trustedCertSha256 // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,lastGoodAt: freezed == lastGoodAt ? _self.lastGoodAt : lastGoodAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastPrefix: freezed == lastPrefix ? _self.lastPrefix : lastPrefix // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ServerAddressEntry].
extension ServerAddressEntryPatterns on ServerAddressEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServerAddressEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServerAddressEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServerAddressEntry value)  $default,){
final _that = this;
switch (_that) {
case _ServerAddressEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServerAddressEntry value)?  $default,){
final _that = this;
switch (_that) {
case _ServerAddressEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String baseUrl,  String? trustedCertSha256,  String? label,  DateTime? lastGoodAt,  String? lastPrefix)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServerAddressEntry() when $default != null:
return $default(_that.baseUrl,_that.trustedCertSha256,_that.label,_that.lastGoodAt,_that.lastPrefix);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String baseUrl,  String? trustedCertSha256,  String? label,  DateTime? lastGoodAt,  String? lastPrefix)  $default,) {final _that = this;
switch (_that) {
case _ServerAddressEntry():
return $default(_that.baseUrl,_that.trustedCertSha256,_that.label,_that.lastGoodAt,_that.lastPrefix);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String baseUrl,  String? trustedCertSha256,  String? label,  DateTime? lastGoodAt,  String? lastPrefix)?  $default,) {final _that = this;
switch (_that) {
case _ServerAddressEntry() when $default != null:
return $default(_that.baseUrl,_that.trustedCertSha256,_that.label,_that.lastGoodAt,_that.lastPrefix);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ServerAddressEntry extends ServerAddressEntry {
  const _ServerAddressEntry({required this.baseUrl, this.trustedCertSha256, this.label, this.lastGoodAt, this.lastPrefix}): super._();
  factory _ServerAddressEntry.fromJson(Map<String, dynamic> json) => _$ServerAddressEntryFromJson(json);

/// Normalized base URL (`scheme://host:port/path`).
@override final  String baseUrl;
/// Self-signed certificate the user trusted for this address only.
@override final  String? trustedCertSha256;
/// Optional user label.
@override final  String? label;
/// When this address last answered as this server (UTC).
@override final  DateTime? lastGoodAt;
/// The phone's /24 prefix (e.g. `192.168.1`) when [lastGoodAt] was
/// recorded; used by the ranking and the key-safety rule.
@override final  String? lastPrefix;

/// Create a copy of ServerAddressEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServerAddressEntryCopyWith<_ServerAddressEntry> get copyWith => __$ServerAddressEntryCopyWithImpl<_ServerAddressEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ServerAddressEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServerAddressEntry&&(identical(other.baseUrl, baseUrl) || other.baseUrl == baseUrl)&&(identical(other.trustedCertSha256, trustedCertSha256) || other.trustedCertSha256 == trustedCertSha256)&&(identical(other.label, label) || other.label == label)&&(identical(other.lastGoodAt, lastGoodAt) || other.lastGoodAt == lastGoodAt)&&(identical(other.lastPrefix, lastPrefix) || other.lastPrefix == lastPrefix));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,baseUrl,trustedCertSha256,label,lastGoodAt,lastPrefix);
}

@override
String toString() {
    return 'ServerAddressEntry(baseUrl: $baseUrl, trustedCertSha256: $trustedCertSha256, label: $label, lastGoodAt: $lastGoodAt, lastPrefix: $lastPrefix)';
}


}

/// @nodoc
abstract mixin class _$ServerAddressEntryCopyWith<$Res> implements $ServerAddressEntryCopyWith<$Res> {
  factory _$ServerAddressEntryCopyWith(_ServerAddressEntry value, $Res Function(_ServerAddressEntry) _then) = __$ServerAddressEntryCopyWithImpl;
@override @useResult
$Res call({
 String baseUrl, String? trustedCertSha256, String? label, DateTime? lastGoodAt, String? lastPrefix
});




}
/// @nodoc
class __$ServerAddressEntryCopyWithImpl<$Res>
    implements _$ServerAddressEntryCopyWith<$Res> {
  __$ServerAddressEntryCopyWithImpl(this._self, this._then);

  final _ServerAddressEntry _self;
  final $Res Function(_ServerAddressEntry) _then;

/// Create a copy of ServerAddressEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? baseUrl = null,Object? trustedCertSha256 = freezed,Object? label = freezed,Object? lastGoodAt = freezed,Object? lastPrefix = freezed,}) {
  return _then(_ServerAddressEntry(
baseUrl: null == baseUrl ? _self.baseUrl : baseUrl // ignore: cast_nullable_to_non_nullable
as String,trustedCertSha256: freezed == trustedCertSha256 ? _self.trustedCertSha256 : trustedCertSha256 // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,lastGoodAt: freezed == lastGoodAt ? _self.lastGoodAt : lastGoodAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastPrefix: freezed == lastPrefix ? _self.lastPrefix : lastPrefix // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$StashServer {

/// SHA-256 of the normalized address (see [ServerAddress.id]).
 String get id;/// Normalized base URL (`scheme://host:port/path`).
 String get baseUrl;/// User-facing label; defaults to the address.
 String get name;/// SHA-256 fingerprint (colon-separated uppercase hex) of a self-signed
/// certificate the user explicitly trusted for this server only (A5).
/// Null = system trust only. Revocable from the server list.
 String? get trustedCertSha256;/// Further addresses of the same server (multi-address). Absent in JSON
/// saved by older builds; then empty. The [id] never changes when an
/// address is added or removed.
@JsonKey(toJson: _entriesToJson) List<ServerAddressEntry> get more;/// Set only on a copy made by [atAddress]: the persisted primary
/// [baseUrl]. Never saved or loaded.
@JsonKey(includeFromJson: false, includeToJson: false) String? get primaryBaseUrl;
/// Create a copy of StashServer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StashServerCopyWith<StashServer> get copyWith => _$StashServerCopyWithImpl<StashServer>(this as StashServer, _$identity);

  /// Serializes this StashServer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StashServer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StashServer&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.baseUrl, _this.baseUrl) || other.baseUrl == _this.baseUrl)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.trustedCertSha256, _this.trustedCertSha256) || other.trustedCertSha256 == _this.trustedCertSha256)&&const DeepCollectionEquality().equals(other.more, _this.more)&&(identical(other.primaryBaseUrl, _this.primaryBaseUrl) || other.primaryBaseUrl == _this.primaryBaseUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StashServer;
  return Object.hash(runtimeType,_this.id,_this.baseUrl,_this.name,_this.trustedCertSha256,const DeepCollectionEquality().hash(_this.more),_this.primaryBaseUrl);
}

@override
String toString() {
  final _this = this as StashServer;
  return 'StashServer(id: ${_this.id}, baseUrl: ${_this.baseUrl}, name: ${_this.name}, trustedCertSha256: ${_this.trustedCertSha256}, more: ${_this.more}, primaryBaseUrl: ${_this.primaryBaseUrl})';
}


}

/// @nodoc
abstract mixin class $StashServerCopyWith<$Res>  {
  factory $StashServerCopyWith(StashServer value, $Res Function(StashServer) _then) = _$StashServerCopyWithImpl;
@useResult
$Res call({
 String id, String baseUrl, String name, String? trustedCertSha256,@JsonKey(toJson: _entriesToJson) List<ServerAddressEntry> more,@JsonKey(includeFromJson: false, includeToJson: false) String? primaryBaseUrl
});




}
/// @nodoc
class _$StashServerCopyWithImpl<$Res>
    implements $StashServerCopyWith<$Res> {
  _$StashServerCopyWithImpl(this._self, this._then);

  final StashServer _self;
  final $Res Function(StashServer) _then;

/// Create a copy of StashServer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? baseUrl = null,Object? name = null,Object? trustedCertSha256 = freezed,Object? more = null,Object? primaryBaseUrl = freezed,}) {
  return _then(StashServer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,baseUrl: null == baseUrl ? _self.baseUrl : baseUrl // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,trustedCertSha256: freezed == trustedCertSha256 ? _self.trustedCertSha256 : trustedCertSha256 // ignore: cast_nullable_to_non_nullable
as String?,more: null == more ? _self.more : more // ignore: cast_nullable_to_non_nullable
as List<ServerAddressEntry>,primaryBaseUrl: freezed == primaryBaseUrl ? _self.primaryBaseUrl : primaryBaseUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [StashServer].
extension StashServerPatterns on StashServer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StashServer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StashServer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StashServer value)  $default,){
final _that = this;
switch (_that) {
case _StashServer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StashServer value)?  $default,){
final _that = this;
switch (_that) {
case _StashServer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String baseUrl,  String name,  String? trustedCertSha256, @JsonKey(toJson: _entriesToJson)  List<ServerAddressEntry> more, @JsonKey(includeFromJson: false, includeToJson: false)  String? primaryBaseUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StashServer() when $default != null:
return $default(_that.id,_that.baseUrl,_that.name,_that.trustedCertSha256,_that.more,_that.primaryBaseUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String baseUrl,  String name,  String? trustedCertSha256, @JsonKey(toJson: _entriesToJson)  List<ServerAddressEntry> more, @JsonKey(includeFromJson: false, includeToJson: false)  String? primaryBaseUrl)  $default,) {final _that = this;
switch (_that) {
case _StashServer():
return $default(_that.id,_that.baseUrl,_that.name,_that.trustedCertSha256,_that.more,_that.primaryBaseUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String baseUrl,  String name,  String? trustedCertSha256, @JsonKey(toJson: _entriesToJson)  List<ServerAddressEntry> more, @JsonKey(includeFromJson: false, includeToJson: false)  String? primaryBaseUrl)?  $default,) {final _that = this;
switch (_that) {
case _StashServer() when $default != null:
return $default(_that.id,_that.baseUrl,_that.name,_that.trustedCertSha256,_that.more,_that.primaryBaseUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StashServer extends StashServer {
  const _StashServer({required this.id, required this.baseUrl, required this.name, this.trustedCertSha256, @JsonKey(toJson: _entriesToJson)  List<ServerAddressEntry> more = const <ServerAddressEntry>[], @JsonKey(includeFromJson: false, includeToJson: false) this.primaryBaseUrl}): _more = more,super._();
  factory _StashServer.fromJson(Map<String, dynamic> json) => _$StashServerFromJson(json);

/// SHA-256 of the normalized address (see [ServerAddress.id]).
@override final  String id;
/// Normalized base URL (`scheme://host:port/path`).
@override final  String baseUrl;
/// User-facing label; defaults to the address.
@override final  String name;
/// SHA-256 fingerprint (colon-separated uppercase hex) of a self-signed
/// certificate the user explicitly trusted for this server only (A5).
/// Null = system trust only. Revocable from the server list.
@override final  String? trustedCertSha256;
/// Further addresses of the same server (multi-address). Absent in JSON
/// saved by older builds; then empty. The [id] never changes when an
/// address is added or removed.
 final  List<ServerAddressEntry> _more;
/// Further addresses of the same server (multi-address). Absent in JSON
/// saved by older builds; then empty. The [id] never changes when an
/// address is added or removed.
@override@JsonKey(toJson: _entriesToJson) List<ServerAddressEntry> get more {
  if (_more is EqualUnmodifiableListView) return _more;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_more);
}

/// Set only on a copy made by [atAddress]: the persisted primary
/// [baseUrl]. Never saved or loaded.
@override@JsonKey(includeFromJson: false, includeToJson: false) final  String? primaryBaseUrl;

/// Create a copy of StashServer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StashServerCopyWith<_StashServer> get copyWith => __$StashServerCopyWithImpl<_StashServer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StashServerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StashServer&&(identical(other.id, id) || other.id == id)&&(identical(other.baseUrl, baseUrl) || other.baseUrl == baseUrl)&&(identical(other.name, name) || other.name == name)&&(identical(other.trustedCertSha256, trustedCertSha256) || other.trustedCertSha256 == trustedCertSha256)&&const DeepCollectionEquality().equals(other.more, _more)&&(identical(other.primaryBaseUrl, primaryBaseUrl) || other.primaryBaseUrl == primaryBaseUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,baseUrl,name,trustedCertSha256,const DeepCollectionEquality().hash(_more),primaryBaseUrl);
}

@override
String toString() {
    return 'StashServer(id: $id, baseUrl: $baseUrl, name: $name, trustedCertSha256: $trustedCertSha256, more: $more, primaryBaseUrl: $primaryBaseUrl)';
}


}

/// @nodoc
abstract mixin class _$StashServerCopyWith<$Res> implements $StashServerCopyWith<$Res> {
  factory _$StashServerCopyWith(_StashServer value, $Res Function(_StashServer) _then) = __$StashServerCopyWithImpl;
@override @useResult
$Res call({
 String id, String baseUrl, String name, String? trustedCertSha256,@JsonKey(toJson: _entriesToJson) List<ServerAddressEntry> more,@JsonKey(includeFromJson: false, includeToJson: false) String? primaryBaseUrl
});




}
/// @nodoc
class __$StashServerCopyWithImpl<$Res>
    implements _$StashServerCopyWith<$Res> {
  __$StashServerCopyWithImpl(this._self, this._then);

  final _StashServer _self;
  final $Res Function(_StashServer) _then;

/// Create a copy of StashServer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? baseUrl = null,Object? name = null,Object? trustedCertSha256 = freezed,Object? more = null,Object? primaryBaseUrl = freezed,}) {
  return _then(_StashServer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,baseUrl: null == baseUrl ? _self.baseUrl : baseUrl // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,trustedCertSha256: freezed == trustedCertSha256 ? _self.trustedCertSha256 : trustedCertSha256 // ignore: cast_nullable_to_non_nullable
as String?,more: null == more ? _self._more : more // ignore: cast_nullable_to_non_nullable
as List<ServerAddressEntry>,primaryBaseUrl: freezed == primaryBaseUrl ? _self.primaryBaseUrl : primaryBaseUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
