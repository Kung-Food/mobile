import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:kung_food/data/api/ask_server.dart';
import 'package:kung_food/data/api/body_keeping_client.dart';
import 'package:kung_food/data/api/generated/api.dart';
import 'package:kung_food/data/api/read_kept_body.dart';
import 'package:kung_food/data/api/server_answer.dart';
import 'package:kung_food/data/database/kitchen_database.dart';
import 'package:kung_food/data/recipes/recipe_line_building.dart';
import 'package:kung_food/domain/search_words.dart';
import 'package:kung_food/domain/server_address.dart';
import 'package:kung_food/domain/server_fit.dart';
import 'package:kung_food/domain/sync_outcome.dart';
import 'package:kung_food/platform/clock.dart';

/// A photo of a recipe that is to be fetched.
typedef _Photo = ({String recipe, String name, String version, int edge});

/// Brings the copy of one kitchen's recipes up to what its server has, and
/// fetches their photos. What it has written stays when it stops halfway, and
/// the next one goes on.
class RecipeSync {
  RecipeSync({
    required this._database,
    required this._client,
    required this._server,
    required this._household,
    required this._clock,
    required this._isWanted,
  });

  /// How many copies are asked for at once. The server gives 50, which is too
  /// much for a slow line in the 20 seconds an answer has.
  static const batchSize = 25;

  static const _photosAtOnce = 4;
  static const _smallestPhotoEdge = 320;

  final KitchenDatabase _database;
  final http.Client _client;
  final ServerAddress _server;
  final String _household;
  final Clock _clock;

  /// Says whether the kitchen is still to be synced. Asked within each write.
  final Future<bool> Function() _isWanted;

  late final Api _api = _createApi(_client);

  /// How many recipes were left out, as not understood.
  int _leftOut = 0;

  /// Whether a recipe of the household was ever read: one is kept, or this sync
  /// has understood one.
  bool _hasRead = false;

  /// How many photos the server has failed at.
  int _photoFaults = 0;

  Future<SyncOutcome> run() async {
    final answer = await askServer(
      () => _api.recipes.listRecipeStamps(householdId: _household),
    );
    if (answer is! Answered<List<RecipeStampItem>>) {
      return _describeFailure(answer);
    }
    final stamps = answer.value;
    final differing = await _write(() => _compareStamps(stamps));
    if (differing == null) return const SyncNotNeeded();

    for (var from = 0; from < differing.length; from += batchSize) {
      final outcome = await _copyRecipes(
        differing.skip(from).take(batchSize).toList(),
      );
      if (outcome != null) return outcome;
      // The server speaks another language, and the rest would be the same.
      if (!_hasRead && _leftOut >= batchSize) {
        return SyncRefused(_server.host);
      }
    }
    final stopped = await _copyCookbooks();
    if (stopped != null) return stopped;
    final isNoted = await _write(() async {
      await _writeSync(
        total: stamps.length,
        leftOut: _leftOut,
        syncedAt: _clock.now(),
      );
      return true;
    });
    return isNoted == null ? const SyncNotNeeded() : const SyncCompleted();
  }

  /// Fetches the photos that are not kept, a few at a time, until
  /// [isInterrupted], no signal, an answer the next would meet too, or the
  /// third that the server fails at.
  Future<void> fetchPhotos({required bool Function() isInterrupted}) async {
    final missing = await _database.runIfOpen(_listMissingPhotos);
    if (missing == null) return;
    final next = missing.iterator;
    var isStopped = false;
    Future<void> fetchInTurn() async {
      while (!isStopped && !isInterrupted() && next.moveNext()) {
        if (!await _copyPhoto(next.current)) isStopped = true;
      }
    }

    await Future.wait([
      for (var worker = 0; worker < _photosAtOnce; worker++) fetchInTurn(),
    ]);
  }

  /// Runs a write in one transaction, or gives null, and writes nothing, when
  /// the kitchen is no longer wanted or its database is closed.
  Future<T?> _write<T extends Object>(Future<T> Function() write) async {
    final done = await _database.runIfOpen(
      () => _database.transaction(
        () async => (value: await _isWanted() ? await write() : null),
      ),
    );
    return done?.value;
  }

  /// Deletes what the server has no more, and gives the ids to copy.
  Future<List<String>> _compareStamps(List<RecipeStampItem> stamps) async {
    final dao = _database.recipeDao;
    final sync = await dao.readSync(_household);
    // Blanked and not only treated so, that a sync cut off goes on with the
    // rest. The copies stay until they are replaced.
    if (sync != null && sync.appLevel != ServerFit.appLevel) {
      await dao.blankStamps(_household);
    }
    final kept = await dao.readStamps(_household);
    final ids = {for (final item in stamps) item.id};
    await dao.deleteRecipes(_household, kept.keys.toSet().difference(ids));
    _hasRead = kept.keys.any(ids.contains);
    await _writeSync(
      total: stamps.length,
      leftOut: sync?.leftOut ?? 0,
      // A copy with none of those there are is synced again whatever its age.
      syncedAt: _hasRead || stamps.isEmpty ? sync?.syncedAt : null,
    );
    return [
      for (final item in stamps)
        if (kept[item.id] != item.stamp) item.id,
    ];
  }

  Future<void> _writeSync({
    required int total,
    required int leftOut,
    DateTime? syncedAt,
  }) => _database.recipeDao.writeSync(
    RecipeSyncRow(
      household: _household,
      total: total,
      leftOut: leftOut,
      syncedAt: syncedAt,
      appLevel: ServerFit.appLevel,
    ),
  );

  /// Copies one batch of recipes. When its answer is not understood, each is
  /// asked for alone, and one that is not understood alone is left out. Gives
  /// an outcome when the sync stops here.
  Future<SyncOutcome?> _copyRecipes(List<String> ids) async {
    final keeping = BodyKeepingClient(_client);
    final answer = await askServer(
      () =>
          _createApi(keeping).recipes
              .listRecipeCopies(householdId: _household, id: ids),
    );
    if (answer is NotUnderstood<List<RecipeCopyDetail>>) {
      if (ids.length == 1) {
        _leftOut++;
        return null;
      }
      for (final id in ids) {
        if (await _copyRecipes([id]) case final outcome?) return outcome;
      }
      return null;
    }
    if (answer is! Answered<List<RecipeCopyDetail>>) {
      return _describeFailure(answer);
    }
    final raw = keeping.decodeBody() as List<Object?>;
    final isWritten = await _write(() async {
      for (final (at, copy) in answer.value.indexed) {
        final json = raw[at]! as Map<String, Object?>;
        await _database.recipeDao.writeRecipe(
          RecipeCopyRow(
            household: _household,
            id: copy.id,
            stamp: copy.stamp,
            listing: jsonEncode(json['listing']),
            recipe: jsonEncode(json['recipe']),
          ),
          buildRecipeLines(_household, copy.recipe),
          photoVersion: copy.listing.photo?.version,
        );
      }
      return true;
    });
    if (isWritten == null) return const SyncNotNeeded();
    _hasRead = _hasRead || answer.value.isNotEmpty;
    return null;
  }

  /// Replaces the cookbooks, and keeps those there are when the server does not
  /// give them. Gives an outcome when the sync stops here.
  Future<SyncOutcome?> _copyCookbooks() async {
    final keeping = BodyKeepingClient(_client);
    final answer = await askServer(
      () =>
          _createApi(keeping).cookbooks.listCookbooks(householdId: _household),
    );
    if (answer is NotReached<List<CookbookListItem>>) {
      return SyncNotReached(_server.host);
    }
    if (answer is! Answered<List<CookbookListItem>>) return null;
    final raw = keeping.decodeBody() as List<Object?>;
    final rows = [
      for (final (position, item) in raw.cast<Map<String, Object?>>().indexed)
        CookbookCopyRow(
          household: _household,
          id: item['id']! as String,
          position: position,
          listing: jsonEncode(item),
        ),
    ];
    final isWritten = await _write(() async {
      await _database.recipeDao.replaceCookbooks(_household, rows);
      return true;
    });
    return isWritten == null ? const SyncNotNeeded() : null;
  }

  /// Lists the photos to fetch, by the names of the recipes as the list is.
  Future<List<_Photo>> _listMissingPhotos() async {
    final dao = _database.recipeDao;
    final kept = await dao.readPhotoVersions(_household);
    final missing = <_Photo>[];
    for (final row in await dao.readListings(_household)) {
      final item = _readItem(row.listing);
      final photo = item?.photo;
      if (item == null ||
          photo == null ||
          photo.state != PhotoState.ready ||
          photo.variants.isEmpty ||
          kept[row.id] == photo.version) {
        continue;
      }
      final variant = photo.variants.firstWhere(
        (variant) => variant.edge >= _smallestPhotoEdge,
        orElse: () => photo.variants.last,
      );
      missing.add((
        recipe: row.id,
        name: foldForSearch(item.title),
        version: photo.version,
        edge: variant.edge,
      ));
    }
    return missing..sort((a, b) => a.name.compareTo(b.name));
  }

  /// Fetches one photo. Says whether more are to be asked for.
  Future<bool> _copyPhoto(_Photo photo) async {
    final answer = await askServer(
      () => _api.recipePhotos.getRecipePhotoImage(
        householdId: _household,
        recipeId: photo.recipe,
        variant: '${photo.edge}.webp',
        v: photo.version,
      ),
    );
    switch (answer) {
      case Answered(:final value):
        // Such as the sign-in page of a Wi-Fi.
        if (!_isWebp(value)) return true;
        final isWritten = await _write(() async {
          final dao = _database.recipeDao;
          final listing = await dao.readListing(_household, photo.recipe);
          if (listing != null &&
              _readItem(listing)?.photo?.version == photo.version) {
            await dao.writePhoto(
              RecipePhotoRow(
                household: _household,
                recipe: photo.recipe,
                version: photo.version,
                bytes: Uint8List.fromList(value),
              ),
            );
          }
          return true;
        });
        return isWritten != null;
      case NotReached():
        return false;
      case Refused(:final problem):
        final status = problem.status;
        // These are of the sign-in or the server, and the next would meet them.
        if (const [401, 403, 429].contains(status)) return false;
        // One photo may fail for ever, so only a third says it is the server.
        if (status == 408 || status >= 500) return ++_photoFaults < 3;
        return true;
      case NotUnderstood():
        return true;
    }
  }

  Api _createApi(http.Client client) =>
      Api(client, baseUrl: Uri.parse(_server.origin));

  RecipeListItem? _readItem(String listing) =>
      readKeptBody(listing, RecipeListItem.fromJson);

  bool _isWebp(List<int> bytes) =>
      bytes.length > 12 &&
      String.fromCharCodes(bytes, 0, 4) == 'RIFF' &&
      String.fromCharCodes(bytes, 8, 12) == 'WEBP';

  SyncOutcome _describeFailure<T>(ServerAnswer<T> answer) =>
      answer is NotReached
      ? SyncNotReached(_server.host)
      : SyncRefused(_server.host);
}
