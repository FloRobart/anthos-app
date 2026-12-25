// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppSettings {

/// Time during which a track fades out while the next one fades in. Zero: no crossfade.
 Duration get crossfade; bool get isEqualizerEnabled; List<double> get equalizerGains; bool get isUploadEnabled; bool get isDownloadEnabled;/// Whether the music files are transferred over the mobile data, not only over Wi-Fi.
 bool get areMeteredTransfersAllowed;/// Folders of the computer holding music. Null until the user chooses: the music folder of
/// the system is scanned then.
 List<String>? get musicFolders; TrackSort get trackSort;
/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSettingsCopyWith<AppSettings> get copyWith => _$AppSettingsCopyWithImpl<AppSettings>(this as AppSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSettings&&(identical(other.crossfade, _this.crossfade) || other.crossfade == _this.crossfade)&&(identical(other.isEqualizerEnabled, _this.isEqualizerEnabled) || other.isEqualizerEnabled == _this.isEqualizerEnabled)&&const DeepCollectionEquality().equals(other.equalizerGains, _this.equalizerGains)&&(identical(other.isUploadEnabled, _this.isUploadEnabled) || other.isUploadEnabled == _this.isUploadEnabled)&&(identical(other.isDownloadEnabled, _this.isDownloadEnabled) || other.isDownloadEnabled == _this.isDownloadEnabled)&&(identical(other.areMeteredTransfersAllowed, _this.areMeteredTransfersAllowed) || other.areMeteredTransfersAllowed == _this.areMeteredTransfersAllowed)&&const DeepCollectionEquality().equals(other.musicFolders, _this.musicFolders)&&(identical(other.trackSort, _this.trackSort) || other.trackSort == _this.trackSort));
}


@override
int get hashCode {
  final _this = this as AppSettings;
  return Object.hash(runtimeType,_this.crossfade,_this.isEqualizerEnabled,const DeepCollectionEquality().hash(_this.equalizerGains),_this.isUploadEnabled,_this.isDownloadEnabled,_this.areMeteredTransfersAllowed,const DeepCollectionEquality().hash(_this.musicFolders),_this.trackSort);
}

@override
String toString() {
  final _this = this as AppSettings;
  return 'AppSettings(crossfade: ${_this.crossfade}, isEqualizerEnabled: ${_this.isEqualizerEnabled}, equalizerGains: ${_this.equalizerGains}, isUploadEnabled: ${_this.isUploadEnabled}, isDownloadEnabled: ${_this.isDownloadEnabled}, areMeteredTransfersAllowed: ${_this.areMeteredTransfersAllowed}, musicFolders: ${_this.musicFolders}, trackSort: ${_this.trackSort})';
}


}

/// @nodoc
abstract mixin class $AppSettingsCopyWith<$Res>  {
  factory $AppSettingsCopyWith(AppSettings value, $Res Function(AppSettings) _then) = _$AppSettingsCopyWithImpl;
@useResult
$Res call({
 Duration crossfade, bool isEqualizerEnabled, List<double> equalizerGains, bool isUploadEnabled, bool isDownloadEnabled, bool areMeteredTransfersAllowed, List<String>? musicFolders, TrackSort trackSort
});




}
/// @nodoc
class _$AppSettingsCopyWithImpl<$Res>
    implements $AppSettingsCopyWith<$Res> {
  _$AppSettingsCopyWithImpl(this._self, this._then);

  final AppSettings _self;
  final $Res Function(AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? crossfade = null,Object? isEqualizerEnabled = null,Object? equalizerGains = null,Object? isUploadEnabled = null,Object? isDownloadEnabled = null,Object? areMeteredTransfersAllowed = null,Object? musicFolders = freezed,Object? trackSort = null,}) {
  return _then(AppSettings(
crossfade: null == crossfade ? _self.crossfade : crossfade // ignore: cast_nullable_to_non_nullable
as Duration,isEqualizerEnabled: null == isEqualizerEnabled ? _self.isEqualizerEnabled : isEqualizerEnabled // ignore: cast_nullable_to_non_nullable
as bool,equalizerGains: null == equalizerGains ? _self.equalizerGains : equalizerGains // ignore: cast_nullable_to_non_nullable
as List<double>,isUploadEnabled: null == isUploadEnabled ? _self.isUploadEnabled : isUploadEnabled // ignore: cast_nullable_to_non_nullable
as bool,isDownloadEnabled: null == isDownloadEnabled ? _self.isDownloadEnabled : isDownloadEnabled // ignore: cast_nullable_to_non_nullable
as bool,areMeteredTransfersAllowed: null == areMeteredTransfersAllowed ? _self.areMeteredTransfersAllowed : areMeteredTransfersAllowed // ignore: cast_nullable_to_non_nullable
as bool,musicFolders: freezed == musicFolders ? _self.musicFolders : musicFolders // ignore: cast_nullable_to_non_nullable
as List<String>?,trackSort: null == trackSort ? _self.trackSort : trackSort // ignore: cast_nullable_to_non_nullable
as TrackSort,
  ));
}

}


/// Adds pattern-matching-related methods to [AppSettings].
extension AppSettingsPatterns on AppSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppSettings value)  $default,){
final _that = this;
switch (_that) {
case _AppSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppSettings value)?  $default,){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Duration crossfade,  bool isEqualizerEnabled,  List<double> equalizerGains,  bool isUploadEnabled,  bool isDownloadEnabled,  bool areMeteredTransfersAllowed,  List<String>? musicFolders,  TrackSort trackSort)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.crossfade,_that.isEqualizerEnabled,_that.equalizerGains,_that.isUploadEnabled,_that.isDownloadEnabled,_that.areMeteredTransfersAllowed,_that.musicFolders,_that.trackSort);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Duration crossfade,  bool isEqualizerEnabled,  List<double> equalizerGains,  bool isUploadEnabled,  bool isDownloadEnabled,  bool areMeteredTransfersAllowed,  List<String>? musicFolders,  TrackSort trackSort)  $default,) {final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that.crossfade,_that.isEqualizerEnabled,_that.equalizerGains,_that.isUploadEnabled,_that.isDownloadEnabled,_that.areMeteredTransfersAllowed,_that.musicFolders,_that.trackSort);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Duration crossfade,  bool isEqualizerEnabled,  List<double> equalizerGains,  bool isUploadEnabled,  bool isDownloadEnabled,  bool areMeteredTransfersAllowed,  List<String>? musicFolders,  TrackSort trackSort)?  $default,) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.crossfade,_that.isEqualizerEnabled,_that.equalizerGains,_that.isUploadEnabled,_that.isDownloadEnabled,_that.areMeteredTransfersAllowed,_that.musicFolders,_that.trackSort);case _:
  return null;

}
}

}

/// @nodoc


class _AppSettings implements AppSettings {
  const _AppSettings({this.crossfade = Duration.zero, this.isEqualizerEnabled = false,  List<double> equalizerGains = const <double>[], this.isUploadEnabled = true, this.isDownloadEnabled = true, this.areMeteredTransfersAllowed = false,  List<String>? musicFolders, this.trackSort = TrackSort.title}): _equalizerGains = equalizerGains,_musicFolders = musicFolders;
  

/// Time during which a track fades out while the next one fades in. Zero: no crossfade.
@override@JsonKey() final  Duration crossfade;
@override@JsonKey() final  bool isEqualizerEnabled;
 final  List<double> _equalizerGains;
@override@JsonKey() List<double> get equalizerGains {
  if (_equalizerGains is EqualUnmodifiableListView) return _equalizerGains;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_equalizerGains);
}

@override@JsonKey() final  bool isUploadEnabled;
@override@JsonKey() final  bool isDownloadEnabled;
/// Whether the music files are transferred over the mobile data, not only over Wi-Fi.
@override@JsonKey() final  bool areMeteredTransfersAllowed;
/// Folders of the computer holding music. Null until the user chooses: the music folder of
/// the system is scanned then.
 final  List<String>? _musicFolders;
/// Folders of the computer holding music. Null until the user chooses: the music folder of
/// the system is scanned then.
@override List<String>? get musicFolders {
  final value = _musicFolders;
  if (value == null) return null;
  if (_musicFolders is EqualUnmodifiableListView) return _musicFolders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey() final  TrackSort trackSort;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSettingsCopyWith<_AppSettings> get copyWith => __$AppSettingsCopyWithImpl<_AppSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSettings&&(identical(other.crossfade, crossfade) || other.crossfade == crossfade)&&(identical(other.isEqualizerEnabled, isEqualizerEnabled) || other.isEqualizerEnabled == isEqualizerEnabled)&&const DeepCollectionEquality().equals(other.equalizerGains, _equalizerGains)&&(identical(other.isUploadEnabled, isUploadEnabled) || other.isUploadEnabled == isUploadEnabled)&&(identical(other.isDownloadEnabled, isDownloadEnabled) || other.isDownloadEnabled == isDownloadEnabled)&&(identical(other.areMeteredTransfersAllowed, areMeteredTransfersAllowed) || other.areMeteredTransfersAllowed == areMeteredTransfersAllowed)&&const DeepCollectionEquality().equals(other.musicFolders, _musicFolders)&&(identical(other.trackSort, trackSort) || other.trackSort == trackSort));
}


@override
int get hashCode {
    return Object.hash(runtimeType,crossfade,isEqualizerEnabled,const DeepCollectionEquality().hash(_equalizerGains),isUploadEnabled,isDownloadEnabled,areMeteredTransfersAllowed,const DeepCollectionEquality().hash(_musicFolders),trackSort);
}

@override
String toString() {
    return 'AppSettings(crossfade: $crossfade, isEqualizerEnabled: $isEqualizerEnabled, equalizerGains: $equalizerGains, isUploadEnabled: $isUploadEnabled, isDownloadEnabled: $isDownloadEnabled, areMeteredTransfersAllowed: $areMeteredTransfersAllowed, musicFolders: $musicFolders, trackSort: $trackSort)';
}


}

/// @nodoc
abstract mixin class _$AppSettingsCopyWith<$Res> implements $AppSettingsCopyWith<$Res> {
  factory _$AppSettingsCopyWith(_AppSettings value, $Res Function(_AppSettings) _then) = __$AppSettingsCopyWithImpl;
@override @useResult
$Res call({
 Duration crossfade, bool isEqualizerEnabled, List<double> equalizerGains, bool isUploadEnabled, bool isDownloadEnabled, bool areMeteredTransfersAllowed, List<String>? musicFolders, TrackSort trackSort
});




}
/// @nodoc
class __$AppSettingsCopyWithImpl<$Res>
    implements _$AppSettingsCopyWith<$Res> {
  __$AppSettingsCopyWithImpl(this._self, this._then);

  final _AppSettings _self;
  final $Res Function(_AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? crossfade = null,Object? isEqualizerEnabled = null,Object? equalizerGains = null,Object? isUploadEnabled = null,Object? isDownloadEnabled = null,Object? areMeteredTransfersAllowed = null,Object? musicFolders = freezed,Object? trackSort = null,}) {
  return _then(_AppSettings(
crossfade: null == crossfade ? _self.crossfade : crossfade // ignore: cast_nullable_to_non_nullable
as Duration,isEqualizerEnabled: null == isEqualizerEnabled ? _self.isEqualizerEnabled : isEqualizerEnabled // ignore: cast_nullable_to_non_nullable
as bool,equalizerGains: null == equalizerGains ? _self._equalizerGains : equalizerGains // ignore: cast_nullable_to_non_nullable
as List<double>,isUploadEnabled: null == isUploadEnabled ? _self.isUploadEnabled : isUploadEnabled // ignore: cast_nullable_to_non_nullable
as bool,isDownloadEnabled: null == isDownloadEnabled ? _self.isDownloadEnabled : isDownloadEnabled // ignore: cast_nullable_to_non_nullable
as bool,areMeteredTransfersAllowed: null == areMeteredTransfersAllowed ? _self.areMeteredTransfersAllowed : areMeteredTransfersAllowed // ignore: cast_nullable_to_non_nullable
as bool,musicFolders: freezed == musicFolders ? _self._musicFolders : musicFolders // ignore: cast_nullable_to_non_nullable
as List<String>?,trackSort: null == trackSort ? _self.trackSort : trackSort // ignore: cast_nullable_to_non_nullable
as TrackSort,
  ));
}


}

// dart format on
