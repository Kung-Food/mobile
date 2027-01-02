import 'package:drift/drift.dart';
import 'package:kung_food/data/database/cookbook_copies.dart';
import 'package:kung_food/data/database/kitchen_database.dart';
import 'package:kung_food/data/database/large_photos.dart';
import 'package:kung_food/data/database/list_choices.dart';
import 'package:kung_food/data/database/recipe_copies.dart';
import 'package:kung_food/data/database/recipe_lines.dart';
import 'package:kung_food/data/database/recipe_photos.dart';
import 'package:kung_food/data/database/recipe_syncs.dart';

part 'recipe_dao.g.dart';

/// The recipes, cookbooks and list choices a database keeps. Every query
/// names its household.
@DriftAccessor(
  tables: [
    RecipeCopies,
    RecipeLines,
    RecipePhotos,
    LargePhotos,
    CookbookCopies,
    RecipeSyncs,
    ListChoices,
  ],
)
class RecipeDao extends DatabaseAccessor<KitchenDatabase>
    with _$RecipeDaoMixin {
  RecipeDao(super.attachedDatabase);

  Future<RecipeSyncRow?> readSync(String household) => (select(
    recipeSyncs,
  )..where((row) => row.household.equals(household))).getSingleOrNull();

  Future<void> writeSync(RecipeSyncRow row) =>
      // A companion, so that a null takes the place of what was there.
      into(recipeSyncs).insertOnConflictUpdate(row.toCompanion(false));

  /// Reads the stamp of every kept recipe, by id.
  Future<Map<String, String>> readStamps(String household) async {
    final query = selectOnly(recipeCopies)
      ..addColumns([recipeCopies.id, recipeCopies.stamp])
      ..where(recipeCopies.household.equals(household));
    return {
      for (final row in await query.get())
        row.read(recipeCopies.id)!: row.read(recipeCopies.stamp)!,
    };
  }

  /// Makes every kept stamp differ from any the server has.
  Future<void> blankStamps(String household) =>
      (update(recipeCopies)..where((row) => row.household.equals(household)))
          .write(const RecipeCopiesCompanion(stamp: Value('')));

  /// Deletes recipes, and with them their lines and photos.
  Future<void> deleteRecipes(String household, Iterable<String> ids) => (delete(
    recipeCopies,
  )..where((row) => row.household.equals(household) & row.id.isIn(ids))).go();

  /// Writes a recipe's copy and lines, and deletes its photos unless they are
  /// of [photoVersion].
  Future<void> writeRecipe(
    RecipeCopyRow copy,
    List<RecipeLineRow> lines, {
    required String? photoVersion,
  }) async {
    await into(recipeCopies).insertOnConflictUpdate(copy);
    await (delete(recipeLines)..where(
          (row) =>
              row.household.equals(copy.household) & row.recipe.equals(copy.id),
        ))
        .go();
    await batch((batch) => batch.insertAll(recipeLines, lines));
    await (delete(recipePhotos)..where((row) {
          final isThisRecipe =
              row.household.equals(copy.household) & row.recipe.equals(copy.id);
          return photoVersion == null
              ? isThisRecipe
              : isThisRecipe & row.version.equals(photoVersion).not();
        }))
        .go();
    await (delete(largePhotos)..where((row) {
          final isThisRecipe =
              row.household.equals(copy.household) & row.recipe.equals(copy.id);
          return photoVersion == null
              ? isThisRecipe
              : isThisRecipe & row.version.equals(photoVersion).not();
        }))
        .go();
  }

  /// Reads the id and list item of each kept recipe.
  Future<List<({String id, String stamp, String listing})>> readListings(
    String household,
  ) => _selectListings(household).get();

  /// Reads one recipe's list item, or null.
  Future<String?> readListing(String household, String id) async {
    final query = selectOnly(recipeCopies)
      ..addColumns([recipeCopies.listing])
      ..where(
        recipeCopies.household.equals(household) & recipeCopies.id.equals(id),
      );
    return (await query.getSingleOrNull())?.read(recipeCopies.listing);
  }

  /// Reads which version of each recipe's photo is kept, by recipe id.
  Future<Map<String, String>> readPhotoVersions(String household) async {
    final query = selectOnly(recipePhotos)
      ..addColumns([recipePhotos.recipe, recipePhotos.version])
      ..where(recipePhotos.household.equals(household));
    return {
      for (final row in await query.get())
        row.read(recipePhotos.recipe)!: row.read(recipePhotos.version)!,
    };
  }

  Future<void> writePhoto(RecipePhotoRow row) =>
      into(recipePhotos).insertOnConflictUpdate(row);

  Stream<Uint8List?> watchPhoto(
    String household,
    String recipe,
    String version,
  ) =>
      (select(recipePhotos)..where(
            (row) =>
                row.household.equals(household) &
                row.recipe.equals(recipe) &
                row.version.equals(version),
          ))
          .watchSingleOrNull()
          .map((row) => row?.bytes);

  Future<void> replaceCookbooks(
    String household,
    List<CookbookCopyRow> rows,
  ) async {
    await (delete(
      cookbookCopies,
    )..where((row) => row.household.equals(household))).go();
    // An answer may have an id twice.
    await batch(
      (batch) => batch.insertAll(
        cookbookCopies,
        rows,
        mode: InsertMode.insertOrReplace,
      ),
    );
  }

  /// Gives the list item of each cookbook, in the server's order.
  Stream<List<String>> watchCookbooks(String household) =>
      (select(cookbookCopies)
            ..where((row) => row.household.equals(household))
            ..orderBy([(row) => OrderingTerm.asc(row.position)]))
          .watch()
          .map((rows) => [for (final row in rows) row.listing]);

  /// Gives the kept recipes with what is noted of the last sync, read in one
  /// statement so that the two never disagree.
  Stream<
    ({
      int total,
      bool isSynced,
      int leftOut,
      List<({String id, String stamp, String listing})> rows,
    })
  >
  watchCopy(String household) =>
      customSelect(
        'SELECT s.total AS total, s.synced_at IS NOT NULL AS synced, '
        's.left_out AS left_out, c.id AS id, c.stamp AS stamp, '
        'c.listing AS listing '
        'FROM (SELECT 1) '
        'LEFT JOIN recipe_syncs s ON s.household = ?1 '
        'LEFT JOIN recipe_copies c ON c.household = ?1',
        variables: [Variable.withString(household)],
        readsFrom: {recipeCopies, recipeSyncs},
      ).watch().map(
        (rows) => (
          total: rows.first.read<int?>('total') ?? 0,
          isSynced: rows.first.read<bool?>('synced') ?? false,
          leftOut: rows.first.read<int?>('left_out') ?? 0,
          rows: [
            for (final row in rows)
              if (row.read<String?>('id') case final id?)
                (
                  id: id,
                  stamp: row.read<String>('stamp'),
                  listing: row.read<String>('listing'),
                ),
          ],
        ),
      );

  Stream<String?> watchRecipeOrder(String household) =>
      (select(listChoices)..where((row) => row.household.equals(household)))
          .watchSingleOrNull()
          .map((row) => row?.recipeOrder);

  Future<void> writeRecipeOrder(String household, String? order) =>
      into(listChoices).insertOnConflictUpdate(
        // A row class would leave a null out, and the kept order would stay.
        ListChoicesCompanion.insert(
          household: household,
          recipeOrder: Value(order),
        ),
      );

  /// Finds the recipes that have, for each word, one of its forms inside some
  /// line. With each comes the first line that has every word, if one does,
  /// and they are in the order of that line's kind, then by name.
  Stream<List<({String recipe, String? kind, String? content})>> watchSearch(
    String household,
    List<List<String>> words,
  ) {
    final variables = [Variable.withString(household)];
    final columns = <String>[];
    for (final (at, forms) in words.indexed) {
      final tests = [
        for (final form in forms)
          'instr(folded, ?${(variables..add(Variable.withString(form))).length})',
      ];
      columns.add('(${tests.join(' OR ')}) > 0 AS word$at');
    }
    final every = [for (var at = 0; at < words.length; at++) 'word$at'];
    final found = [for (final word in every) 'MAX($word)'];
    return customSelect(
      'WITH lines AS (SELECT recipe, position, ${columns.join(', ')} '
      'FROM recipe_lines WHERE household = ?1), '
      'found AS (SELECT recipe, '
      'MIN(CASE WHEN ${every.join(' AND ')} THEN position END) AS best '
      'FROM lines GROUP BY recipe HAVING ${found.join(' AND ')}) '
      'SELECT found.recipe AS recipe, best.kind AS kind, best.text AS content '
      'FROM found '
      'JOIN recipe_lines title ON title.household = ?1 '
      'AND title.recipe = found.recipe AND title.position = 0 '
      'LEFT JOIN recipe_lines best ON best.household = ?1 '
      'AND best.recipe = found.recipe AND best.position = found.best '
      'ORDER BY CASE best.kind WHEN \'title\' THEN 0 WHEN \'tag\' THEN 1 '
      "WHEN 'ingredient' THEN 2 WHEN 'note' THEN 3 WHEN 'step' THEN 4 "
      'ELSE 5 END, title.folded, title.text',
      variables: variables,
      // A recipe's lines go with it by the database's own cascade.
      readsFrom: {recipeLines, recipeCopies},
    ).watch().map(
      (rows) => [
        for (final row in rows)
          (
            recipe: row.read<String>('recipe'),
            kind: row.read<String?>('kind'),
            content: row.read<String?>('content'),
          ),
      ],
    );
  }

  Selectable<({String id, String stamp, String listing})> _selectListings(
    String household,
  ) {
    final query = selectOnly(recipeCopies)
      ..addColumns([recipeCopies.id, recipeCopies.stamp, recipeCopies.listing])
      ..where(recipeCopies.household.equals(household));
    return query.map(
      (row) => (
        id: row.read(recipeCopies.id)!,
        stamp: row.read(recipeCopies.stamp)!,
        listing: row.read(recipeCopies.listing)!,
      ),
    );
  }
}
