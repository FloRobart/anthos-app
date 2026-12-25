// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'playback_source.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlaybackSource {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaybackSource);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PlaybackSource()';
}


}

/// @nodoc
class $PlaybackSourceCopyWith<$Res>  {
$PlaybackSourceCopyWith(PlaybackSource _, $Res Function(PlaybackSource) __);
}


/// Adds pattern-matching-related methods to [PlaybackSource].
extension PlaybackSourcePatterns on PlaybackSource {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LibraryPlaybackSource value)?  library,TResult Function( PlaylistPlaybackSource value)?  playlist,TResult Function( AlbumPlaybackSource value)?  album,TResult Function( ArtistPlaybackSource value)?  artist,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LibraryPlaybackSource() when library != null:
return library(_that);case PlaylistPlaybackSource() when playlist != null:
return playlist(_that);case AlbumPlaybackSource() when album != null:
return album(_that);case ArtistPlaybackSource() when artist != null:
return artist(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LibraryPlaybackSource value)  library,required TResult Function( PlaylistPlaybackSource value)  playlist,required TResult Function( AlbumPlaybackSource value)  album,required TResult Function( ArtistPlaybackSource value)  artist,}){
final _that = this;
switch (_that) {
case LibraryPlaybackSource():
return library(_that);case PlaylistPlaybackSource():
return playlist(_that);case AlbumPlaybackSource():
return album(_that);case ArtistPlaybackSource():
return artist(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LibraryPlaybackSource value)?  library,TResult? Function( PlaylistPlaybackSource value)?  playlist,TResult? Function( AlbumPlaybackSource value)?  album,TResult? Function( ArtistPlaybackSource value)?  artist,}){
final _that = this;
switch (_that) {
case LibraryPlaybackSource() when library != null:
return library(_that);case PlaylistPlaybackSource() when playlist != null:
return playlist(_that);case AlbumPlaybackSource() when album != null:
return album(_that);case ArtistPlaybackSource() when artist != null:
return artist(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  library,TResult Function( String playlistId)?  playlist,TResult Function( String albumKey)?  album,TResult Function( String artistKey)?  artist,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LibraryPlaybackSource() when library != null:
return library();case PlaylistPlaybackSource() when playlist != null:
return playlist(_that.playlistId);case AlbumPlaybackSource() when album != null:
return album(_that.albumKey);case ArtistPlaybackSource() when artist != null:
return artist(_that.artistKey);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  library,required TResult Function( String playlistId)  playlist,required TResult Function( String albumKey)  album,required TResult Function( String artistKey)  artist,}) {final _that = this;
switch (_that) {
case LibraryPlaybackSource():
return library();case PlaylistPlaybackSource():
return playlist(_that.playlistId);case AlbumPlaybackSource():
return album(_that.albumKey);case ArtistPlaybackSource():
return artist(_that.artistKey);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  library,TResult? Function( String playlistId)?  playlist,TResult? Function( String albumKey)?  album,TResult? Function( String artistKey)?  artist,}) {final _that = this;
switch (_that) {
case LibraryPlaybackSource() when library != null:
return library();case PlaylistPlaybackSource() when playlist != null:
return playlist(_that.playlistId);case AlbumPlaybackSource() when album != null:
return album(_that.albumKey);case ArtistPlaybackSource() when artist != null:
return artist(_that.artistKey);case _:
  return null;

}
}

}

/// @nodoc


class LibraryPlaybackSource extends PlaybackSource {
  const LibraryPlaybackSource(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LibraryPlaybackSource);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PlaybackSource.library()';
}


}




/// @nodoc


class PlaylistPlaybackSource extends PlaybackSource {
  const PlaylistPlaybackSource(this.playlistId): super._();
  

 final  String playlistId;

/// Create a copy of PlaybackSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaylistPlaybackSourceCopyWith<PlaylistPlaybackSource> get copyWith => _$PlaylistPlaybackSourceCopyWithImpl<PlaylistPlaybackSource>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaylistPlaybackSource&&(identical(other.playlistId, playlistId) || other.playlistId == playlistId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,playlistId);
}

@override
String toString() {
    return 'PlaybackSource.playlist(playlistId: $playlistId)';
}


}

/// @nodoc
abstract mixin class $PlaylistPlaybackSourceCopyWith<$Res> implements $PlaybackSourceCopyWith<$Res> {
  factory $PlaylistPlaybackSourceCopyWith(PlaylistPlaybackSource value, $Res Function(PlaylistPlaybackSource) _then) = _$PlaylistPlaybackSourceCopyWithImpl;
@useResult
$Res call({
 String playlistId
});




}
/// @nodoc
class _$PlaylistPlaybackSourceCopyWithImpl<$Res>
    implements $PlaylistPlaybackSourceCopyWith<$Res> {
  _$PlaylistPlaybackSourceCopyWithImpl(this._self, this._then);

  final PlaylistPlaybackSource _self;
  final $Res Function(PlaylistPlaybackSource) _then;

/// Create a copy of PlaybackSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? playlistId = null,}) {
  return _then(PlaylistPlaybackSource(
null == playlistId ? _self.playlistId : playlistId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AlbumPlaybackSource extends PlaybackSource {
  const AlbumPlaybackSource(this.albumKey): super._();
  

 final  String albumKey;

/// Create a copy of PlaybackSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlbumPlaybackSourceCopyWith<AlbumPlaybackSource> get copyWith => _$AlbumPlaybackSourceCopyWithImpl<AlbumPlaybackSource>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AlbumPlaybackSource&&(identical(other.albumKey, albumKey) || other.albumKey == albumKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,albumKey);
}

@override
String toString() {
    return 'PlaybackSource.album(albumKey: $albumKey)';
}


}

/// @nodoc
abstract mixin class $AlbumPlaybackSourceCopyWith<$Res> implements $PlaybackSourceCopyWith<$Res> {
  factory $AlbumPlaybackSourceCopyWith(AlbumPlaybackSource value, $Res Function(AlbumPlaybackSource) _then) = _$AlbumPlaybackSourceCopyWithImpl;
@useResult
$Res call({
 String albumKey
});




}
/// @nodoc
class _$AlbumPlaybackSourceCopyWithImpl<$Res>
    implements $AlbumPlaybackSourceCopyWith<$Res> {
  _$AlbumPlaybackSourceCopyWithImpl(this._self, this._then);

  final AlbumPlaybackSource _self;
  final $Res Function(AlbumPlaybackSource) _then;

/// Create a copy of PlaybackSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? albumKey = null,}) {
  return _then(AlbumPlaybackSource(
null == albumKey ? _self.albumKey : albumKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ArtistPlaybackSource extends PlaybackSource {
  const ArtistPlaybackSource(this.artistKey): super._();
  

 final  String artistKey;

/// Create a copy of PlaybackSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ArtistPlaybackSourceCopyWith<ArtistPlaybackSource> get copyWith => _$ArtistPlaybackSourceCopyWithImpl<ArtistPlaybackSource>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ArtistPlaybackSource&&(identical(other.artistKey, artistKey) || other.artistKey == artistKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,artistKey);
}

@override
String toString() {
    return 'PlaybackSource.artist(artistKey: $artistKey)';
}


}

/// @nodoc
abstract mixin class $ArtistPlaybackSourceCopyWith<$Res> implements $PlaybackSourceCopyWith<$Res> {
  factory $ArtistPlaybackSourceCopyWith(ArtistPlaybackSource value, $Res Function(ArtistPlaybackSource) _then) = _$ArtistPlaybackSourceCopyWithImpl;
@useResult
$Res call({
 String artistKey
});




}
/// @nodoc
class _$ArtistPlaybackSourceCopyWithImpl<$Res>
    implements $ArtistPlaybackSourceCopyWith<$Res> {
  _$ArtistPlaybackSourceCopyWithImpl(this._self, this._then);

  final ArtistPlaybackSource _self;
  final $Res Function(ArtistPlaybackSource) _then;

/// Create a copy of PlaybackSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? artistKey = null,}) {
  return _then(ArtistPlaybackSource(
null == artistKey ? _self.artistKey : artistKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
