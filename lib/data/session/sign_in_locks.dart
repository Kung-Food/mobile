import 'dart:async';

/// Keeps what changes one sign-in from running beside another change of it,
/// whichever object does it. A sign-in is named by the key of its tokens.
class SignInLocks {
  final Map<String, Future<void>> _last = {};
  final Map<String, Future<Object?>> _renewals = {};
  final Map<String, int> _generations = {};
  final Map<String, int> _signedOutAt = {};
  int _sequence = 0;

  /// Runs [work] after all that was asked for the same sign-in before it.
  Future<T> runAlone<T>(String key, Future<T> Function() work) async {
    final before = _last[key];
    final done = Completer<void>();
    _last[key] = done.future;
    if (before != null) await before;
    try {
      return await work();
    } finally {
      done.complete();
    }
  }

  /// Gives everyone who asks while a renewal runs the outcome of that one.
  Future<T> shareRenewal<T>(String key, Future<T> Function() renew) async {
    final running = _renewals[key];
    if (running != null) return await running as T;
    final renewal = runAlone(key, renew);
    _renewals[key] = renewal;
    try {
      return await renewal;
    } finally {
      unawaited(_renewals.remove(key));
    }
  }

  /// A number that changes when a sign-in is replaced or signed out.
  int readGeneration(String key) => _generations[key] ?? 0;

  void advanceGeneration(String key) =>
      _generations[key] = readGeneration(key) + 1;

  /// Marks a moment, to ask later whether there was a sign-out since.
  int takeMark() => ++_sequence;

  void noteSignOut(String key) {
    _signedOutAt[key] = ++_sequence;
    advanceGeneration(key);
  }

  bool isSignedOutSince(String key, int mark) =>
      (_signedOutAt[key] ?? 0) > mark;

  /// Says whether any sign-in whose name starts with [start] was signed out
  /// since [mark].
  bool isAnySignedOutSince(String start, int mark) => _signedOutAt.entries.any(
    (entry) => entry.key.startsWith(start) && entry.value > mark,
  );
}
