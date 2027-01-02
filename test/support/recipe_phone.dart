import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:kung_food/data/recipes/recipe_repository.dart';
import 'package:kung_food/data/recipes/recipe_syncer.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/recipe_entry.dart';
import 'package:kung_food/domain/sync_outcome.dart';

import 'fake_recipe.dart';
import 'test_phone.dart';

/// A phone signed in to its server, with the app's data started.
class RecipePhone {
  final TestPhone phone = TestPhone();
  late ProviderContainer data = phone.startData();

  /// Signs in, and gives the open kitchen.
  Future<Kitchen> signIn([String host = 'home.example.com']) async {
    await phone.signIn(data, host);
    final list = await phone.readKitchens(data);
    final account = list.accounts.singleWhere(
      (account) => account.server.host == host,
    );
    return Kitchen(
      server: account.server,
      accountId: account.id,
      householdId: account.households.first.id,
    );
  }

  /// Stops the app and starts it again.
  void restart() {
    data.dispose();
    data = phone.startData();
  }

  RecipeSyncer readSyncer() => data.read(recipeSyncerProvider);

  /// Syncs a kitchen and then fetches the photos, as a pull does.
  Future<SyncOutcome> sync(Kitchen kitchen) async {
    final outcome = await readSyncer().syncKitchen(kitchen);
    await readSyncer().fetchPhotos();
    return outcome;
  }

  Future<RecipeRepository> readRepository(Kitchen kitchen) =>
      data.read(recipeRepositoryProvider(kitchen).future);

  /// Reads the kept recipes, by id.
  Future<Map<String, RecipeEntry>> readRecipes(Kitchen kitchen) async {
    final repository = await readRepository(kitchen);
    return {
      for (final entry in (await repository.watchCopy().first).recipes)
        entry.id: entry,
    };
  }

  /// Lists the ids asked for in each request for copies.
  List<List<String>> listCopiedIds([String household = 'flat']) => [
    for (final request in phone.home.listRequests(
      '/api/households/$household/recipes/copies',
    ))
      request.url.queryParametersAll['id']!,
  ];

  /// Makes the phone refuse to write the recipes of a household, as a full one
  /// does. The database must have been opened.
  void fillPhone(String household) {
    for (final database in phone.databases.databases.values) {
      database.execute(
        'CREATE TRIGGER full_$household BEFORE INSERT ON recipe_copies '
        "WHEN NEW.household = '$household' "
        "BEGIN SELECT RAISE(ABORT, 'database or disk is full'); END",
      );
    }
  }

  /// Makes recipes on the server of the household "flat".
  void addRecipes(int count, {bool hasPhoto = false}) {
    phone.home.recipes['flat'] = [
      for (var at = 0; at < count; at++)
        FakeRecipe('$at', photoVersion: hasPhoto ? 'v1' : null),
    ];
  }

  /// Loses the signal at the request [after] this many more to paths ending
  /// with [path].
  void loseSignalAt(String path, {int after = 0}) {
    var left = after;
    phone.home.intercept = (request) {
      if (request.path.endsWith(path) && left-- == 0) {
        phone.home.isUnreachable = true;
        throw http.ClientException('No connection.');
      }
      return null;
    };
  }

  /// Gets the signal back.
  void findSignal() {
    phone.home
      ..intercept = null
      ..isUnreachable = false;
  }

  /// Holds the next answer to [path], and waits until it is asked for.
  Future<Completer<void>> holdAt(
    String path,
    void Function() start, [
    String host = 'home.example.com',
  ]) async {
    final hold = Completer<void>();
    final server = phone.network.findServer(host);
    server.holds[path] = hold;
    start();
    while (server.holds.containsKey(path)) {
      await pumpEventQueue();
    }
    return hold;
  }
}
