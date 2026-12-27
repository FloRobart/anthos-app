// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'failed_transfer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FailedTransfer {

 Track get track; TransferFailure get failure;
/// Create a copy of FailedTransfer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FailedTransferCopyWith<FailedTransfer> get copyWith => _$FailedTransferCopyWithImpl<FailedTransfer>(this as FailedTransfer, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FailedTransfer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FailedTransfer&&(identical(other.track, _this.track) || other.track == _this.track)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as FailedTransfer;
  return Object.hash(runtimeType,_this.track,_this.failure);
}

@override
String toString() {
  final _this = this as FailedTransfer;
  return 'FailedTransfer(track: ${_this.track}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $FailedTransferCopyWith<$Res>  {
  factory $FailedTransferCopyWith(FailedTransfer value, $Res Function(FailedTransfer) _then) = _$FailedTransferCopyWithImpl;
@useResult
$Res call({
 Track track, TransferFailure failure
});


$TrackCopyWith<$Res> get track;

}
/// @nodoc
class _$FailedTransferCopyWithImpl<$Res>
    implements $FailedTransferCopyWith<$Res> {
  _$FailedTransferCopyWithImpl(this._self, this._then);

  final FailedTransfer _self;
  final $Res Function(FailedTransfer) _then;

/// Create a copy of FailedTransfer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? track = null,Object? failure = null,}) {
  return _then(FailedTransfer(
track: null == track ? _self.track : track // ignore: cast_nullable_to_non_nullable
as Track,failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as TransferFailure,
  ));
}
/// Create a copy of FailedTransfer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TrackCopyWith<$Res> get track {
  
  return $TrackCopyWith<$Res>(_self.track, (value) {
    return _then(_self.copyWith(track: value));
  });
}
}


/// Adds pattern-matching-related methods to [FailedTransfer].
extension FailedTransferPatterns on FailedTransfer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FailedTransfer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FailedTransfer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FailedTransfer value)  $default,){
final _that = this;
switch (_that) {
case _FailedTransfer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FailedTransfer value)?  $default,){
final _that = this;
switch (_that) {
case _FailedTransfer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Track track,  TransferFailure failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FailedTransfer() when $default != null:
return $default(_that.track,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Track track,  TransferFailure failure)  $default,) {final _that = this;
switch (_that) {
case _FailedTransfer():
return $default(_that.track,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Track track,  TransferFailure failure)?  $default,) {final _that = this;
switch (_that) {
case _FailedTransfer() when $default != null:
return $default(_that.track,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _FailedTransfer implements FailedTransfer {
  const _FailedTransfer({required this.track, required this.failure});
  

@override final  Track track;
@override final  TransferFailure failure;

/// Create a copy of FailedTransfer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FailedTransferCopyWith<_FailedTransfer> get copyWith => __$FailedTransferCopyWithImpl<_FailedTransfer>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FailedTransfer&&(identical(other.track, track) || other.track == track)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,track,failure);
}

@override
String toString() {
    return 'FailedTransfer(track: $track, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$FailedTransferCopyWith<$Res> implements $FailedTransferCopyWith<$Res> {
  factory _$FailedTransferCopyWith(_FailedTransfer value, $Res Function(_FailedTransfer) _then) = __$FailedTransferCopyWithImpl;
@override @useResult
$Res call({
 Track track, TransferFailure failure
});


@override $TrackCopyWith<$Res> get track;

}
/// @nodoc
class __$FailedTransferCopyWithImpl<$Res>
    implements _$FailedTransferCopyWith<$Res> {
  __$FailedTransferCopyWithImpl(this._self, this._then);

  final _FailedTransfer _self;
  final $Res Function(_FailedTransfer) _then;

/// Create a copy of FailedTransfer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? track = null,Object? failure = null,}) {
  return _then(_FailedTransfer(
track: null == track ? _self.track : track // ignore: cast_nullable_to_non_nullable
as Track,failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as TransferFailure,
  ));
}

/// Create a copy of FailedTransfer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TrackCopyWith<$Res> get track {
  
  return $TrackCopyWith<$Res>(_self.track, (value) {
    return _then(_self.copyWith(track: value));
  });
}
}

// dart format on
