import 'dart:async';

import 'package:kung_food/data/database/kitchen_databases.dart';
import 'package:kung_food/data/kitchens/kitchen_store.dart';
import 'package:kung_food/data/recipes/recipe_sync.dart';
import 'package:kung_food/data/session/sign_in_sessions.dart';
import 'package:kung_food/data/session/token_store.dart';
import 'package:kung_food/domain/account.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/kitchen_list.dart';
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
/// and says how they go.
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
    if (_running[kitchen] case final running?) {
      final outcome = await running;
      // One that found the copy new enough did not do what a person asks.
      if (!isAsked || outcome is! SyncNotNeeded) return outcome;
    }
    return _running[kitchen] ??= _runSync(
      kitchen,
      isAsked: isAsked,
    ).whenComplete(() => unawaited(_running.remove(kitchen)));
  }

  /// Syncs every kitchen, one after another, and the open one before the
  /// others, also when it is opened while they run. Asked again while it runs,
  /// it goes through them once more. Throws what the first of them threw.
  Future<void> syncAll() {
    _isAskedAgain = true;
    return _all ??= _syncWhileAsked();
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
      final due = [
        for (final account in list.accounts)
          for (final household in account.households)
            Kitchen(
              server: account.server,
              accountId: account.id,
              householdId: household.id,
            ),
      ].where((kitchen) => !done.contains(kitchen) && _isDue(list, kitchen));
      if (due.isEmpty) return failure;
      final next = due.contains(list.open) ? list.open! : due.first;
      done.add(next);
      try {
        await syncKitchen(next, isAsked: false);
      } on Object catch (error, stack) {
        failure ??= (error, stack);
      }
    }
  }

  /// Says whether a kitchen is one that is synced.
  bool _isDue(KitchenList list, Kitchen kitchen) {
    final Account? account = list.findAccount(
      kitchen.server,
      kitchen.accountId,
    );
    return account != null &&
        !account.isSignedOut &&
        account.fit == ServerFit.works &&
        list.findHousehold(kitchen)?.isSuspended == false;
  }

  Future<SyncOutcome> _runSync(Kitchen kitchen, {required bool isAsked}) async {
    final key = TokenStore.buildKey(kitchen.server, kitchen.accountId);
    final generation = _sessions.locks.readGeneration(key);
    final list = await _store.readKitchens();
    // No await from here to the database: a sign-out meanwhile has deleted it.
    if (!_isDue(list, kitchen) ||
        _sessions.locks.readGeneration(key) != generation) {
      return const SyncNotNeeded();
    }
    final database = await _databases.openDatabase(
      kitchen.server,
      kitchen.accountId,
    );
    if (!isAsked) {
      final row = await database.runIfOpen(
        () async =>
            (sync: await database.recipeDao.readSync(kitchen.householdId)),
      );
      if (row == null || _isFresh(row.sync?.syncedAt, row.sync?.appLevel)) {
        return const SyncNotNeeded();
      }
    }
    final before = _statuses[kitchen]?.last;
    _changeStatus(kitchen, SyncStatus(isRunning: true, last: before));
    var last = before;
    try {
      final outcome = await RecipeSync(
        database: database,
        client: _sessions.openClient(kitchen.server, kitchen.accountId),
        server: kitchen.server,
        household: kitchen.householdId,
        clock: _sessions.clock,
        isWanted: () async => _isDue(await _store.readKitchens(), kitchen),
      ).run();
      if (outcome is! SyncNotNeeded) last = outcome;
      return outcome;
    } on Object {
      last = const SyncNotKept();
      rethrow;
    } finally {
      _changeStatus(kitchen, SyncStatus(last: last));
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
