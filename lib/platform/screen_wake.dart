/// Keeps the screen from turning off while it is read.
abstract interface class ScreenWake {
  /// Holds the screen on until [letSleep].
  Future<void> keepOn();

  /// Lets the screen turn off as the phone is set to.
  Future<void> letSleep();
}
