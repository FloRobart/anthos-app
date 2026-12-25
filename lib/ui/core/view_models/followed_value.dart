import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A value the screens watch, that follows a stream of the data layer. It starts from the value
/// known at once: a screen never shows a loading state for a value already in memory.
class FollowedValueNotifier<T> extends Notifier<T> {
  FollowedValueNotifier({required this.readCurrent, required this.readChanges});

  final T Function(Ref ref) readCurrent;
  final Stream<T> Function(Ref ref) readChanges;

  @override
  T build() {
    final subscription = readChanges(ref).listen((value) => state = value);
    ref.onDispose(subscription.cancel);

    return readCurrent(ref);
  }
}

/// A provider of a value that follows a stream, starting from its current value.
NotifierProvider<FollowedValueNotifier<T>, T> followedValueProvider<T>({
  required T Function(Ref ref) current,
  required Stream<T> Function(Ref ref) changes,
}) {
  return NotifierProvider<FollowedValueNotifier<T>, T>(
    () => FollowedValueNotifier(readCurrent: current, readChanges: changes),
  );
}
