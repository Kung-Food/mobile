import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:kung_food/data/database/database_files.dart';
import 'package:kung_food/platform/device_app_files.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_database_files.g.dart';

/// Gives the database files of the phone.
@Riverpod(keepAlive: true)
DatabaseFiles databaseFiles(Ref ref) {
  final files = ref.watch(appFilesProvider);
  return DeviceDatabaseFiles(files.findFolder);
}

/// Database files in a folder of the app's own, each run on its own isolate.
class DeviceDatabaseFiles implements DatabaseFiles {
  DeviceDatabaseFiles(this._findFolder);

  static const extension = '.sqlite';

  final Future<String> Function() _findFolder;

  @override
  Future<QueryExecutor> openDatabase(String name) async =>
      NativeDatabase.createInBackground(File('${await _findFolder()}/$name'));

  @override
  Future<List<String>> listDatabases() async => [
    await for (final file in Directory(await _findFolder()).list())
      if (file.path.endsWith(extension)) file.uri.pathSegments.last,
  ];

  @override
  Future<void> deleteDatabase(String name) async {
    final path = '${await _findFolder()}/$name';
    // The database goes last, so that a stop leaves no file that is not listed.
    for (final suffix in ['-wal', '-shm', '-journal', '']) {
      final file = File('$path$suffix');
      if (file.existsSync()) await file.delete();
    }
  }
}
