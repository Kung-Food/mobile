import 'package:drift/drift.dart';
import 'package:kung_food/data/database/cookbook_copies.dart';
import 'package:kung_food/data/database/kitchen_database.dart';
import 'package:kung_food/data/database/large_photos.dart';
import 'package:kung_food/data/database/list_choices.dart';
import 'package:kung_food/data/database/recipe_choices.dart';
import 'package:kung_food/data/database/recipe_copies.dart';
import 'package:kung_food/data/database/recipe_syncs.dart';

part 'recipe_page_dao.g.dart';

/// What the page of one recipe reads and keeps. Every query names its
/// household.
@DriftAccessor(
  tables: [
    RecipeCopies,
    CookbookCopies,
    ListChoices,
    RecipeChoices,
    LargePhotos,
    RecipeSyncs,
  ],
)
class RecipePageDao extends DatabaseAccessor<KitchenDatabase>
    with _$RecipePageDaoMixin {
  RecipePageDao(super.attachedDatabase);

  /// How many large photos of a household are kept.
  static const largePhotosKept = 100;

  /// Gives the kept copy of a recipe, null for none, and whether the copy of
  /// its household is a whole one.
  Stream<({RecipeCopyRow? copy, bool isSynced})> watchCopy(
    String household,
    String id,
  ) =>
      customSelect(
        'SELECT s.synced_at IS NOT NULL AS synced, c.id, c.stamp, c.listing, '
        'c.recipe FROM (SELECT 1) '
        'LEFT JOIN recipe_syncs s ON s.household = ?1 '
        'LEFT JOIN recipe_copies c ON c.household = ?1 AND c.id = ?2',
        variables: [Variable.withString(household), Variable.withString(id)],
        readsFrom: {recipeCopies, recipeSyncs},
      ).watchSingle().map(
        (row) => (
          copy: row.readNullable<String>('id') == null
              ? null
              : RecipeCopyRow(
                  household: household,
                  id: id,
                  stamp: row.read<String>('stamp'),
                  listing: row.read<String>('listing'),
                  recipe: row.read<String>('recipe'),
                ),
          isSynced: row.read<bool>('synced'),
        ),
      );

  /// Gives the list item of the recipe with that of each of the household's
  /// cookbooks, in the server's order.
  Stream<List<({String recipe, String cookbook})>> watchCookbooksWith(
    String household,
    String id,
  ) =>
      customSelect(
        'SELECT c.listing AS recipe, k.listing AS cookbook '
        'FROM cookbook_copies k '
        'JOIN recipe_copies c ON c.household = k.household AND c.id = ?2 '
        'WHERE k.household = ?1 ORDER BY k.position',
        variables: [Variable.withString(household), Variable.withString(id)],
        readsFrom: {recipeCopies, cookbookCopies},
      ).watch().map(
        (rows) => [
          for (final row in rows)
            (
              recipe: row.read<String>('recipe'),
              cookbook: row.read<String>('cookbook'),
            ),
        ],
      );

  /// Gives what is kept for the recipe, and the units chosen last.
  Stream<({String? scale, String? view, String? lastView})> watchChoice(
    String household,
    String recipe,
  ) =>
      customSelect(
        'SELECT c.scale AS scale, c.view AS view, l.amount_view AS last_view '
        'FROM (SELECT 1) '
        'LEFT JOIN recipe_choices c ON c.household = ?1 AND c.recipe = ?2 '
        'LEFT JOIN list_choices l ON l.household = ?1',
        variables: [
          Variable.withString(household),
          Variable.withString(recipe),
        ],
        // Choices go with their recipes by the database's own cascade.
        readsFrom: {recipeChoices, listChoices, recipeCopies},
      ).watchSingle().map(
        (row) => (
          scale: row.read<String?>('scale'),
          view: row.read<String?>('view'),
          lastView: row.read<String?>('last_view'),
        ),
      );

  /// Keeps what is given of a recipe's choice. A [view] is also the units
  /// chosen last. Nothing is kept of a recipe that is not kept.
  Future<void> writeChoice(
    String household,
    String recipe, {
    required String? scale,
    required String? view,
    required String usualView,
  }) async {
    if (view != null) {
      await into(listChoices).insertOnConflictUpdate(
        ListChoicesCompanion.insert(
          household: household,
          amountView: Value(view),
        ),
      );
    }
    final copy =
        await (selectOnly(recipeCopies)
              ..addColumns([recipeCopies.id])
              ..where(
                recipeCopies.household.equals(household) &
                    recipeCopies.id.equals(recipe),
              ))
            .getSingleOrNull();
    if (copy == null) return;
    final kept =
        await (select(recipeChoices)..where(
              (row) =>
                  row.household.equals(household) & row.recipe.equals(recipe),
            ))
            .getSingleOrNull();
    final last = await (select(
      listChoices,
    )..where((row) => row.household.equals(household))).getSingleOrNull();
    await into(recipeChoices).insertOnConflictUpdate(
      RecipeChoiceRow(
        household: household,
        recipe: recipe,
        scale: scale ?? kept?.scale ?? '1',
        view: view ?? kept?.view ?? last?.amountView ?? usualView,
      ),
    );
  }

  /// Gives the large photo of one version of a recipe's, null for none.
  Stream<Uint8List?> watchLargePhoto(
    String household,
    String recipe,
    String version,
  ) => customSelect(
    'SELECT bytes FROM large_photos '
    'WHERE household = ?1 AND recipe = ?2 AND version = ?3',
    variables: [
      Variable.withString(household),
      Variable.withString(recipe),
      Variable.withString(version),
    ],
    readsFrom: {largePhotos},
  ).watchSingleOrNull().map((row) => row?.read<Uint8List>('bytes'));

  /// Marks a recipe's large photo of [version] as opened now. Says whether it
  /// is kept.
  Future<bool> markLargePhotoOpened(
    String household,
    String recipe,
    String version,
    DateTime now,
  ) async {
    final marked =
        await (update(largePhotos)..where(
              (row) =>
                  row.household.equals(household) &
                  row.recipe.equals(recipe) &
                  row.version.equals(version),
            ))
            .write(LargePhotosCompanion(openedAt: Value(now)));
    return marked > 0;
  }

  /// Writes a large photo, and deletes all but the [largePhotosKept] of its
  /// household opened last.
  Future<void> writeLargePhoto(LargePhotoRow photo) async {
    await into(largePhotos).insertOnConflictUpdate(photo);
    await customUpdate(
      'DELETE FROM large_photos WHERE household = ?1 AND recipe NOT IN '
      '(SELECT recipe FROM large_photos WHERE household = ?1 '
      // The one written stays, also when the clock has been set back.
      'ORDER BY recipe = ?2 DESC, opened_at DESC LIMIT $largePhotosKept)',
      variables: [
        Variable.withString(photo.household),
        Variable.withString(photo.recipe),
      ],
      updates: {largePhotos},
      updateKind: UpdateKind.delete,
    );
  }
}
