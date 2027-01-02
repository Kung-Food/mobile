import 'dart:async';

import 'package:kung_food/data/database/kitchen_database.dart';
import 'package:kung_food/data/database/kitchen_databases.dart';
import 'package:kung_food/data/kitchens/kitchen_store.dart';
import 'package:kung_food/data/recipes/recipe_sync.dart';
import 'package:kung_food/data/session/sign_in_sessions.dart';
import 'package:kung_food/data/session/token_store.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/server_fit.dart';
import 'package:kung_food/domain/sync_outcome.dart';
import 'package:kung_food/domain/sync_status.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'recipe_syncer.g.dart';

/// Gives the one syncer of recipes.
@Riverpod(keepAlive: true)
RecipeSyncer recipeSyncer(Ref ref) => RecipeSyncer(
  ref.watch(kitchenStoreProvider),
  ref.watch(signInSessionsProvider),
  ref.watch(kitchenDatabasesProvider),
);

/// Starts the syncs of the phone's kitchens, one at a time for each kitchen,
/// says how they go, and fetches their photos.
class RecipeSyncer {
  RecipeSyncer(this._store, this._sessions, this._databases);

  /// How long a synced kitchen is left alone, unless a person asks.
  static const freshFor = Duration(minutes: 1);

  final KitchenStore _store;
  final SignInSessions _sessions;
  final KitchenDatabases _databases;

  final Map<Kitchen, Future<SyncOutcome>> _running = {};
  final Map<Kitchen, SyncStatus> _statuses = {};
  final StreamController<Kitchen> _changes = StreamController.broadcast();
  Future<void>? _all;
  bool _isAskedAgain = false;
  Future<void>? _photos;
  bool _arePhotosAsked = false;

  /// Gives how the sync of a kitchen goes, and again after each change.
  Stream<SyncStatus> watchStatus(Kitchen kitchen) => Stream.multi((listener) {
    SyncStatus read() => _statuses[kitchen] ?? const SyncStatus();
    listener.add(read());
    final changes = _changes.stream
        .where((changed) => changed == kitchen)
        .listen((_) => listener.add(read()));
    listener.onCancel = changes.cancel;
  });

  /// Syncs one kitchen, or joins the sync of it that runs. With [isAsked] a
  /// person waits for it, and it does not matter how new the copy is.
  Future<SyncOutcome> syncKitchen(
    Kitchen kitchen, {
    bool isAsked = true,
  }) async {
    // One that was not needed may have begun before what this is asked for.
    for (var it = _running[kitchen]; it != null; it = _running[kitchen]) {
      final outcome = await it;
      if (outcome is! SyncNotNeeded) return outcome;
    }
    return _running[kitchen] ??= _runSync(
      kitchen,
      isAsked: isAsked,
    ).whenComplete(() => unawaited(_running.remove(kitchen)));
  }

  /// Syncs a kitchen as a person asks and, when that is done and the database's
  /// file is still not sound, replaces it and syncs once more. Not when the
  /// sync fails, as the new one would stay empty.
  Future<SyncOutcome> repairKitchen(Kitchen kitchen) async {
    final outcome = await syncKitchen(kitchen);
    if (outcome is! SyncCompleted) return outcome;
    final database = await _openDueDatabase(kitchen);
    if (database == null || await _checkIsSound(database)) return outcome;
    await _databases.replaceDatabase(
      kitchen.server,
      kitchen.accountId,
      database,
    );
    return syncKitchen(kitchen);
  }

  /// Says whether a database's file is sound, also when reading it fails.
  Future<bool> _checkIsSound(KitchenDatabase database) async {
    try {
      return await database.checkIsSound();
    } on Object catch (error) {
      if (!_databases.isNoDatabase(error)) rethrow;
      return false;
    }
  }

  /// Syncs every kitchen, one after another, and the open one before the
  /// others, also when it is opened while they run. Asked again while it runs,
  /// it goes through them once more, and syncs the open one at once. Throws
  /// what the first of them threw.
  Future<void> syncAll() {
    _isAskedAgain = true;
    if (_all case final all?) return Future.wait([all, _syncOpenKitchen()]);
    return _all = _syncWhileAsked();
  }

  /// Syncs the open kitchen beside the one under way, so that it does not wait.
  Future<void> _syncOpenKitchen() async {
    final open = (await _store.readKitchens()).open;
    if (open != null) await syncKitchen(open, isAsked: false);
  }

  Future<void> _syncWhileAsked() async {
    (Object, StackTrace)? failure;
    try {
      while (_isAskedAgain) {
        _isAskedAgain = false;
        final found = await _syncEach();
        failure ??= found;
      }
    } finally {
      _all = null;
    }
    if (failure case (final error, final stack)?) {
      Error.throwWithStackTrace(error, stack);
    }
  }

  /// Syncs each kitchen that is due, and gives what the first to throw threw.
  Future<(Object, StackTrace)?> _syncEach() async {
    final done = <Kitchen>{};
    (Object, StackTrace)? failure;
    while (true) {
      final list = await _store.readKitchens();
      final next = list
          .listDueKitchens()
          .where((kitchen) => !done.contains(kitchen))
          .firstOrNull;
      if (next == null) return failure;
      done.add(next);
      try {
        await syncKitchen(next, isAsked: false);
      } on Object catch (error, stack) {
        failure ??= (error, stack);
      }
    }
  }

  /// Fetches the photos that are not kept, of every kitchen that is synced, the
  /// open one first. One run at a time: asked again while it runs, it stops
  /// after the photos under way and lists anew. Throws what the first of them
  /// threw.
  Future<void> fetchPhotos() {
    _arePhotosAsked = true;
    return _photos ??= _fetchWhileAsked();
  }

  /// Fetches the photos of the kitchens, again while it is asked to.
  Future<void> _fetchWhileAsked() async {
    (Object, StackTrace)? failure;
    try {
      while (_arePhotosAsked) {
        _arePhotosAsked = false;
        final list = await _store.readKitchens();
        for (final kitchen in list.listDueKitchens()) {
          if (_arePhotosAsked) break;
          try {
            final database = await _openDueDatabase(kitchen);
            if (database == null) continue;
            await _buildSync(
              kitchen,
              database,
            ).fetchPhotos(isInterrupted: () => _arePhotosAsked);
          } on Object catch (error, stack) {
            failure ??= (error, stack);
          }
        }
      }
    } finally {
      _photos = null;
    }
    if (failure case (final error, final stack)?) {
      Error.throwWithStackTrace(error, stack);
    }
  }

  /// Runs work on the database of a kitchen that is to be synced, and once more
  /// on a new one when the file is damaged. Gives null for a kitchen that is
  /// not to be synced.
  Future<SyncOutcome?> _runOnSoundDatabase(
    Kitchen kitchen,
    Future<SyncOutcome> Function(KitchenDatabase database) work,
  ) async {
    for (var isReplaced = false; ; isReplaced = true) {
      final database = await _openDueDatabase(kitchen);
      if (database == null) return null;
      try {
        return await work(database);
      } on Object catch (error) {
        if (isReplaced || !_databases.isNoDatabase(error)) rethrow;
        await _databases.replaceDatabase(
          kitchen.server,
          kitchen.accountId,
          database,
        );
      }
    }
  }

  /// Gives the database of a kitchen, null when it is not to be synced.
  Future<KitchenDatabase?> _openDueDatabase(Kitchen kitchen) async {
    final key = TokenStore.buildKey(kitchen.server, kitchen.accountId);
    final generation = _sessions.locks.readGeneration(key);
    final list = await _store.readKitchens();
    // No await from here to the database: a sign-out meanwhile has deleted it.
    if (!list.isDue(kitchen) ||
        _sessions.locks.readGeneration(key) != generation) {
      return null;
    }
    return _databases.openDatabase(kitchen.server, kitchen.accountId);
  }

  /// Makes the sync of one kitchen.
  RecipeSync _buildSync(Kitchen kitchen, KitchenDatabase database) =>
      RecipeSync(
        database: database,
        client: _sessions.openClient(kitchen.server, kitchen.accountId),
        server: kitchen.server,
        household: kitchen.householdId,
        clock: _sessions.clock,
        isWanted: () async => (await _store.readKitchens()).isDue(kitchen),
      );

  /// Syncs one kitchen, unless it is new enough and nobody asked, and tells how
  /// it goes.
  Future<SyncOutcome> _runSync(Kitchen kitchen, {required bool isAsked}) async {
    final before = _statuses[kitchen]?.last;
    var last = before;
    var isTold = false;
    try {
      final outcome = await _runOnSoundDatabase(kitchen, (database) async {
        if (!isAsked) {
          final row = await database.runIfOpen(
            () async =>
                (sync: await database.recipeDao.readSync(kitchen.householdId)),
          );
          if (row == null || _isFresh(row.sync?.syncedAt, row.sync?.appLevel)) {
            return const SyncNotNeeded();
          }
        }
        isTold = true;
        _changeStatus(kitchen, SyncStatus(isRunning: true, last: before));
        return _buildSync(kitchen, database).run();
      });
      if (outcome != null && outcome is! SyncNotNeeded) last = outcome;
      return outcome ?? const SyncNotNeeded();
    } on Object {
      last = const SyncNotKept();
      rethrow;
    } finally {
      if (isTold) _changeStatus(kitchen, SyncStatus(last: last));
    }
  }

  bool _isFresh(DateTime? syncedAt, int? appLevel) {
    if (syncedAt == null || appLevel != ServerFit.appLevel) return false;
    final age = _sessions.clock.now().difference(syncedAt);
    // A clock set back makes it negative.
    return !age.isNegative && age < freshFor;
  }

  void _changeStatus(Kitchen kitchen, SyncStatus status) {
    _statuses[kitchen] = status;
    _changes.add(kitchen);
  }
}
