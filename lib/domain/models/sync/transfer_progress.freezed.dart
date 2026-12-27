// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transfer_progress.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransferProgress {

/// Whether the user allows these transfers, in the settings.
 bool get isEnabled;/// The files already transferred, during this launch or a former one.
 int get doneCount;/// The files still to transfer.
 int get remainingCount;/// The files that could not be transferred: refused by the server, too large or unreadable.
/// Counted among the remaining ones, they would keep them from ever reaching zero.
 List<FailedTransfer> get failedTransfers;
/// Create a copy of TransferProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferProgressCopyWith<TransferProgress> get copyWith => _$TransferProgressCopyWithImpl<TransferProgress>(this as TransferProgress, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransferProgress;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferProgress&&(identical(other.isEnabled, _this.isEnabled) || other.isEnabled == _this.isEnabled)&&(identical(other.doneCount, _this.doneCount) || other.doneCount == _this.doneCount)&&(identical(other.remainingCount, _this.remainingCount) || other.remainingCount == _this.remainingCount)&&const DeepCollectionEquality().equals(other.failedTransfers, _this.failedTransfers));
}


@override
int get hashCode {
  final _this = this as TransferProgress;
  return Object.hash(runtimeType,_this.isEnabled,_this.doneCount,_this.remainingCount,const DeepCollectionEquality().hash(_this.failedTransfers));
}

@override
String toString() {
  final _this = this as TransferProgress;
  return 'TransferProgress(isEnabled: ${_this.isEnabled}, doneCount: ${_this.doneCount}, remainingCount: ${_this.remainingCount}, failedTransfers: ${_this.failedTransfers})';
}


}

/// @nodoc
abstract mixin class $TransferProgressCopyWith<$Res>  {
  factory $TransferProgressCopyWith(TransferProgress value, $Res Function(TransferProgress) _then) = _$TransferProgressCopyWithImpl;
@useResult
$Res call({
 bool isEnabled, int doneCount, int remainingCount, List<FailedTransfer> failedTransfers
});




}
/// @nodoc
class _$TransferProgressCopyWithImpl<$Res>
    implements $TransferProgressCopyWith<$Res> {
  _$TransferProgressCopyWithImpl(this._self, this._then);

  final TransferProgress _self;
  final $Res Function(TransferProgress) _then;

/// Create a copy of TransferProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isEnabled = null,Object? doneCount = null,Object? remainingCount = null,Object? failedTransfers = null,}) {
  return _then(TransferProgress(
isEnabled: null == isEnabled ? _self.isEnabled : isEnabled // ignore: cast_nullable_to_non_nullable
as bool,doneCount: null == doneCount ? _self.doneCount : doneCount // ignore: cast_nullable_to_non_nullable
as int,remainingCount: null == remainingCount ? _self.remainingCount : remainingCount // ignore: cast_nullable_to_non_nullable
as int,failedTransfers: null == failedTransfers ? _self.failedTransfers : failedTransfers // ignore: cast_nullable_to_non_nullable
as List<FailedTransfer>,
  ));
}

}


/// Adds pattern-matching-related methods to [TransferProgress].
extension TransferProgressPatterns on TransferProgress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferProgress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferProgress value)  $default,){
final _that = this;
switch (_that) {
case _TransferProgress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferProgress value)?  $default,){
final _that = this;
switch (_that) {
case _TransferProgress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isEnabled,  int doneCount,  int remainingCount,  List<FailedTransfer> failedTransfers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferProgress() when $default != null:
return $default(_that.isEnabled,_that.doneCount,_that.remainingCount,_that.failedTransfers);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isEnabled,  int doneCount,  int remainingCount,  List<FailedTransfer> failedTransfers)  $default,) {final _that = this;
switch (_that) {
case _TransferProgress():
return $default(_that.isEnabled,_that.doneCount,_that.remainingCount,_that.failedTransfers);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isEnabled,  int doneCount,  int remainingCount,  List<FailedTransfer> failedTransfers)?  $default,) {final _that = this;
switch (_that) {
case _TransferProgress() when $default != null:
return $default(_that.isEnabled,_that.doneCount,_that.remainingCount,_that.failedTransfers);case _:
  return null;

}
}

}

/// @nodoc


class _TransferProgress extends TransferProgress {
  const _TransferProgress({this.isEnabled = true, this.doneCount = 0, this.remainingCount = 0,  List<FailedTransfer> failedTransfers = const <FailedTransfer>[]}): _failedTransfers = failedTransfers,super._();
  

/// Whether the user allows these transfers, in the settings.
@override@JsonKey() final  bool isEnabled;
/// The files already transferred, during this launch or a former one.
@override@JsonKey() final  int doneCount;
/// The files still to transfer.
@override@JsonKey() final  int remainingCount;
/// The files that could not be transferred: refused by the server, too large or unreadable.
/// Counted among the remaining ones, they would keep them from ever reaching zero.
 final  List<FailedTransfer> _failedTransfers;
/// The files that could not be transferred: refused by the server, too large or unreadable.
/// Counted among the remaining ones, they would keep them from ever reaching zero.
@override@JsonKey() List<FailedTransfer> get failedTransfers {
  if (_failedTransfers is EqualUnmodifiableListView) return _failedTransfers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_failedTransfers);
}


/// Create a copy of TransferProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferProgressCopyWith<_TransferProgress> get copyWith => __$TransferProgressCopyWithImpl<_TransferProgress>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferProgress&&(identical(other.isEnabled, isEnabled) || other.isEnabled == isEnabled)&&(identical(other.doneCount, doneCount) || other.doneCount == doneCount)&&(identical(other.remainingCount, remainingCount) || other.remainingCount == remainingCount)&&const DeepCollectionEquality().equals(other.failedTransfers, _failedTransfers));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isEnabled,doneCount,remainingCount,const DeepCollectionEquality().hash(_failedTransfers));
}

@override
String toString() {
    return 'TransferProgress(isEnabled: $isEnabled, doneCount: $doneCount, remainingCount: $remainingCount, failedTransfers: $failedTransfers)';
}


}

/// @nodoc
abstract mixin class _$TransferProgressCopyWith<$Res> implements $TransferProgressCopyWith<$Res> {
  factory _$TransferProgressCopyWith(_TransferProgress value, $Res Function(_TransferProgress) _then) = __$TransferProgressCopyWithImpl;
@override @useResult
$Res call({
 bool isEnabled, int doneCount, int remainingCount, List<FailedTransfer> failedTransfers
});




}
/// @nodoc
class __$TransferProgressCopyWithImpl<$Res>
    implements _$TransferProgressCopyWith<$Res> {
  __$TransferProgressCopyWithImpl(this._self, this._then);

  final _TransferProgress _self;
  final $Res Function(_TransferProgress) _then;

/// Create a copy of TransferProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isEnabled = null,Object? doneCount = null,Object? remainingCount = null,Object? failedTransfers = null,}) {
  return _then(_TransferProgress(
isEnabled: null == isEnabled ? _self.isEnabled : isEnabled // ignore: cast_nullable_to_non_nullable
as bool,doneCount: null == doneCount ? _self.doneCount : doneCount // ignore: cast_nullable_to_non_nullable
as int,remainingCount: null == remainingCount ? _self.remainingCount : remainingCount // ignore: cast_nullable_to_non_nullable
as int,failedTransfers: null == failedTransfers ? _self._failedTransfers : failedTransfers // ignore: cast_nullable_to_non_nullable
as List<FailedTransfer>,
  ));
}


}

// dart format on
