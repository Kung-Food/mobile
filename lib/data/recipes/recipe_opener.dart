import 'dart:async';

import 'package:kung_food/data/api/ask_server.dart';
import 'package:kung_food/data/api/generated/api.dart';
import 'package:kung_food/data/database/kitchen_database.dart';
import 'package:kung_food/data/database/kitchen_databases.dart';
import 'package:kung_food/data/kitchens/kitchen_store.dart';
import 'package:kung_food/data/recipes/open_due_database.dart';
import 'package:kung_food/data/recipes/recipe_photo_copier.dart';
import 'package:kung_food/data/recipes/write_if_wanted.dart';
import 'package:kung_food/data/session/sign_in_sessions.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'recipe_opener.g.dart';

/// Gives the one opener of recipes.
@Riverpod(keepAlive: true)
RecipeOpener recipeOpener(Ref ref) => RecipeOpener(
  ref.watch(kitchenStoreProvider),
  ref.watch(signInSessionsProvider),
  ref.watch(kitchenDatabasesProvider),
);

/// Does what opening a recipe asks of the server: records the view, and keeps
/// the large photo. Both are left alone for a kitchen that is not synced.
class RecipeOpener {
  RecipeOpener(this._store, this._sessions, this._databases);

  static const _smallestPhotoEdge = 1280;

  final KitchenStore _store;
  final SignInSessions _sessions;
  final KitchenDatabases _databases;
  final Map<(Kitchen, String), Future<void>> _copying = {};

  /// Records the view and keeps the large photo, neither waiting for the other.
  Future<void> openRecipe(Kitchen kitchen, String recipeId) => Future.wait([
    _recordView(kitchen, recipeId),
    copyLargePhoto(kitchen, recipeId),
  ]);

  /// Keeps the large photo of a recipe unless it is kept. One asked for while
  /// its fetch runs joins it, and asks once more when what came is not the
  /// recipe's photo by then.
  Future<void> copyLargePhoto(Kitchen kitchen, String recipeId) {
    final key = (kitchen, recipeId);
    final running = _copying[key];
    if (running == null) return _startCopy(key);
    return running.then((_) => _copying[key] ?? _startCopy(key));
  }

  Future<void> _startCopy((Kitchen, String) key) {
    final (kitchen, recipeId) = key;
    return _copying[key] = _copyPhoto(
      kitchen,
      recipeId,
    ).whenComplete(() => unawaited(_copying.remove(key)));
  }

  /// Tells the server that the person opened the recipe. Nothing comes of an
  /// answer, whatever it is.
  Future<void> _recordView(Kitchen kitchen, String recipeId) async {
    if (await _openDueDatabase(kitchen) == null) return;
    await askServer(
      () => _createApi(kitchen).recipes.recordRecipeView(
        householdId: kitchen.householdId,
        recipeId: recipeId,
      ),
    );
  }

  Future<void> _copyPhoto(Kitchen kitchen, String recipeId) async {
    final database = await _openDueDatabase(kitchen);
    if (database == null) return;
    Future<bool> isWanted() async =>
        (await _store.readKitchens()).isDue(kitchen);
    final dao = database.recipePageDao;
    final household = kitchen.householdId;

    final missing = await writeIfWanted(database, isWanted, () async {
      final listing = await database.recipeDao.readListing(household, recipeId);
      final photo = RecipePhotoCopier.choosePhoto(
        listing == null ? null : RecipePhotoCopier.readItem(listing)?.photo,
        _smallestPhotoEdge,
      );
      final isKept =
          photo != null &&
          await dao.markLargePhotoOpened(
            household,
            recipeId,
            photo.version,
            _sessions.clock.now(),
          );
      return (photo: isKept ? null : photo);
    });
    final photo = missing?.photo;
    if (photo == null) return;

    final copier = RecipePhotoCopier(
      database: database,
      api: _createApi(kitchen),
      household: household,
      isWanted: isWanted,
    );
    // A photo that did not come is asked for at the next open.
    await copier.copyPhoto(
      recipeId,
      version: photo.version,
      edge: photo.edge,
      write: (bytes) => dao.writeLargePhoto(
        LargePhotoRow(
          household: household,
          recipe: recipeId,
          version: photo.version,
          bytes: bytes,
          openedAt: _sessions.clock.now(),
        ),
      ),
    );
  }

  Future<KitchenDatabase?> _openDueDatabase(Kitchen kitchen) =>
      openDueDatabase(_store, _sessions, _databases, kitchen);

  Api _createApi(Kitchen kitchen) => Api(
    _sessions.openClient(kitchen.server, kitchen.accountId),
    baseUrl: Uri.parse(kitchen.server.origin),
  );
}
