import 'dart:typed_data';

/// Files in the app's private folder, which are in no backup.
abstract interface class AppFiles {
  /// Reads a file, or null when there is none.
  Future<Uint8List?> read(String name);

  /// Puts a whole file in place of the one before it.
  Future<void> write(String name, List<int> bytes);
}
