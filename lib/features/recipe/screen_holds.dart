import 'dart:async';

import 'package:kung_food/features/shared/failure_report.dart';
import 'package:kung_food/platform/channel_screen_wake.dart';
import 'package:kung_food/platform/screen_wake.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'screen_holds.g.dart';

/// Gives the one count of who holds the screen on.
@Riverpod(keepAlive: true)
ScreenHolds screenHolds(Ref ref) => ScreenHolds(ref.watch(screenWakeProvider));

/// Keeps the screen on while anyone holds it, as two pages may at once.
class ScreenHolds {
  ScreenHolds(this._wake);

  final ScreenWake _wake;
  final Set<Object> _holders = {};

  /// Holds the screen on for [holder].
  void holdFor(Object holder) {
    if (_holders.add(holder) && _holders.length == 1) _ask(_wake.keepOn());
  }

  /// Lets go of [holder]'s hold.
  void releaseFor(Object holder) {
    if (_holders.remove(holder) && _holders.isEmpty) _ask(_wake.letSleep());
  }

  void _ask(Future<void> asked) =>
      unawaited(reportFailure(asked, doing: 'while holding the screen on'));
}
