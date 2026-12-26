// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transfer_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransferStatus {

/// The files of this device, sent to the server.
 TransferProgress get uploads;/// The files of the other devices, downloaded on this one.
 TransferProgress get downloads;/// Title of the track being transferred, null when none is.
 String? get currentTitle; bool get isCurrentUpload;/// Why the transfers wait, written for the user: no Wi-Fi, server full...
 String? get pauseReason;
/// Create a copy of TransferStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferStatusCopyWith<TransferStatus> get copyWith => _$TransferStatusCopyWithImpl<TransferStatus>(this as TransferStatus, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransferStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferStatus&&(identical(other.uploads, _this.uploads) || other.uploads == _this.uploads)&&(identical(other.downloads, _this.downloads) || other.downloads == _this.downloads)&&(identical(other.currentTitle, _this.currentTitle) || other.currentTitle == _this.currentTitle)&&(identical(other.isCurrentUpload, _this.isCurrentUpload) || other.isCurrentUpload == _this.isCurrentUpload)&&(identical(other.pauseReason, _this.pauseReason) || other.pauseReason == _this.pauseReason));
}


@override
int get hashCode {
  final _this = this as TransferStatus;
  return Object.hash(runtimeType,_this.uploads,_this.downloads,_this.currentTitle,_this.isCurrentUpload,_this.pauseReason);
}

@override
String toString() {
  final _this = this as TransferStatus;
  return 'TransferStatus(uploads: ${_this.uploads}, downloads: ${_this.downloads}, currentTitle: ${_this.currentTitle}, isCurrentUpload: ${_this.isCurrentUpload}, pauseReason: ${_this.pauseReason})';
}


}

/// @nodoc
abstract mixin class $TransferStatusCopyWith<$Res>  {
  factory $TransferStatusCopyWith(TransferStatus value, $Res Function(TransferStatus) _then) = _$TransferStatusCopyWithImpl;
@useResult
$Res call({
 TransferProgress uploads, TransferProgress downloads, String? currentTitle, bool isCurrentUpload, String? pauseReason
});


$TransferProgressCopyWith<$Res> get uploads;$TransferProgressCopyWith<$Res> get downloads;

}
/// @nodoc
class _$TransferStatusCopyWithImpl<$Res>
    implements $TransferStatusCopyWith<$Res> {
  _$TransferStatusCopyWithImpl(this._self, this._then);

  final TransferStatus _self;
  final $Res Function(TransferStatus) _then;

/// Create a copy of TransferStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uploads = null,Object? downloads = null,Object? currentTitle = freezed,Object? isCurrentUpload = null,Object? pauseReason = freezed,}) {
  return _then(TransferStatus(
uploads: null == uploads ? _self.uploads : uploads // ignore: cast_nullable_to_non_nullable
as TransferProgress,downloads: null == downloads ? _self.downloads : downloads // ignore: cast_nullable_to_non_nullable
as TransferProgress,currentTitle: freezed == currentTitle ? _self.currentTitle : currentTitle // ignore: cast_nullable_to_non_nullable
as String?,isCurrentUpload: null == isCurrentUpload ? _self.isCurrentUpload : isCurrentUpload // ignore: cast_nullable_to_non_nullable
as bool,pauseReason: freezed == pauseReason ? _self.pauseReason : pauseReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of TransferStatus
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransferProgressCopyWith<$Res> get uploads {
  
  return $TransferProgressCopyWith<$Res>(_self.uploads, (value) {
    return _then(_self.copyWith(uploads: value));
  });
}/// Create a copy of TransferStatus
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransferProgressCopyWith<$Res> get downloads {
  
  return $TransferProgressCopyWith<$Res>(_self.downloads, (value) {
    return _then(_self.copyWith(downloads: value));
  });
}
}


/// Adds pattern-matching-related methods to [TransferStatus].
extension TransferStatusPatterns on TransferStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferStatus value)  $default,){
final _that = this;
switch (_that) {
case _TransferStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferStatus value)?  $default,){
final _that = this;
switch (_that) {
case _TransferStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TransferProgress uploads,  TransferProgress downloads,  String? currentTitle,  bool isCurrentUpload,  String? pauseReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferStatus() when $default != null:
return $default(_that.uploads,_that.downloads,_that.currentTitle,_that.isCurrentUpload,_that.pauseReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TransferProgress uploads,  TransferProgress downloads,  String? currentTitle,  bool isCurrentUpload,  String? pauseReason)  $default,) {final _that = this;
switch (_that) {
case _TransferStatus():
return $default(_that.uploads,_that.downloads,_that.currentTitle,_that.isCurrentUpload,_that.pauseReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TransferProgress uploads,  TransferProgress downloads,  String? currentTitle,  bool isCurrentUpload,  String? pauseReason)?  $default,) {final _that = this;
switch (_that) {
case _TransferStatus() when $default != null:
return $default(_that.uploads,_that.downloads,_that.currentTitle,_that.isCurrentUpload,_that.pauseReason);case _:
  return null;

}
}

}

/// @nodoc


class _TransferStatus extends TransferStatus {
  const _TransferStatus({this.uploads = const TransferProgress(), this.downloads = const TransferProgress(), this.currentTitle, this.isCurrentUpload = false, this.pauseReason}): super._();
  

/// The files of this device, sent to the server.
@override@JsonKey() final  TransferProgress uploads;
/// The files of the other devices, downloaded on this one.
@override@JsonKey() final  TransferProgress downloads;
/// Title of the track being transferred, null when none is.
@override final  String? currentTitle;
@override@JsonKey() final  bool isCurrentUpload;
/// Why the transfers wait, written for the user: no Wi-Fi, server full...
@override final  String? pauseReason;

/// Create a copy of TransferStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferStatusCopyWith<_TransferStatus> get copyWith => __$TransferStatusCopyWithImpl<_TransferStatus>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferStatus&&(identical(other.uploads, uploads) || other.uploads == uploads)&&(identical(other.downloads, downloads) || other.downloads == downloads)&&(identical(other.currentTitle, currentTitle) || other.currentTitle == currentTitle)&&(identical(other.isCurrentUpload, isCurrentUpload) || other.isCurrentUpload == isCurrentUpload)&&(identical(other.pauseReason, pauseReason) || other.pauseReason == pauseReason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,uploads,downloads,currentTitle,isCurrentUpload,pauseReason);
}

@override
String toString() {
    return 'TransferStatus(uploads: $uploads, downloads: $downloads, currentTitle: $currentTitle, isCurrentUpload: $isCurrentUpload, pauseReason: $pauseReason)';
}


}

/// @nodoc
abstract mixin class _$TransferStatusCopyWith<$Res> implements $TransferStatusCopyWith<$Res> {
  factory _$TransferStatusCopyWith(_TransferStatus value, $Res Function(_TransferStatus) _then) = __$TransferStatusCopyWithImpl;
@override @useResult
$Res call({
 TransferProgress uploads, TransferProgress downloads, String? currentTitle, bool isCurrentUpload, String? pauseReason
});


@override $TransferProgressCopyWith<$Res> get uploads;@override $TransferProgressCopyWith<$Res> get downloads;

}
/// @nodoc
class __$TransferStatusCopyWithImpl<$Res>
    implements _$TransferStatusCopyWith<$Res> {
  __$TransferStatusCopyWithImpl(this._self, this._then);

  final _TransferStatus _self;
  final $Res Function(_TransferStatus) _then;

/// Create a copy of TransferStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uploads = null,Object? downloads = null,Object? currentTitle = freezed,Object? isCurrentUpload = null,Object? pauseReason = freezed,}) {
  return _then(_TransferStatus(
uploads: null == uploads ? _self.uploads : uploads // ignore: cast_nullable_to_non_nullable
as TransferProgress,downloads: null == downloads ? _self.downloads : downloads // ignore: cast_nullable_to_non_nullable
as TransferProgress,currentTitle: freezed == currentTitle ? _self.currentTitle : currentTitle // ignore: cast_nullable_to_non_nullable
as String?,isCurrentUpload: null == isCurrentUpload ? _self.isCurrentUpload : isCurrentUpload // ignore: cast_nullable_to_non_nullable
as bool,pauseReason: freezed == pauseReason ? _self.pauseReason : pauseReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of TransferStatus
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransferProgressCopyWith<$Res> get uploads {
  
  return $TransferProgressCopyWith<$Res>(_self.uploads, (value) {
    return _then(_self.copyWith(uploads: value));
  });
}/// Create a copy of TransferStatus
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransferProgressCopyWith<$Res> get downloads {
  
  return $TransferProgressCopyWith<$Res>(_self.downloads, (value) {
    return _then(_self.copyWith(downloads: value));
  });
}
}

// dart format on
