import 'package:drift/drift.dart';

/// Where the database files are, each by its name.
abstract interface class DatabaseFiles {
  /// Gives what runs the queries of a database, which is made when it is not
  /// there.
  Future<QueryExecutor> openDatabase(String name);

  Future<List<String>> listDatabases();

  /// Deletes a closed database.
  Future<void> deleteDatabase(String name);
}
