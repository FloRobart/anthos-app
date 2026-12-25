import 'dart:async';

import 'package:anthos_app/data/repositories/library/library_providers.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/data/services/auth/auth_manager.dart';
import 'package:anthos_app/domain/models/library/playable_library.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart';

/// Provides the [PlayableLibraryReader].
final playableLibraryReaderProvider = Provider<PlayableLibraryReader>((ref) {
  final reader = PlayableLibraryReader(
    store: ref.read(libraryStoreProvider),
    canStream: ref.read(authNotifierProvider) == AuthStatus.authenticated,
  );

  ref.listen(authNotifierProvider, (_, status) {
    reader.setCanStream(status == AuthStatus.authenticated);
  });
  ref.onDispose(reader.dispose);

  return reader;
});

/// Gives the library as the screens and the playback use it, at each change of the library or of
/// the session: the tracks of the server can be played only by a logged in user.
class PlayableLibraryReader {
  PlayableLibraryReader({required this.store, required bool canStream})
    : _current = PlayableLibrary(
        snapshot: store.snapshot,
        canStream: canStream,
      ) {
    _libraries = BehaviorSubject.seeded(_current);
    _subscription = store.snapshots.listen((_) => _publish());
  }

  final LibraryStore store;

  PlayableLibrary _current;
  late final BehaviorSubject<PlayableLibrary> _libraries;
  late final StreamSubscription<void> _subscription;

  /// The library as it is now, even when its change has not reached [changes] yet.
  PlayableLibrary get current {
    final snapshot = store.snapshot;
    if (identical(snapshot, _current.snapshot)) return _current;

    _current = PlayableLibrary(
      snapshot: snapshot,
      canStream: _current.canStream,
    );
    return _current;
  }

  /// The library at each change, starting with the current one.
  Stream<PlayableLibrary> get changes => _libraries.stream;

  void setCanStream(bool canStream) {
    if (canStream == current.canStream) return;

    _current = PlayableLibrary(snapshot: store.snapshot, canStream: canStream);
    _publish();
  }

  void dispose() {
    _subscription.cancel();
    _libraries.close();
  }

  void _publish() {
    final library = current;
    if (identical(library, _libraries.value)) return;

    _libraries.add(library);
  }
}
