import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:kung_food/data/database/database_files.dart';
import 'package:sqlite3/sqlite3.dart';

/// Databases in memory, kept under their names, so that an app started again
/// finds them.
class MemoryDatabaseFiles implements DatabaseFiles {
  final Map<String, Database> databases = {};

  /// Thrown by each open while it is set.
  Exception? openFailure;

  /// Whether a file cannot be deleted, as one the system holds.
  bool isStuck = false;

  /// The names of single files that cannot be deleted.
  final Set<String> held = {};

  @override
  Future<QueryExecutor> openDatabase(String name) async {
    if (openFailure case final failure?) throw failure;
    return DatabaseConnection(
      NativeDatabase.opened(
        databases[name] ??= sqlite3.openInMemory(),
        closeUnderlyingOnClose: false,
      ),
      closeStreamsSynchronously: true,
    );
  }

  @override
  Future<List<String>> listDatabases() async => [...databases.keys];

  @override
  Future<void> deleteDatabase(String name) async {
    if (isStuck || held.contains(name)) {
      throw const FileSystemException('The file is held.');
    }
    databases.remove(name)?.close();
  }
}
