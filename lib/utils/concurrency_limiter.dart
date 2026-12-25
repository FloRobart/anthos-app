import 'dart:async';
import 'dart:collection';

/// Runs at most [maximumRunning] tasks at the same time. The others wait, the latest one asked
/// first: for the covers of a list, the ones the user just scrolled to.
class ConcurrencyLimiter {
  ConcurrencyLimiter({required this.maximumRunning});

  final int maximumRunning;
  final Queue<Completer<void>> _waitingTasks = Queue();
  int _runningCount = 0;

  Future<T> run<T>(Future<T> Function() task) async {
    if (_runningCount >= maximumRunning) {
      final turn = Completer<void>();
      _waitingTasks.addLast(turn);
      await turn.future;
    }

    _runningCount++;
    try {
      return await task();
    } finally {
      _runningCount--;
      if (_waitingTasks.isNotEmpty) _waitingTasks.removeLast().complete();
    }
  }
}
