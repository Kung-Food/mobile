import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:kung_food/platform/app_files.dart';

/// The app's private folder in memory.
class MemoryAppFiles implements AppFiles {
  final Map<String, List<int>> files = {};

  bool failsReads = false;

  /// How many of the next reads fail.
  int failingReads = 0;

  /// Names whose writes fail.
  final Set<String> failsWritesOf = {};

  /// Set to have writes never end, as when the app is stopped.
  bool stopsWrites = false;

  /// Reads a file as text.
  String readText(String name) => utf8.decode(files[name]!);

  @override
  Future<String> findFolder() async => '/memory';

  @override
  Future<Uint8List?> read(String name) async {
    if (failsReads || failingReads-- > 0) {
      throw const FileSystemException('Cannot read.');
    }
    final bytes = files[name];
    return bytes == null ? null : Uint8List.fromList(bytes);
  }

  @override
  Future<void> write(String name, List<int> bytes) async {
    if (stopsWrites) await Completer<void>().future;
    if (failsWritesOf.contains(name)) {
      throw const FileSystemException('Cannot write.');
    }
    files[name] = List.of(bytes);
  }
}
