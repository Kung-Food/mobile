import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
// The only way to what SQLite said on the database's isolate.
// ignore: experimental_member_use
import 'package:drift/remote.dart';
import 'package:kung_food/data/database/database_files.dart';
import 'package:kung_food/data/database/device_database_files.dart';
import 'package:kung_food/data/database/kitchen_database.dart';
import 'package:kung_food/data/session/token_store.dart';
import 'package:kung_food/domain/account.dart';
import 'package:kung_food/domain/server_address.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sqlite3/common.dart';

part 'kitchen_databases.g.dart';

/// Gives the one keeper of the databases.
@Riverpod(keepAlive: true)
KitchenDatabases kitchenDatabases(Ref ref) =>
    KitchenDatabases(ref.watch(databaseFilesProvider));

/// Keeps one open database for each account, and deletes them.
class KitchenDatabases {
  KitchenDatabases(this._files) {
    // There is one for each account.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  }

  final DatabaseFiles _files;
  final Map<String, Future<KitchenDatabase>> _open = {};
  final Map<String, Future<void>> _deleting = {};
  final StreamController<String> _replaced = StreamController.broadcast();

  /// Names the file of an account's database.
  static String buildFileName(ServerAddress server, String accountId) {
    final key = TokenStore.buildKey(server, accountId);
    final hash = sha256.convert(utf8.encode(key)).toString();
    return '${hash.substring(0, 32)}${DeviceDatabaseFiles.extension}';
  }

  /// Gives the database of an account, made the first time.
  Future<KitchenDatabase> openDatabase(ServerAddress server, String accountId) {
    final name = buildFileName(server, accountId);
    if (_open[name] case final open?) return open;
    final opening = _openFile(name);
    _open[name] = opening;
    // The next one tries again.
    unawaited(
      opening.then<void>(
        (_) {},
        onError: (_) {
          if (identical(_open[name], opening)) unawaited(_open.remove(name));
        },
      ),
    );
    return opening;
  }

  /// Gives an event each time the database of an account was replaced.
  Stream<void> watchReplacements(ServerAddress server, String accountId) {
    final name = buildFileName(server, accountId);
    return _replaced.stream.where((replaced) => replaced == name);
  }

  /// Deletes an account's database whose file is damaged, unless another has
  /// taken its place already. The next open makes a new one.
  Future<void> replaceDatabase(
    ServerAddress server,
    String accountId,
    KitchenDatabase damaged,
  ) async {
    final name = buildFileName(server, accountId);
    final open = _open[name];
    if (open == null || !identical(await open, damaged)) return;
    if (!identical(_open[name], open)) return;
    await _deleteFile(name);
    _replaced.add(name);
  }

  /// Closes an account's database and deletes its file.
  Future<void> deleteDatabase(ServerAddress server, String accountId) =>
      _deleteFile(buildFileName(server, accountId));

  /// Deletes the files that none of [accounts] has, but not one that is open.
  Future<void> deleteUnlisted(
    Future<List<Account>> Function() readAccounts,
  ) async {
    final names = await _files.listDatabases();
    // Read after the files, so that an account added meanwhile is in it.
    final listed = {
      for (final account in await readAccounts())
        buildFileName(account.server, account.id),
    };
    (Object, StackTrace)? failure;
    for (final name in names) {
      if (listed.contains(name) || _open.containsKey(name)) continue;
      try {
        await _deleteFile(name);
      } on Object catch (error, stack) {
        failure ??= (error, stack);
      }
    }
    if (failure case (final error, final stack)?) {
      Error.throwWithStackTrace(error, stack);
    }
  }

  Future<KitchenDatabase> _openFile(String name) async {
    await _deleting[name];
    try {
      return await _openChecked(name);
    } on Object catch (error) {
      if (!isNoDatabase(error)) rethrow;
      // It holds copies of what the servers have, and the chosen order.
      await _files.deleteDatabase(name);
      return await _openChecked(name);
    }
  }

  /// Opens a database and runs a query, closing what it made if that fails.
  Future<KitchenDatabase> _openChecked(String name) async {
    final database = KitchenDatabase(await _files.openDatabase(name));
    try {
      // One that was never opened can make its file again after its close.
      await database.customSelect('SELECT 1').get();
    } on Object {
      await database.close();
      rethrow;
    }
    return database;
  }

  /// Says whether SQLite found the file corrupt (11) or no database (26).
  bool isNoDatabase(Object error) {
    final cause = error is DriftRemoteException ? error.remoteCause : error;
    return cause is SqliteException &&
        (cause.resultCode == 11 || cause.resultCode == 26);
  }

  Future<void> _deleteFile(String name) {
    final open = _open.remove(name);
    final before = _deleting[name];
    late final Future<void> deleting;
    deleting = _closeAndDelete(name, open, before).whenComplete(() {
      if (identical(_deleting[name], deleting)) {
        unawaited(_deleting.remove(name));
      }
    });
    return _deleting[name] = deleting;
  }

  Future<void> _closeAndDelete(
    String name,
    Future<KitchenDatabase>? open,
    Future<void>? before,
  ) async {
    await before;
    if (open != null) {
      try {
        await (await open).close();
      } on Exception {
        // The one who asked to open it was told; the file goes all the same.
      }
    }
    await _files.deleteDatabase(name);
  }
}
