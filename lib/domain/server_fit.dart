/// Whether this app and a server work together, by their API levels.
enum ServerFit {
  works,
  serverTooOld,
  appTooOld;

  /// The API level this app is written for.
  static const appLevel = 2;

  /// Compares the two levels a server gives with the app's.
  static ServerFit judgeLevels({
    required int apiLevel,
    required int oldestAppLevel,
  }) {
    if (apiLevel < appLevel) return serverTooOld;
    if (oldestAppLevel > appLevel) return appTooOld;
    return works;
  }
}
