// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'queue_snapshot.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$QueueSnapshot {

 PlaybackSource get source; bool get isShuffleEnabled; PlaybackRepeatMode get repeatMode; String? get currentFingerprint;/// The tracks the user asked to play next, before the ones of the source.
 List<String> get upNextFingerprints;/// The tracks of "À suivre" put back there by the button "previous". The user did not ask for
/// them: they leave "À suivre" when another source starts.
 List<String> get rewoundFingerprints;/// The track of the source chosen to follow, drawn in advance so that it starts without delay.
 String? get nextSourceFingerprint;/// The last track played from the source, not from "À suivre": the playback in order goes on
/// after it, as if the tracks of "À suivre" had been slipped in.
 String? get lastSourceFingerprint;/// The tracks played, the latest last.
 List<String> get historyFingerprints;
/// Create a copy of QueueSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QueueSnapshotCopyWith<QueueSnapshot> get copyWith => _$QueueSnapshotCopyWithImpl<QueueSnapshot>(this as QueueSnapshot, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as QueueSnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QueueSnapshot&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.isShuffleEnabled, _this.isShuffleEnabled) || other.isShuffleEnabled == _this.isShuffleEnabled)&&(identical(other.repeatMode, _this.repeatMode) || other.repeatMode == _this.repeatMode)&&(identical(other.currentFingerprint, _this.currentFingerprint) || other.currentFingerprint == _this.currentFingerprint)&&const DeepCollectionEquality().equals(other.upNextFingerprints, _this.upNextFingerprints)&&const DeepCollectionEquality().equals(other.rewoundFingerprints, _this.rewoundFingerprints)&&(identical(other.nextSourceFingerprint, _this.nextSourceFingerprint) || other.nextSourceFingerprint == _this.nextSourceFingerprint)&&(identical(other.lastSourceFingerprint, _this.lastSourceFingerprint) || other.lastSourceFingerprint == _this.lastSourceFingerprint)&&const DeepCollectionEquality().equals(other.historyFingerprints, _this.historyFingerprints));
}


@override
int get hashCode {
  final _this = this as QueueSnapshot;
  return Object.hash(runtimeType,_this.source,_this.isShuffleEnabled,_this.repeatMode,_this.currentFingerprint,const DeepCollectionEquality().hash(_this.upNextFingerprints),const DeepCollectionEquality().hash(_this.rewoundFingerprints),_this.nextSourceFingerprint,_this.lastSourceFingerprint,const DeepCollectionEquality().hash(_this.historyFingerprints));
}

@override
String toString() {
  final _this = this as QueueSnapshot;
  return 'QueueSnapshot(source: ${_this.source}, isShuffleEnabled: ${_this.isShuffleEnabled}, repeatMode: ${_this.repeatMode}, currentFingerprint: ${_this.currentFingerprint}, upNextFingerprints: ${_this.upNextFingerprints}, rewoundFingerprints: ${_this.rewoundFingerprints}, nextSourceFingerprint: ${_this.nextSourceFingerprint}, lastSourceFingerprint: ${_this.lastSourceFingerprint}, historyFingerprints: ${_this.historyFingerprints})';
}


}

/// @nodoc
abstract mixin class $QueueSnapshotCopyWith<$Res>  {
  factory $QueueSnapshotCopyWith(QueueSnapshot value, $Res Function(QueueSnapshot) _then) = _$QueueSnapshotCopyWithImpl;
@useResult
$Res call({
 PlaybackSource source, bool isShuffleEnabled, PlaybackRepeatMode repeatMode, String? currentFingerprint, List<String> upNextFingerprints, List<String> rewoundFingerprints, String? nextSourceFingerprint, String? lastSourceFingerprint, List<String> historyFingerprints
});


$PlaybackSourceCopyWith<$Res> get source;

}
/// @nodoc
class _$QueueSnapshotCopyWithImpl<$Res>
    implements $QueueSnapshotCopyWith<$Res> {
  _$QueueSnapshotCopyWithImpl(this._self, this._then);

  final QueueSnapshot _self;
  final $Res Function(QueueSnapshot) _then;

/// Create a copy of QueueSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? source = null,Object? isShuffleEnabled = null,Object? repeatMode = null,Object? currentFingerprint = freezed,Object? upNextFingerprints = null,Object? rewoundFingerprints = null,Object? nextSourceFingerprint = freezed,Object? lastSourceFingerprint = freezed,Object? historyFingerprints = null,}) {
  return _then(QueueSnapshot(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as PlaybackSource,isShuffleEnabled: null == isShuffleEnabled ? _self.isShuffleEnabled : isShuffleEnabled // ignore: cast_nullable_to_non_nullable
as bool,repeatMode: null == repeatMode ? _self.repeatMode : repeatMode // ignore: cast_nullable_to_non_nullable
as PlaybackRepeatMode,currentFingerprint: freezed == currentFingerprint ? _self.currentFingerprint : currentFingerprint // ignore: cast_nullable_to_non_nullable
as String?,upNextFingerprints: null == upNextFingerprints ? _self.upNextFingerprints : upNextFingerprints // ignore: cast_nullable_to_non_nullable
as List<String>,rewoundFingerprints: null == rewoundFingerprints ? _self.rewoundFingerprints : rewoundFingerprints // ignore: cast_nullable_to_non_nullable
as List<String>,nextSourceFingerprint: freezed == nextSourceFingerprint ? _self.nextSourceFingerprint : nextSourceFingerprint // ignore: cast_nullable_to_non_nullable
as String?,lastSourceFingerprint: freezed == lastSourceFingerprint ? _self.lastSourceFingerprint : lastSourceFingerprint // ignore: cast_nullable_to_non_nullable
as String?,historyFingerprints: null == historyFingerprints ? _self.historyFingerprints : historyFingerprints // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of QueueSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaybackSourceCopyWith<$Res> get source {
  
  return $PlaybackSourceCopyWith<$Res>(_self.source, (value) {
    return _then(_self.copyWith(source: value));
  });
}
}


/// Adds pattern-matching-related methods to [QueueSnapshot].
extension QueueSnapshotPatterns on QueueSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QueueSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QueueSnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QueueSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _QueueSnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QueueSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _QueueSnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PlaybackSource source,  bool isShuffleEnabled,  PlaybackRepeatMode repeatMode,  String? currentFingerprint,  List<String> upNextFingerprints,  List<String> rewoundFingerprints,  String? nextSourceFingerprint,  String? lastSourceFingerprint,  List<String> historyFingerprints)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QueueSnapshot() when $default != null:
return $default(_that.source,_that.isShuffleEnabled,_that.repeatMode,_that.currentFingerprint,_that.upNextFingerprints,_that.rewoundFingerprints,_that.nextSourceFingerprint,_that.lastSourceFingerprint,_that.historyFingerprints);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PlaybackSource source,  bool isShuffleEnabled,  PlaybackRepeatMode repeatMode,  String? currentFingerprint,  List<String> upNextFingerprints,  List<String> rewoundFingerprints,  String? nextSourceFingerprint,  String? lastSourceFingerprint,  List<String> historyFingerprints)  $default,) {final _that = this;
switch (_that) {
case _QueueSnapshot():
return $default(_that.source,_that.isShuffleEnabled,_that.repeatMode,_that.currentFingerprint,_that.upNextFingerprints,_that.rewoundFingerprints,_that.nextSourceFingerprint,_that.lastSourceFingerprint,_that.historyFingerprints);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PlaybackSource source,  bool isShuffleEnabled,  PlaybackRepeatMode repeatMode,  String? currentFingerprint,  List<String> upNextFingerprints,  List<String> rewoundFingerprints,  String? nextSourceFingerprint,  String? lastSourceFingerprint,  List<String> historyFingerprints)?  $default,) {final _that = this;
switch (_that) {
case _QueueSnapshot() when $default != null:
return $default(_that.source,_that.isShuffleEnabled,_that.repeatMode,_that.currentFingerprint,_that.upNextFingerprints,_that.rewoundFingerprints,_that.nextSourceFingerprint,_that.lastSourceFingerprint,_that.historyFingerprints);case _:
  return null;

}
}

}

/// @nodoc


class _QueueSnapshot implements QueueSnapshot {
  const _QueueSnapshot({this.source = const PlaybackSource.library(), this.isShuffleEnabled = true, this.repeatMode = PlaybackRepeatMode.off, this.currentFingerprint,  List<String> upNextFingerprints = const <String>[],  List<String> rewoundFingerprints = const <String>[], this.nextSourceFingerprint, this.lastSourceFingerprint,  List<String> historyFingerprints = const <String>[]}): _upNextFingerprints = upNextFingerprints,_rewoundFingerprints = rewoundFingerprints,_historyFingerprints = historyFingerprints;
  

@override@JsonKey() final  PlaybackSource source;
@override@JsonKey() final  bool isShuffleEnabled;
@override@JsonKey() final  PlaybackRepeatMode repeatMode;
@override final  String? currentFingerprint;
/// The tracks the user asked to play next, before the ones of the source.
 final  List<String> _upNextFingerprints;
/// The tracks the user asked to play next, before the ones of the source.
@override@JsonKey() List<String> get upNextFingerprints {
  if (_upNextFingerprints is EqualUnmodifiableListView) return _upNextFingerprints;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_upNextFingerprints);
}

/// The tracks of "À suivre" put back there by the button "previous". The user did not ask for
/// them: they leave "À suivre" when another source starts.
 final  List<String> _rewoundFingerprints;
/// The tracks of "À suivre" put back there by the button "previous". The user did not ask for
/// them: they leave "À suivre" when another source starts.
@override@JsonKey() List<String> get rewoundFingerprints {
  if (_rewoundFingerprints is EqualUnmodifiableListView) return _rewoundFingerprints;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rewoundFingerprints);
}

/// The track of the source chosen to follow, drawn in advance so that it starts without delay.
@override final  String? nextSourceFingerprint;
/// The last track played from the source, not from "À suivre": the playback in order goes on
/// after it, as if the tracks of "À suivre" had been slipped in.
@override final  String? lastSourceFingerprint;
/// The tracks played, the latest last.
 final  List<String> _historyFingerprints;
/// The tracks played, the latest last.
@override@JsonKey() List<String> get historyFingerprints {
  if (_historyFingerprints is EqualUnmodifiableListView) return _historyFingerprints;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_historyFingerprints);
}


/// Create a copy of QueueSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QueueSnapshotCopyWith<_QueueSnapshot> get copyWith => __$QueueSnapshotCopyWithImpl<_QueueSnapshot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QueueSnapshot&&(identical(other.source, source) || other.source == source)&&(identical(other.isShuffleEnabled, isShuffleEnabled) || other.isShuffleEnabled == isShuffleEnabled)&&(identical(other.repeatMode, repeatMode) || other.repeatMode == repeatMode)&&(identical(other.currentFingerprint, currentFingerprint) || other.currentFingerprint == currentFingerprint)&&const DeepCollectionEquality().equals(other.upNextFingerprints, _upNextFingerprints)&&const DeepCollectionEquality().equals(other.rewoundFingerprints, _rewoundFingerprints)&&(identical(other.nextSourceFingerprint, nextSourceFingerprint) || other.nextSourceFingerprint == nextSourceFingerprint)&&(identical(other.lastSourceFingerprint, lastSourceFingerprint) || other.lastSourceFingerprint == lastSourceFingerprint)&&const DeepCollectionEquality().equals(other.historyFingerprints, _historyFingerprints));
}


@override
int get hashCode {
    return Object.hash(runtimeType,source,isShuffleEnabled,repeatMode,currentFingerprint,const DeepCollectionEquality().hash(_upNextFingerprints),const DeepCollectionEquality().hash(_rewoundFingerprints),nextSourceFingerprint,lastSourceFingerprint,const DeepCollectionEquality().hash(_historyFingerprints));
}

@override
String toString() {
    return 'QueueSnapshot(source: $source, isShuffleEnabled: $isShuffleEnabled, repeatMode: $repeatMode, currentFingerprint: $currentFingerprint, upNextFingerprints: $upNextFingerprints, rewoundFingerprints: $rewoundFingerprints, nextSourceFingerprint: $nextSourceFingerprint, lastSourceFingerprint: $lastSourceFingerprint, historyFingerprints: $historyFingerprints)';
}


}

/// @nodoc
abstract mixin class _$QueueSnapshotCopyWith<$Res> implements $QueueSnapshotCopyWith<$Res> {
  factory _$QueueSnapshotCopyWith(_QueueSnapshot value, $Res Function(_QueueSnapshot) _then) = __$QueueSnapshotCopyWithImpl;
@override @useResult
$Res call({
 PlaybackSource source, bool isShuffleEnabled, PlaybackRepeatMode repeatMode, String? currentFingerprint, List<String> upNextFingerprints, List<String> rewoundFingerprints, String? nextSourceFingerprint, String? lastSourceFingerprint, List<String> historyFingerprints
});


@override $PlaybackSourceCopyWith<$Res> get source;

}
/// @nodoc
class __$QueueSnapshotCopyWithImpl<$Res>
    implements _$QueueSnapshotCopyWith<$Res> {
  __$QueueSnapshotCopyWithImpl(this._self, this._then);

  final _QueueSnapshot _self;
  final $Res Function(_QueueSnapshot) _then;

/// Create a copy of QueueSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? source = null,Object? isShuffleEnabled = null,Object? repeatMode = null,Object? currentFingerprint = freezed,Object? upNextFingerprints = null,Object? rewoundFingerprints = null,Object? nextSourceFingerprint = freezed,Object? lastSourceFingerprint = freezed,Object? historyFingerprints = null,}) {
  return _then(_QueueSnapshot(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as PlaybackSource,isShuffleEnabled: null == isShuffleEnabled ? _self.isShuffleEnabled : isShuffleEnabled // ignore: cast_nullable_to_non_nullable
as bool,repeatMode: null == repeatMode ? _self.repeatMode : repeatMode // ignore: cast_nullable_to_non_nullable
as PlaybackRepeatMode,currentFingerprint: freezed == currentFingerprint ? _self.currentFingerprint : currentFingerprint // ignore: cast_nullable_to_non_nullable
as String?,upNextFingerprints: null == upNextFingerprints ? _self._upNextFingerprints : upNextFingerprints // ignore: cast_nullable_to_non_nullable
as List<String>,rewoundFingerprints: null == rewoundFingerprints ? _self._rewoundFingerprints : rewoundFingerprints // ignore: cast_nullable_to_non_nullable
as List<String>,nextSourceFingerprint: freezed == nextSourceFingerprint ? _self.nextSourceFingerprint : nextSourceFingerprint // ignore: cast_nullable_to_non_nullable
as String?,lastSourceFingerprint: freezed == lastSourceFingerprint ? _self.lastSourceFingerprint : lastSourceFingerprint // ignore: cast_nullable_to_non_nullable
as String?,historyFingerprints: null == historyFingerprints ? _self._historyFingerprints : historyFingerprints // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of QueueSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaybackSourceCopyWith<$Res> get source {
  
  return $PlaybackSourceCopyWith<$Res>(_self.source, (value) {
    return _then(_self.copyWith(source: value));
  });
}
}

// dart format on
