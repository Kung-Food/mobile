import 'dart:async';

import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart';

import 'memory_database_files.dart';

/// Databases that a test can damage while they are open. One opened after that
/// is sound.
class BreakableDatabaseFiles extends MemoryDatabaseFiles {
  int _opened = 0;
  int _damaged = 0;

  /// The tables of a damaged database that cannot be read either.
  String? _unread;

  /// The reads of a table that wait.
  (String, Future<void>)? _held;

  /// Holds each read of [table] until the completer given is completed.
  Completer<void> holdReads(String table) {
    final hold = Completer<void>();
    _held = (table, hold.future);
    return hold;
  }

  /// Damages the databases open now: with [unread] no read of that table
  /// works, and without it no insert.
  void damageOpen({String? unread}) {
    _damaged = _opened;
    _unread = unread;
  }

  @override
  Future<QueryExecutor> openDatabase(String name) async {
    final executor = await super.openDatabase(name);
    final number = ++_opened;
    // Wrapped anew, as interceptWith forgets how the streams of a test close.
    return DatabaseConnection(
      (executor as DatabaseConnection).executor.interceptWith(
        _Damage(() => number <= _damaged, this),
      ),
      closeStreamsSynchronously: true,
    );
  }
}

class _Damage extends QueryInterceptor {
  _Damage(this._isDamaged, this._files);

  final bool Function() _isDamaged;
  final BreakableDatabaseFiles _files;

  @override
  Future<int> runInsert(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _files._unread == null && _isDamaged()
      ? _fail()
      : executor.runInsert(statement, args);

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    if (_files._held case (final table, final released)?
        when statement.contains(table)) {
      await released;
    }
    final unread = _files._unread;
    final isUnread =
        unread != null &&
        (statement.contains(unread) || statement.contains('quick_check'));
    return _isDamaged() && isUnread
        ? _fail()
        : executor.runSelect(statement, args);
  }

  Future<Never> _fail() => Future.error(
    SqliteException(extendedResultCode: 11, message: 'Corrupt.'),
  );
}
