import 'dart:typed_data';

import 'package:kung_food/data/api/generated/api.dart';
import 'package:kung_food/data/api/read_kept_body.dart';
import 'package:kung_food/data/database/kitchen_databases.dart';
import 'package:kung_food/data/database/recipe_dao.dart';
import 'package:kung_food/data/recipes/recipe_mapping.dart';
import 'package:kung_food/domain/cookbook_entry.dart';
import 'package:kung_food/domain/copy_progress.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/match_kind.dart';
import 'package:kung_food/domain/recipe_entry.dart';
import 'package:kung_food/domain/recipe_match.dart';
import 'package:kung_food/domain/recipe_order.dart';
import 'package:kung_food/domain/search_hit.dart';
import 'package:kung_food/domain/search_words.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'recipe_repository.g.dart';

/// Gives the repository of one kitchen's kept recipes.
@riverpod
Future<RecipeRepository> recipeRepository(Ref ref, Kitchen kitchen) async {
  final database = await ref
      .watch(kitchenDatabasesProvider)
      .openDatabase(kitchen.server, kitchen.accountId);
  return RecipeRepository(database.recipeDao, kitchen.householdId);
}

/// The recipes of one household as the phone keeps them.
class RecipeRepository {
  RecipeRepository(this._dao, this._household);

  final RecipeDao _dao;
  final String _household;
  final Map<String, (String, RecipeEntry)> _entries = {};

  /// Gives every kept recipe, in no order, and again after each change.
  Stream<List<RecipeEntry>> watchRecipes() => _dao
      .watchListings(_household)
      .map(
        (rows) => [
          for (final row in rows) ?_readEntry(row.id, row.stamp, row.listing),
        ],
      );

  /// Gives the cookbooks, in the server's order.
  Stream<List<CookbookEntry>> watchCookbooks() => _dao
      .watchCookbooks(_household)
      .map(
        (listings) => [for (final listing in listings) ?_readCookbook(listing)],
      );

  Stream<CopyProgress> watchProgress() => _dao
      .watchProgress(_household)
      .map(
        (row) => CopyProgress(
          kept: row.kept,
          total: row.total,
          isWhole: row.isWhole,
        ),
      );

  /// Gives the list photo of one version of a recipe's, or null while it is
  /// not on the phone.
  Stream<Uint8List?> watchPhoto(String recipeId, String version) async* {
    final photos = _dao.watchPhoto(_household, recipeId, version);
    await for (final bytes in photos) {
      yield bytes;
      // The photo of a version does not change.
      if (bytes != null) return;
    }
  }

  Stream<RecipeOrder> watchOrder() => _dao
      .watchRecipeOrder(_household)
      .map(
        (name) =>
            RecipeOrder.values.asNameMap()[name] ?? RecipeOrder.nameAscending,
      );

  Future<void> keepOrder(RecipeOrder order) => _dao.writeRecipeOrder(
    _household,
    order == RecipeOrder.nameAscending ? null : order.name,
  );

  /// Gives the recipes that a typed text finds, the best match first, and
  /// none for a text with no word.
  Stream<List<SearchHit>> watchSearch(String typed) {
    final words = splitSearchWords(typed);
    if (words.isEmpty) return Stream.value(const []);
    return _dao
        .watchSearch(_household, words)
        .map(
          (rows) => [
            for (final row in rows)
              SearchHit(
                row.recipe,
                match: switch ((row.kind, row.content)) {
                  (final kind?, final text?) => RecipeMatch(
                    kind: MatchKind.values.byName(kind),
                    text: text,
                  ),
                  _ => null,
                },
              ),
          ],
        );
  }

  /// Decodes a recipe, unless the one with this stamp is decoded already. Gives
  /// null for one this app cannot read.
  RecipeEntry? _readEntry(String id, String stamp, String listing) {
    if (_entries[id] case (final kept, final entry) when kept == stamp) {
      return entry;
    }
    final entry = readKeptBody(
      listing,
      (json) => mapRecipeEntry(RecipeListItem.fromJson(json)),
    );
    if (entry != null) _entries[id] = (stamp, entry);
    return entry;
  }

  CookbookEntry? _readCookbook(String listing) => readKeptBody(listing, (json) {
    final item = CookbookListItem.fromJson(json);
    return CookbookEntry(id: item.id, name: item.name);
  });
}
