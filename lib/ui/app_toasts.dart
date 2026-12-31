import 'package:flutter/widgets.dart';
import 'package:kung_food/ui/app_toast.dart';
import 'package:kung_food/ui/app_toasts_scope.dart';

/// The messages of the app, one at a time. A caller may take it before an
/// await and use it after, when its own widget is gone.
class AppToasts extends ChangeNotifier {
  /// What a person is told when work fails.
  static const didNotWork = 'That did not work. Try again.';

  AppToast? _current;
  double _bottomRoom = 0;
  int _lastId = 0;
  bool _isClosedForGood = false;

  static AppToasts of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppToastsScope>()!.toasts;

  AppToast? get current => _current;

  /// How much of the bottom of the screen a bar takes.
  double get bottomRoom => _bottomRoom;

  void say(String words) => _show(words);

  void fail(String words) => _show(words, isFailure: true);

  /// Offers to undo a change. [undo] answers with a sentence when it failed,
  /// and with null when it is done.
  void offerUndo(String words, Future<String?> Function() undo) =>
      _show(words, undo: undo);

  /// Takes the message away, if it is still the one shown.
  void close(AppToast toast) {
    if (_isClosedForGood || _current != toast) return;
    _current = null;
    notifyListeners();
  }

  /// Undoes what the message offers, once, and says how it went.
  Future<void> runUndo(AppToast toast) async {
    final undo = toast.undo;
    if (undo == null || _current != toast) return;
    close(toast);
    try {
      final problem = await undo();
      if (problem != null) {
        fail(problem);
      } else if (_current == null) {
        say('Undone.');
      }
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'kung_food',
          context: ErrorDescription('while undoing a change'),
        ),
      );
      fail(didNotWork);
    }
  }

  /// Keeps the messages above a bar at the bottom of this height.
  void reserveBottom(double height) {
    if (_isClosedForGood || _bottomRoom == height) return;
    _bottomRoom = height;
    notifyListeners();
  }

  @override
  void dispose() {
    _isClosedForGood = true;
    super.dispose();
  }

  /// Shows a message in place of the one before it.
  void _show(
    String words, {
    bool isFailure = false,
    Future<String?> Function()? undo,
  }) {
    if (_isClosedForGood) return;
    _current = AppToast(
      id: ++_lastId,
      words: words,
      isFailure: isFailure,
      undo: undo,
    );
    notifyListeners();
  }
}
