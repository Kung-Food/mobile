import 'dart:typed_data';

/// Files in the app's private folder, which are in no backup.
abstract interface class AppFiles {
  /// Gives the path of the folder, which is made when it is not there.
  Future<String> findFolder();

  /// Reads a file, or null when there is none.
  Future<Uint8List?> read(String name);

  /// Puts a whole file in place of the one before it.
  Future<void> write(String name, List<int> bytes);
}
