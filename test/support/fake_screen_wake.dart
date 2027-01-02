import 'package:kung_food/platform/screen_wake.dart';

/// A screen that says whether it is held on.
class FakeScreenWake implements ScreenWake {
  bool isHeldOn = false;

  @override
  Future<void> keepOn() async => isHeldOn = true;

  @override
  Future<void> letSleep() async => isHeldOn = false;
}
