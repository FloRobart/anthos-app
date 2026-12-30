import 'package:anthos_app/domain/models/tracks/track.dart';

/// The tracks the user selected in a list, to act on all of them at once.
class TrackSelection {
  TrackSelection({required this.tracks, required this.onToggle});

  /// The selected tracks, in the order the user selected them.
  final List<Track> tracks;

  /// Selects a track, or takes it out of the selection.
  final void Function(Track track) onToggle;

  late final Set<String> _fingerprints = {
    for (final track in tracks) track.fingerprint,
  };

  /// Whether the user is selecting: a tap on a track selects it instead of playing it.
  bool get isActive => tracks.isNotEmpty;

  bool contains(Track track) => _fingerprints.contains(track.fingerprint);
}
