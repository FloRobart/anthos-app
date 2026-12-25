// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'track.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Track {

 String get fingerprint; String get title; String? get artist; String? get album; String? get albumArtist; String? get genre; int? get releaseYear; int? get trackNumber; int? get discNumber; Duration get duration; int get fileSize;/// Extension of the file, in lower case and without its dot: "mp3", "flac"...
 String get fileExtension;/// Where the file is on this device, null when only the server has it.
 String? get localPath; int get weightLevel;/// When the user last changed the frequency, on any device: the latest change wins.
 DateTime? get weightChangedAt; int get syncedPlayCount; int get pendingPlayCount; DateTime? get lastPlayedAt;/// Hidden by the user on one of its devices: out of the library and of the random playback.
 bool get isDeleted; DateTime? get deletionChangedAt; bool get isUploaded; bool get hasServerCover; bool get isKnownByServer;/// Number of changes the server has not received yet: 0 when it knows the track as it is.
 int get localRevision; DateTime get addedAt;
/// Create a copy of Track
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TrackCopyWith<Track> get copyWith => _$TrackCopyWithImpl<Track>(this as Track, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Track;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Track&&(identical(other.fingerprint, _this.fingerprint) || other.fingerprint == _this.fingerprint)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.artist, _this.artist) || other.artist == _this.artist)&&(identical(other.album, _this.album) || other.album == _this.album)&&(identical(other.albumArtist, _this.albumArtist) || other.albumArtist == _this.albumArtist)&&(identical(other.genre, _this.genre) || other.genre == _this.genre)&&(identical(other.releaseYear, _this.releaseYear) || other.releaseYear == _this.releaseYear)&&(identical(other.trackNumber, _this.trackNumber) || other.trackNumber == _this.trackNumber)&&(identical(other.discNumber, _this.discNumber) || other.discNumber == _this.discNumber)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.fileSize, _this.fileSize) || other.fileSize == _this.fileSize)&&(identical(other.fileExtension, _this.fileExtension) || other.fileExtension == _this.fileExtension)&&(identical(other.localPath, _this.localPath) || other.localPath == _this.localPath)&&(identical(other.weightLevel, _this.weightLevel) || other.weightLevel == _this.weightLevel)&&(identical(other.weightChangedAt, _this.weightChangedAt) || other.weightChangedAt == _this.weightChangedAt)&&(identical(other.syncedPlayCount, _this.syncedPlayCount) || other.syncedPlayCount == _this.syncedPlayCount)&&(identical(other.pendingPlayCount, _this.pendingPlayCount) || other.pendingPlayCount == _this.pendingPlayCount)&&(identical(other.lastPlayedAt, _this.lastPlayedAt) || other.lastPlayedAt == _this.lastPlayedAt)&&(identical(other.isDeleted, _this.isDeleted) || other.isDeleted == _this.isDeleted)&&(identical(other.deletionChangedAt, _this.deletionChangedAt) || other.deletionChangedAt == _this.deletionChangedAt)&&(identical(other.isUploaded, _this.isUploaded) || other.isUploaded == _this.isUploaded)&&(identical(other.hasServerCover, _this.hasServerCover) || other.hasServerCover == _this.hasServerCover)&&(identical(other.isKnownByServer, _this.isKnownByServer) || other.isKnownByServer == _this.isKnownByServer)&&(identical(other.localRevision, _this.localRevision) || other.localRevision == _this.localRevision)&&(identical(other.addedAt, _this.addedAt) || other.addedAt == _this.addedAt));
}


@override
int get hashCode {
  final _this = this as Track;
  return Object.hashAll([runtimeType,_this.fingerprint,_this.title,_this.artist,_this.album,_this.albumArtist,_this.genre,_this.releaseYear,_this.trackNumber,_this.discNumber,_this.duration,_this.fileSize,_this.fileExtension,_this.localPath,_this.weightLevel,_this.weightChangedAt,_this.syncedPlayCount,_this.pendingPlayCount,_this.lastPlayedAt,_this.isDeleted,_this.deletionChangedAt,_this.isUploaded,_this.hasServerCover,_this.isKnownByServer,_this.localRevision,_this.addedAt]);
}

@override
String toString() {
  final _this = this as Track;
  return 'Track(fingerprint: ${_this.fingerprint}, title: ${_this.title}, artist: ${_this.artist}, album: ${_this.album}, albumArtist: ${_this.albumArtist}, genre: ${_this.genre}, releaseYear: ${_this.releaseYear}, trackNumber: ${_this.trackNumber}, discNumber: ${_this.discNumber}, duration: ${_this.duration}, fileSize: ${_this.fileSize}, fileExtension: ${_this.fileExtension}, localPath: ${_this.localPath}, weightLevel: ${_this.weightLevel}, weightChangedAt: ${_this.weightChangedAt}, syncedPlayCount: ${_this.syncedPlayCount}, pendingPlayCount: ${_this.pendingPlayCount}, lastPlayedAt: ${_this.lastPlayedAt}, isDeleted: ${_this.isDeleted}, deletionChangedAt: ${_this.deletionChangedAt}, isUploaded: ${_this.isUploaded}, hasServerCover: ${_this.hasServerCover}, isKnownByServer: ${_this.isKnownByServer}, localRevision: ${_this.localRevision}, addedAt: ${_this.addedAt})';
}


}

/// @nodoc
abstract mixin class $TrackCopyWith<$Res>  {
  factory $TrackCopyWith(Track value, $Res Function(Track) _then) = _$TrackCopyWithImpl;
@useResult
$Res call({
 String fingerprint, String title, String? artist, String? album, String? albumArtist, String? genre, int? releaseYear, int? trackNumber, int? discNumber, Duration duration, int fileSize, String fileExtension, String? localPath, int weightLevel, DateTime? weightChangedAt, int syncedPlayCount, int pendingPlayCount, DateTime? lastPlayedAt, bool isDeleted, DateTime? deletionChangedAt, bool isUploaded, bool hasServerCover, bool isKnownByServer, int localRevision, DateTime addedAt
});




}
/// @nodoc
class _$TrackCopyWithImpl<$Res>
    implements $TrackCopyWith<$Res> {
  _$TrackCopyWithImpl(this._self, this._then);

  final Track _self;
  final $Res Function(Track) _then;

/// Create a copy of Track
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fingerprint = null,Object? title = null,Object? artist = freezed,Object? album = freezed,Object? albumArtist = freezed,Object? genre = freezed,Object? releaseYear = freezed,Object? trackNumber = freezed,Object? discNumber = freezed,Object? duration = null,Object? fileSize = null,Object? fileExtension = null,Object? localPath = freezed,Object? weightLevel = null,Object? weightChangedAt = freezed,Object? syncedPlayCount = null,Object? pendingPlayCount = null,Object? lastPlayedAt = freezed,Object? isDeleted = null,Object? deletionChangedAt = freezed,Object? isUploaded = null,Object? hasServerCover = null,Object? isKnownByServer = null,Object? localRevision = null,Object? addedAt = null,}) {
  return _then(Track(
fingerprint: null == fingerprint ? _self.fingerprint : fingerprint // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,artist: freezed == artist ? _self.artist : artist // ignore: cast_nullable_to_non_nullable
as String?,album: freezed == album ? _self.album : album // ignore: cast_nullable_to_non_nullable
as String?,albumArtist: freezed == albumArtist ? _self.albumArtist : albumArtist // ignore: cast_nullable_to_non_nullable
as String?,genre: freezed == genre ? _self.genre : genre // ignore: cast_nullable_to_non_nullable
as String?,releaseYear: freezed == releaseYear ? _self.releaseYear : releaseYear // ignore: cast_nullable_to_non_nullable
as int?,trackNumber: freezed == trackNumber ? _self.trackNumber : trackNumber // ignore: cast_nullable_to_non_nullable
as int?,discNumber: freezed == discNumber ? _self.discNumber : discNumber // ignore: cast_nullable_to_non_nullable
as int?,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration,fileSize: null == fileSize ? _self.fileSize : fileSize // ignore: cast_nullable_to_non_nullable
as int,fileExtension: null == fileExtension ? _self.fileExtension : fileExtension // ignore: cast_nullable_to_non_nullable
as String,localPath: freezed == localPath ? _self.localPath : localPath // ignore: cast_nullable_to_non_nullable
as String?,weightLevel: null == weightLevel ? _self.weightLevel : weightLevel // ignore: cast_nullable_to_non_nullable
as int,weightChangedAt: freezed == weightChangedAt ? _self.weightChangedAt : weightChangedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,syncedPlayCount: null == syncedPlayCount ? _self.syncedPlayCount : syncedPlayCount // ignore: cast_nullable_to_non_nullable
as int,pendingPlayCount: null == pendingPlayCount ? _self.pendingPlayCount : pendingPlayCount // ignore: cast_nullable_to_non_nullable
as int,lastPlayedAt: freezed == lastPlayedAt ? _self.lastPlayedAt : lastPlayedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,deletionChangedAt: freezed == deletionChangedAt ? _self.deletionChangedAt : deletionChangedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isUploaded: null == isUploaded ? _self.isUploaded : isUploaded // ignore: cast_nullable_to_non_nullable
as bool,hasServerCover: null == hasServerCover ? _self.hasServerCover : hasServerCover // ignore: cast_nullable_to_non_nullable
as bool,isKnownByServer: null == isKnownByServer ? _self.isKnownByServer : isKnownByServer // ignore: cast_nullable_to_non_nullable
as bool,localRevision: null == localRevision ? _self.localRevision : localRevision // ignore: cast_nullable_to_non_nullable
as int,addedAt: null == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Track].
extension TrackPatterns on Track {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Track value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Track() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Track value)  $default,){
final _that = this;
switch (_that) {
case _Track():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Track value)?  $default,){
final _that = this;
switch (_that) {
case _Track() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fingerprint,  String title,  String? artist,  String? album,  String? albumArtist,  String? genre,  int? releaseYear,  int? trackNumber,  int? discNumber,  Duration duration,  int fileSize,  String fileExtension,  String? localPath,  int weightLevel,  DateTime? weightChangedAt,  int syncedPlayCount,  int pendingPlayCount,  DateTime? lastPlayedAt,  bool isDeleted,  DateTime? deletionChangedAt,  bool isUploaded,  bool hasServerCover,  bool isKnownByServer,  int localRevision,  DateTime addedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Track() when $default != null:
return $default(_that.fingerprint,_that.title,_that.artist,_that.album,_that.albumArtist,_that.genre,_that.releaseYear,_that.trackNumber,_that.discNumber,_that.duration,_that.fileSize,_that.fileExtension,_that.localPath,_that.weightLevel,_that.weightChangedAt,_that.syncedPlayCount,_that.pendingPlayCount,_that.lastPlayedAt,_that.isDeleted,_that.deletionChangedAt,_that.isUploaded,_that.hasServerCover,_that.isKnownByServer,_that.localRevision,_that.addedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fingerprint,  String title,  String? artist,  String? album,  String? albumArtist,  String? genre,  int? releaseYear,  int? trackNumber,  int? discNumber,  Duration duration,  int fileSize,  String fileExtension,  String? localPath,  int weightLevel,  DateTime? weightChangedAt,  int syncedPlayCount,  int pendingPlayCount,  DateTime? lastPlayedAt,  bool isDeleted,  DateTime? deletionChangedAt,  bool isUploaded,  bool hasServerCover,  bool isKnownByServer,  int localRevision,  DateTime addedAt)  $default,) {final _that = this;
switch (_that) {
case _Track():
return $default(_that.fingerprint,_that.title,_that.artist,_that.album,_that.albumArtist,_that.genre,_that.releaseYear,_that.trackNumber,_that.discNumber,_that.duration,_that.fileSize,_that.fileExtension,_that.localPath,_that.weightLevel,_that.weightChangedAt,_that.syncedPlayCount,_that.pendingPlayCount,_that.lastPlayedAt,_that.isDeleted,_that.deletionChangedAt,_that.isUploaded,_that.hasServerCover,_that.isKnownByServer,_that.localRevision,_that.addedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fingerprint,  String title,  String? artist,  String? album,  String? albumArtist,  String? genre,  int? releaseYear,  int? trackNumber,  int? discNumber,  Duration duration,  int fileSize,  String fileExtension,  String? localPath,  int weightLevel,  DateTime? weightChangedAt,  int syncedPlayCount,  int pendingPlayCount,  DateTime? lastPlayedAt,  bool isDeleted,  DateTime? deletionChangedAt,  bool isUploaded,  bool hasServerCover,  bool isKnownByServer,  int localRevision,  DateTime addedAt)?  $default,) {final _that = this;
switch (_that) {
case _Track() when $default != null:
return $default(_that.fingerprint,_that.title,_that.artist,_that.album,_that.albumArtist,_that.genre,_that.releaseYear,_that.trackNumber,_that.discNumber,_that.duration,_that.fileSize,_that.fileExtension,_that.localPath,_that.weightLevel,_that.weightChangedAt,_that.syncedPlayCount,_that.pendingPlayCount,_that.lastPlayedAt,_that.isDeleted,_that.deletionChangedAt,_that.isUploaded,_that.hasServerCover,_that.isKnownByServer,_that.localRevision,_that.addedAt);case _:
  return null;

}
}

}

/// @nodoc


class _Track extends Track {
  const _Track({required this.fingerprint, required this.title, this.artist, this.album, this.albumArtist, this.genre, this.releaseYear, this.trackNumber, this.discNumber, required this.duration, required this.fileSize, required this.fileExtension, this.localPath, this.weightLevel = WeightLevel.neutral, this.weightChangedAt, this.syncedPlayCount = 0, this.pendingPlayCount = 0, this.lastPlayedAt, this.isDeleted = false, this.deletionChangedAt, this.isUploaded = false, this.hasServerCover = false, this.isKnownByServer = false, this.localRevision = 0, required this.addedAt}): super._();
  

@override final  String fingerprint;
@override final  String title;
@override final  String? artist;
@override final  String? album;
@override final  String? albumArtist;
@override final  String? genre;
@override final  int? releaseYear;
@override final  int? trackNumber;
@override final  int? discNumber;
@override final  Duration duration;
@override final  int fileSize;
/// Extension of the file, in lower case and without its dot: "mp3", "flac"...
@override final  String fileExtension;
/// Where the file is on this device, null when only the server has it.
@override final  String? localPath;
@override@JsonKey() final  int weightLevel;
/// When the user last changed the frequency, on any device: the latest change wins.
@override final  DateTime? weightChangedAt;
@override@JsonKey() final  int syncedPlayCount;
@override@JsonKey() final  int pendingPlayCount;
@override final  DateTime? lastPlayedAt;
/// Hidden by the user on one of its devices: out of the library and of the random playback.
@override@JsonKey() final  bool isDeleted;
@override final  DateTime? deletionChangedAt;
@override@JsonKey() final  bool isUploaded;
@override@JsonKey() final  bool hasServerCover;
@override@JsonKey() final  bool isKnownByServer;
/// Number of changes the server has not received yet: 0 when it knows the track as it is.
@override@JsonKey() final  int localRevision;
@override final  DateTime addedAt;

/// Create a copy of Track
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TrackCopyWith<_Track> get copyWith => __$TrackCopyWithImpl<_Track>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Track&&(identical(other.fingerprint, fingerprint) || other.fingerprint == fingerprint)&&(identical(other.title, title) || other.title == title)&&(identical(other.artist, artist) || other.artist == artist)&&(identical(other.album, album) || other.album == album)&&(identical(other.albumArtist, albumArtist) || other.albumArtist == albumArtist)&&(identical(other.genre, genre) || other.genre == genre)&&(identical(other.releaseYear, releaseYear) || other.releaseYear == releaseYear)&&(identical(other.trackNumber, trackNumber) || other.trackNumber == trackNumber)&&(identical(other.discNumber, discNumber) || other.discNumber == discNumber)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.fileSize, fileSize) || other.fileSize == fileSize)&&(identical(other.fileExtension, fileExtension) || other.fileExtension == fileExtension)&&(identical(other.localPath, localPath) || other.localPath == localPath)&&(identical(other.weightLevel, weightLevel) || other.weightLevel == weightLevel)&&(identical(other.weightChangedAt, weightChangedAt) || other.weightChangedAt == weightChangedAt)&&(identical(other.syncedPlayCount, syncedPlayCount) || other.syncedPlayCount == syncedPlayCount)&&(identical(other.pendingPlayCount, pendingPlayCount) || other.pendingPlayCount == pendingPlayCount)&&(identical(other.lastPlayedAt, lastPlayedAt) || other.lastPlayedAt == lastPlayedAt)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.deletionChangedAt, deletionChangedAt) || other.deletionChangedAt == deletionChangedAt)&&(identical(other.isUploaded, isUploaded) || other.isUploaded == isUploaded)&&(identical(other.hasServerCover, hasServerCover) || other.hasServerCover == hasServerCover)&&(identical(other.isKnownByServer, isKnownByServer) || other.isKnownByServer == isKnownByServer)&&(identical(other.localRevision, localRevision) || other.localRevision == localRevision)&&(identical(other.addedAt, addedAt) || other.addedAt == addedAt));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,fingerprint,title,artist,album,albumArtist,genre,releaseYear,trackNumber,discNumber,duration,fileSize,fileExtension,localPath,weightLevel,weightChangedAt,syncedPlayCount,pendingPlayCount,lastPlayedAt,isDeleted,deletionChangedAt,isUploaded,hasServerCover,isKnownByServer,localRevision,addedAt]);
}

@override
String toString() {
    return 'Track(fingerprint: $fingerprint, title: $title, artist: $artist, album: $album, albumArtist: $albumArtist, genre: $genre, releaseYear: $releaseYear, trackNumber: $trackNumber, discNumber: $discNumber, duration: $duration, fileSize: $fileSize, fileExtension: $fileExtension, localPath: $localPath, weightLevel: $weightLevel, weightChangedAt: $weightChangedAt, syncedPlayCount: $syncedPlayCount, pendingPlayCount: $pendingPlayCount, lastPlayedAt: $lastPlayedAt, isDeleted: $isDeleted, deletionChangedAt: $deletionChangedAt, isUploaded: $isUploaded, hasServerCover: $hasServerCover, isKnownByServer: $isKnownByServer, localRevision: $localRevision, addedAt: $addedAt)';
}


}

/// @nodoc
abstract mixin class _$TrackCopyWith<$Res> implements $TrackCopyWith<$Res> {
  factory _$TrackCopyWith(_Track value, $Res Function(_Track) _then) = __$TrackCopyWithImpl;
@override @useResult
$Res call({
 String fingerprint, String title, String? artist, String? album, String? albumArtist, String? genre, int? releaseYear, int? trackNumber, int? discNumber, Duration duration, int fileSize, String fileExtension, String? localPath, int weightLevel, DateTime? weightChangedAt, int syncedPlayCount, int pendingPlayCount, DateTime? lastPlayedAt, bool isDeleted, DateTime? deletionChangedAt, bool isUploaded, bool hasServerCover, bool isKnownByServer, int localRevision, DateTime addedAt
});




}
/// @nodoc
class __$TrackCopyWithImpl<$Res>
    implements _$TrackCopyWith<$Res> {
  __$TrackCopyWithImpl(this._self, this._then);

  final _Track _self;
  final $Res Function(_Track) _then;

/// Create a copy of Track
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fingerprint = null,Object? title = null,Object? artist = freezed,Object? album = freezed,Object? albumArtist = freezed,Object? genre = freezed,Object? releaseYear = freezed,Object? trackNumber = freezed,Object? discNumber = freezed,Object? duration = null,Object? fileSize = null,Object? fileExtension = null,Object? localPath = freezed,Object? weightLevel = null,Object? weightChangedAt = freezed,Object? syncedPlayCount = null,Object? pendingPlayCount = null,Object? lastPlayedAt = freezed,Object? isDeleted = null,Object? deletionChangedAt = freezed,Object? isUploaded = null,Object? hasServerCover = null,Object? isKnownByServer = null,Object? localRevision = null,Object? addedAt = null,}) {
  return _then(_Track(
fingerprint: null == fingerprint ? _self.fingerprint : fingerprint // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,artist: freezed == artist ? _self.artist : artist // ignore: cast_nullable_to_non_nullable
as String?,album: freezed == album ? _self.album : album // ignore: cast_nullable_to_non_nullable
as String?,albumArtist: freezed == albumArtist ? _self.albumArtist : albumArtist // ignore: cast_nullable_to_non_nullable
as String?,genre: freezed == genre ? _self.genre : genre // ignore: cast_nullable_to_non_nullable
as String?,releaseYear: freezed == releaseYear ? _self.releaseYear : releaseYear // ignore: cast_nullable_to_non_nullable
as int?,trackNumber: freezed == trackNumber ? _self.trackNumber : trackNumber // ignore: cast_nullable_to_non_nullable
as int?,discNumber: freezed == discNumber ? _self.discNumber : discNumber // ignore: cast_nullable_to_non_nullable
as int?,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration,fileSize: null == fileSize ? _self.fileSize : fileSize // ignore: cast_nullable_to_non_nullable
as int,fileExtension: null == fileExtension ? _self.fileExtension : fileExtension // ignore: cast_nullable_to_non_nullable
as String,localPath: freezed == localPath ? _self.localPath : localPath // ignore: cast_nullable_to_non_nullable
as String?,weightLevel: null == weightLevel ? _self.weightLevel : weightLevel // ignore: cast_nullable_to_non_nullable
as int,weightChangedAt: freezed == weightChangedAt ? _self.weightChangedAt : weightChangedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,syncedPlayCount: null == syncedPlayCount ? _self.syncedPlayCount : syncedPlayCount // ignore: cast_nullable_to_non_nullable
as int,pendingPlayCount: null == pendingPlayCount ? _self.pendingPlayCount : pendingPlayCount // ignore: cast_nullable_to_non_nullable
as int,lastPlayedAt: freezed == lastPlayedAt ? _self.lastPlayedAt : lastPlayedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,deletionChangedAt: freezed == deletionChangedAt ? _self.deletionChangedAt : deletionChangedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isUploaded: null == isUploaded ? _self.isUploaded : isUploaded // ignore: cast_nullable_to_non_nullable
as bool,hasServerCover: null == hasServerCover ? _self.hasServerCover : hasServerCover // ignore: cast_nullable_to_non_nullable
as bool,isKnownByServer: null == isKnownByServer ? _self.isKnownByServer : isKnownByServer // ignore: cast_nullable_to_non_nullable
as bool,localRevision: null == localRevision ? _self.localRevision : localRevision // ignore: cast_nullable_to_non_nullable
as int,addedAt: null == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
