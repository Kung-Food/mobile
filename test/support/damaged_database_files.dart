import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart';

import 'memory_database_files.dart';

/// Gives databases whose first [damaged] find their file corrupt at an insert,
/// and counts how many were opened.
class DamagedDatabaseFiles extends MemoryDatabaseFiles {
  int damaged = 5;
  int opened = 0;

  @override
  Future<QueryExecutor> openDatabase(String name) async {
    final executor = await super.openDatabase(name);
    return ++opened > damaged
        ? executor
        : executor.interceptWith(_CorruptInsert());
  }
}

class _CorruptInsert extends QueryInterceptor {
  @override
  Future<int> runInsert(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => throw SqliteException(extendedResultCode: 11, message: 'Corrupt.');
}
