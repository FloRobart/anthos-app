// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'playlist_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlaylistEntry {

 String get playlistId; String get trackFingerprint;/// Place of the track in the playlist: the entries are sorted by it. A track moved between
/// two others takes a position between theirs, so that no other entry changes.
 double get sortPosition; DateTime get modifiedAt; bool get isDeleted; int get localRevision;
/// Create a copy of PlaylistEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaylistEntryCopyWith<PlaylistEntry> get copyWith => _$PlaylistEntryCopyWithImpl<PlaylistEntry>(this as PlaylistEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaylistEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaylistEntry&&(identical(other.playlistId, _this.playlistId) || other.playlistId == _this.playlistId)&&(identical(other.trackFingerprint, _this.trackFingerprint) || other.trackFingerprint == _this.trackFingerprint)&&(identical(other.sortPosition, _this.sortPosition) || other.sortPosition == _this.sortPosition)&&(identical(other.modifiedAt, _this.modifiedAt) || other.modifiedAt == _this.modifiedAt)&&(identical(other.isDeleted, _this.isDeleted) || other.isDeleted == _this.isDeleted)&&(identical(other.localRevision, _this.localRevision) || other.localRevision == _this.localRevision));
}


@override
int get hashCode {
  final _this = this as PlaylistEntry;
  return Object.hash(runtimeType,_this.playlistId,_this.trackFingerprint,_this.sortPosition,_this.modifiedAt,_this.isDeleted,_this.localRevision);
}

@override
String toString() {
  final _this = this as PlaylistEntry;
  return 'PlaylistEntry(playlistId: ${_this.playlistId}, trackFingerprint: ${_this.trackFingerprint}, sortPosition: ${_this.sortPosition}, modifiedAt: ${_this.modifiedAt}, isDeleted: ${_this.isDeleted}, localRevision: ${_this.localRevision})';
}


}

/// @nodoc
abstract mixin class $PlaylistEntryCopyWith<$Res>  {
  factory $PlaylistEntryCopyWith(PlaylistEntry value, $Res Function(PlaylistEntry) _then) = _$PlaylistEntryCopyWithImpl;
@useResult
$Res call({
 String playlistId, String trackFingerprint, double sortPosition, DateTime modifiedAt, bool isDeleted, int localRevision
});




}
/// @nodoc
class _$PlaylistEntryCopyWithImpl<$Res>
    implements $PlaylistEntryCopyWith<$Res> {
  _$PlaylistEntryCopyWithImpl(this._self, this._then);

  final PlaylistEntry _self;
  final $Res Function(PlaylistEntry) _then;

/// Create a copy of PlaylistEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? playlistId = null,Object? trackFingerprint = null,Object? sortPosition = null,Object? modifiedAt = null,Object? isDeleted = null,Object? localRevision = null,}) {
  return _then(PlaylistEntry(
playlistId: null == playlistId ? _self.playlistId : playlistId // ignore: cast_nullable_to_non_nullable
as String,trackFingerprint: null == trackFingerprint ? _self.trackFingerprint : trackFingerprint // ignore: cast_nullable_to_non_nullable
as String,sortPosition: null == sortPosition ? _self.sortPosition : sortPosition // ignore: cast_nullable_to_non_nullable
as double,modifiedAt: null == modifiedAt ? _self.modifiedAt : modifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,localRevision: null == localRevision ? _self.localRevision : localRevision // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PlaylistEntry].
extension PlaylistEntryPatterns on PlaylistEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaylistEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaylistEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaylistEntry value)  $default,){
final _that = this;
switch (_that) {
case _PlaylistEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaylistEntry value)?  $default,){
final _that = this;
switch (_that) {
case _PlaylistEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String playlistId,  String trackFingerprint,  double sortPosition,  DateTime modifiedAt,  bool isDeleted,  int localRevision)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaylistEntry() when $default != null:
return $default(_that.playlistId,_that.trackFingerprint,_that.sortPosition,_that.modifiedAt,_that.isDeleted,_that.localRevision);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String playlistId,  String trackFingerprint,  double sortPosition,  DateTime modifiedAt,  bool isDeleted,  int localRevision)  $default,) {final _that = this;
switch (_that) {
case _PlaylistEntry():
return $default(_that.playlistId,_that.trackFingerprint,_that.sortPosition,_that.modifiedAt,_that.isDeleted,_that.localRevision);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String playlistId,  String trackFingerprint,  double sortPosition,  DateTime modifiedAt,  bool isDeleted,  int localRevision)?  $default,) {final _that = this;
switch (_that) {
case _PlaylistEntry() when $default != null:
return $default(_that.playlistId,_that.trackFingerprint,_that.sortPosition,_that.modifiedAt,_that.isDeleted,_that.localRevision);case _:
  return null;

}
}

}

/// @nodoc


class _PlaylistEntry extends PlaylistEntry {
  const _PlaylistEntry({required this.playlistId, required this.trackFingerprint, required this.sortPosition, required this.modifiedAt, this.isDeleted = false, this.localRevision = 0}): super._();
  

@override final  String playlistId;
@override final  String trackFingerprint;
/// Place of the track in the playlist: the entries are sorted by it. A track moved between
/// two others takes a position between theirs, so that no other entry changes.
@override final  double sortPosition;
@override final  DateTime modifiedAt;
@override@JsonKey() final  bool isDeleted;
@override@JsonKey() final  int localRevision;

/// Create a copy of PlaylistEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaylistEntryCopyWith<_PlaylistEntry> get copyWith => __$PlaylistEntryCopyWithImpl<_PlaylistEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaylistEntry&&(identical(other.playlistId, playlistId) || other.playlistId == playlistId)&&(identical(other.trackFingerprint, trackFingerprint) || other.trackFingerprint == trackFingerprint)&&(identical(other.sortPosition, sortPosition) || other.sortPosition == sortPosition)&&(identical(other.modifiedAt, modifiedAt) || other.modifiedAt == modifiedAt)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.localRevision, localRevision) || other.localRevision == localRevision));
}


@override
int get hashCode {
    return Object.hash(runtimeType,playlistId,trackFingerprint,sortPosition,modifiedAt,isDeleted,localRevision);
}

@override
String toString() {
    return 'PlaylistEntry(playlistId: $playlistId, trackFingerprint: $trackFingerprint, sortPosition: $sortPosition, modifiedAt: $modifiedAt, isDeleted: $isDeleted, localRevision: $localRevision)';
}


}

/// @nodoc
abstract mixin class _$PlaylistEntryCopyWith<$Res> implements $PlaylistEntryCopyWith<$Res> {
  factory _$PlaylistEntryCopyWith(_PlaylistEntry value, $Res Function(_PlaylistEntry) _then) = __$PlaylistEntryCopyWithImpl;
@override @useResult
$Res call({
 String playlistId, String trackFingerprint, double sortPosition, DateTime modifiedAt, bool isDeleted, int localRevision
});




}
/// @nodoc
class __$PlaylistEntryCopyWithImpl<$Res>
    implements _$PlaylistEntryCopyWith<$Res> {
  __$PlaylistEntryCopyWithImpl(this._self, this._then);

  final _PlaylistEntry _self;
  final $Res Function(_PlaylistEntry) _then;

/// Create a copy of PlaylistEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? playlistId = null,Object? trackFingerprint = null,Object? sortPosition = null,Object? modifiedAt = null,Object? isDeleted = null,Object? localRevision = null,}) {
  return _then(_PlaylistEntry(
playlistId: null == playlistId ? _self.playlistId : playlistId // ignore: cast_nullable_to_non_nullable
as String,trackFingerprint: null == trackFingerprint ? _self.trackFingerprint : trackFingerprint // ignore: cast_nullable_to_non_nullable
as String,sortPosition: null == sortPosition ? _self.sortPosition : sortPosition // ignore: cast_nullable_to_non_nullable
as double,modifiedAt: null == modifiedAt ? _self.modifiedAt : modifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,localRevision: null == localRevision ? _self.localRevision : localRevision // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
