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
import 'package:kung_food/domain/server_address.dart';
import 'package:kung_food/domain/server_fit.dart';
import 'package:kung_food/domain/sync_outcome.dart';
import 'package:kung_food/platform/clock.dart';

/// A photo of a recipe that is to be fetched.
typedef _Photo = ({String recipe, String version, int edge});

/// Brings the copy of one kitchen's recipes up to what its server has. What it
/// has written stays when it stops halfway, and the next one goes on.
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

  /// Whether a recipe was left out, as not understood.
  bool _hasLeftOut = false;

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
    }
    var failure = await _copyCookbooks();
    // Without a signal no photo comes either.
    if (failure is SyncNotReached || failure is SyncNotNeeded) return failure!;
    if (_hasLeftOut) failure ??= SyncRefused(_server.host);
    if (failure == null) {
      final isNoted = await _write(() async {
        await _writeSync(total: stamps.length, syncedAt: _clock.now());
        return true;
      });
      if (isNoted == null) return const SyncNotNeeded();
    }
    final unwanted = await _copyPhotos([for (final item in stamps) item.id]);
    return unwanted ?? failure ?? const SyncCompleted();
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
    await _writeSync(total: stamps.length, syncedAt: sync?.syncedAt);
    return [
      for (final item in stamps)
        if (kept[item.id] != item.stamp) item.id,
    ];
  }

  Future<void> _writeSync({required int total, DateTime? syncedAt}) =>
      _database.recipeDao.writeSync(
        RecipeSyncRow(
          household: _household,
          total: total,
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
        _hasLeftOut = true;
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
    return isWritten == null ? const SyncNotNeeded() : null;
  }

  /// Replaces the cookbooks. Gives an outcome when the sync stops here.
  Future<SyncOutcome?> _copyCookbooks() async {
    final keeping = BodyKeepingClient(_client);
    final answer = await askServer(
      () =>
          _createApi(keeping).cookbooks.listCookbooks(householdId: _household),
    );
    if (answer is! Answered<List<CookbookListItem>>) {
      return _describeFailure(answer);
    }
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

  /// Fetches the photos that are not kept, a few at a time. What becomes of
  /// them is no failure of the sync: gives an outcome only when the kitchen is
  /// no longer to be synced.
  Future<SyncOutcome?> _copyPhotos(List<String> order) async {
    final missing = await _database.runIfOpen(() => _listMissingPhotos(order));
    if (missing == null) return const SyncNotNeeded();
    final next = missing.iterator;
    SyncOutcome? stopped;
    Future<void> fetchInTurn() async {
      while (stopped == null && next.moveNext()) {
        // Not `stopped ??=`, which would look before the wait and could put
        // null over what another found meanwhile.
        final outcome = await _copyPhoto(next.current);
        stopped ??= outcome;
      }
    }

    await Future.wait([
      for (var worker = 0; worker < _photosAtOnce; worker++) fetchInTurn(),
    ]);
    return stopped is SyncNotNeeded ? stopped : null;
  }

  /// Lists the photos to fetch, in the order of the recipes.
  Future<List<_Photo>> _listMissingPhotos(List<String> order) async {
    final dao = _database.recipeDao;
    final kept = await dao.readPhotoVersions(_household);
    final listings = {
      for (final row in await dao.readListings(_household)) row.id: row.listing,
    };
    final missing = <_Photo>[];
    for (final id in order) {
      final listing = listings[id];
      if (listing == null) continue;
      final photo = _readItem(listing)?.photo;
      if (photo == null ||
          photo.state != PhotoState.ready ||
          photo.variants.isEmpty ||
          kept[id] == photo.version) {
        continue;
      }
      final variant = photo.variants.firstWhere(
        (variant) => variant.edge >= _smallestPhotoEdge,
        orElse: () => photo.variants.last,
      );
      missing.add((recipe: id, version: photo.version, edge: variant.edge));
    }
    return missing;
  }

  /// Fetches one photo. Gives an outcome when no more are to be asked for.
  Future<SyncOutcome?> _copyPhoto(_Photo photo) async {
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
        if (!_isWebp(value)) return null;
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
        return isWritten == null ? const SyncNotNeeded() : null;
      case NotReached():
        return SyncNotReached(_server.host);
      case Refused(:final problem):
        // These are of the sign-in or the server, and the next would meet them.
        final status = problem.status;
        final isForAll =
            const [401, 408, 429].contains(status) || status >= 500;
        return isForAll ? SyncRefused(_server.host) : null;
      case NotUnderstood():
        return null;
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
