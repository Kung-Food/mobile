import 'dart:convert';
import 'dart:typed_data';

import 'package:kung_food/data/api/generated/api.dart';
import 'package:kung_food/data/api/read_kept_body.dart';
import 'package:kung_food/data/database/kitchen_database.dart';
import 'package:kung_food/data/database/kitchen_databases.dart';
import 'package:kung_food/data/database/recipe_dao.dart';
import 'package:kung_food/data/recipes/recipe_detail_mapping.dart';
import 'package:kung_food/data/recipes/recipe_mapping.dart';
import 'package:kung_food/domain/amount_view.dart';
import 'package:kung_food/domain/cookbook_entry.dart';
import 'package:kung_food/domain/kept_copy.dart';
import 'package:kung_food/domain/kept_recipe.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/match_kind.dart';
import 'package:kung_food/domain/recipe_entry.dart';
import 'package:kung_food/domain/recipe_match.dart';
import 'package:kung_food/domain/recipe_order.dart';
import 'package:kung_food/domain/scale_choice.dart';
import 'package:kung_food/domain/search_hit.dart';
import 'package:kung_food/domain/search_words.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'recipe_repository.g.dart';

/// Gives the repository of one kitchen's kept recipes.
@riverpod
Future<RecipeRepository> recipeRepository(Ref ref, Kitchen kitchen) async {
  final databases = ref.watch(kitchenDatabasesProvider);
  // Made again for the new database when the one it has was damaged.
  final replaced = databases
      .watchReplacements(kitchen.server, kitchen.accountId)
      .listen((_) => ref.invalidateSelf());
  ref.onDispose(replaced.cancel);
  final database = await databases.openDatabase(
    kitchen.server,
    kitchen.accountId,
  );
  return RecipeRepository(database, kitchen.householdId);
}

/// The units of a recipe until others are chosen.
const _usualView = AmountView.us;

/// The recipes of one household as the phone keeps them.
class RecipeRepository {
  RecipeRepository(this._database, this._household);

  final KitchenDatabase _database;
  final String _household;
  final Map<String, (String, RecipeEntry)> _entries = {};

  RecipeDao get _dao => _database.recipeDao;

  /// Gives the copy as it is, and again after each change.
  Stream<KeptCopy> watchCopy() => _dao.watchCopy(_household).map((copy) {
    final recipes = [
      for (final row in copy.rows) ?_readEntry(row.id, row.stamp, row.listing),
    ];
    return KeptCopy(
      recipes: recipes,
      total: copy.total,
      // One with no recipe of those there are never got them, and one kept for
      // an earlier level of the app may lack what is now required.
      isWhole:
          copy.isSynced &&
          recipes.length == copy.rows.length &&
          (recipes.isNotEmpty || copy.total == 0),
      leftOut: copy.leftOut,
    );
  });

  /// Gives the cookbooks, in the server's order.
  Stream<List<CookbookEntry>> watchCookbooks() => _dao
      .watchCookbooks(_household)
      .map(
        (listings) => [for (final listing in listings) ?_readCookbook(listing)],
      );

  /// Gives the list photo of one version of a recipe's, or null while it is
  /// not on the phone.
  Stream<Uint8List?> watchPhoto(String recipeId, String version) =>
      _readUntilThere(_dao.watchPhoto(_household, recipeId, version));

  /// Gives a recipe as the phone has it, and again when its stamp changes.
  Stream<KeptRecipe> watchRecipe(String recipeId) {
    (String, KeptRecipe)? decoded;
    return _database.recipePageDao
        .watchCopy(_household, recipeId)
        .map((found) {
          final copy = found.copy;
          if (copy == null) {
            return RecipeNotKept(isCopyWhole: found.isSynced);
          }
          if (decoded case (final stamp, final kept) when stamp == copy.stamp) {
            return kept;
          }
          final kept = _decodeRecipe(copy);
          decoded = (copy.stamp, kept);
          return kept;
        })
        .distinct(
          (a, b) =>
              identical(a, b) ||
              a is RecipeNotKept &&
                  b is RecipeNotKept &&
                  a.isCopyWhole == b.isCopyWhole,
        );
  }

  /// Gives the names of the cookbooks a recipe is in, in the server's order.
  Stream<List<String>> watchCookbookNames(String recipeId) => _database
      .recipePageDao
      .watchCookbooksWith(_household, recipeId)
      .map((rows) {
        if (rows.isEmpty) return const [];
        final recipe = readKeptBody(rows.first.recipe, RecipeListItem.fromJson);
        final ids = {...?recipe?.cookbookIds};
        return [
          for (final row in rows)
            if (_readCookbook(row.cookbook) case final cookbook?
                when ids.contains(cookbook.id))
              cookbook.name,
        ];
      });

  /// Gives the scale and units of a recipe: those kept for it, or else 1 in
  /// the units chosen last.
  Stream<ScaleChoice> watchChoice(String recipeId) =>
      _database.recipePageDao.watchChoice(_household, recipeId).map((kept) {
        final views = AmountView.values.asNameMap();
        return ScaleChoice(
          readScale(kept.scale ?? '') ?? Rational.one,
          views[kept.view] ?? views[kept.lastView] ?? _usualView,
        );
      });

  /// Keeps a scale or units chosen for a recipe, what is not given staying as
  /// it was. Dropped after a sign-out.
  Future<void> keepChoice(
    String recipeId, {
    Rational? scale,
    AmountView? view,
  }) => _database.runIfOpen(
    () => _database.transaction(() async {
      await _database.recipePageDao.writeChoice(
        _household,
        recipeId,
        scale: scale?.toString(),
        view: view?.name,
        usualView: _usualView.name,
      );
      return true;
    }),
  );

  /// Gives the large photo of one version of a recipe's, or null while it is
  /// not on the phone.
  Stream<Uint8List?> watchLargePhoto(String recipeId, String version) =>
      _readUntilThere(
        _database.recipePageDao.watchLargePhoto(_household, recipeId, version),
      );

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

  /// Gives what [photos] gives until the photo is there, as that of a version
  /// does not change.
  Stream<Uint8List?> _readUntilThere(Stream<Uint8List?> photos) async* {
    await for (final bytes in photos) {
      yield bytes;
      if (bytes != null) return;
    }
  }

  /// Decodes a copy for its page, with its title alone when this app cannot
  /// read it.
  KeptRecipe _decodeRecipe(RecipeCopyRow copy) {
    final recipe = readKeptBody(
      copy.recipe,
      (json) => mapRecipe(RecipeDetail.fromJson(json)),
    );
    if (recipe != null) return RecipeKept(recipe);
    return RecipeUnreadable(_readTitle(copy.listing));
  }

  /// Reads the title of a list item, also of one that is not understood.
  String? _readTitle(String listing) {
    try {
      return switch (jsonDecode(listing)) {
        {'title': final String title} => title,
        _ => null,
      };
    } on FormatException {
      return null;
    }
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
