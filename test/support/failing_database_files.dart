import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'memory_database_files.dart';

/// Gives databases that cannot be opened while [isFailing], and counts how
/// many of those were closed.
class FailingDatabaseFiles extends MemoryDatabaseFiles {
  bool isFailing = true;
  int closed = 0;

  @override
  Future<QueryExecutor> openDatabase(String name) async => isFailing
      ? NativeDatabase.memory(
          setup: (_) => throw StateError('The disk does not answer.'),
        ).interceptWith(_CloseCounter(() => closed++))
      : super.openDatabase(name);
}

class _CloseCounter extends QueryInterceptor {
  _CloseCounter(this._noteClose);

  final void Function() _noteClose;

  @override
  Future<void> close(QueryExecutor inner) {
    _noteClose();
    return inner.close();
  }
}
