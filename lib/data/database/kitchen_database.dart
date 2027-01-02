import 'dart:async';

import 'package:drift/drift.dart';
import 'package:kung_food/data/database/cookbook_copies.dart';
import 'package:kung_food/data/database/large_photos.dart';
import 'package:kung_food/data/database/list_choices.dart';
import 'package:kung_food/data/database/recipe_choices.dart';
import 'package:kung_food/data/database/recipe_copies.dart';
import 'package:kung_food/data/database/recipe_dao.dart';
import 'package:kung_food/data/database/recipe_lines.dart';
import 'package:kung_food/data/database/recipe_page_dao.dart';
import 'package:kung_food/data/database/recipe_photos.dart';
import 'package:kung_food/data/database/recipe_syncs.dart';

part 'kitchen_database.g.dart';

/// The database of one account on one server.
@DriftDatabase(
  tables: [
    RecipeCopies,
    RecipeLines,
    RecipePhotos,
    CookbookCopies,
    RecipeSyncs,
    ListChoices,
    RecipeChoices,
    LargePhotos,
  ],
  daos: [RecipeDao, RecipePageDao],
)
class KitchenDatabase extends _$KitchenDatabase {
  KitchenDatabase(super.executor);

  final Set<Future<void>> _working = {};
  bool _isClosing = false;

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, _) => transaction(() async {
      await migrator.createTable(recipeChoices);
      await migrator.createTable(largePhotos);
      // The version is written after the transaction, so this may run twice.
      final added = await customSelect(
        "SELECT 1 FROM pragma_table_info('list_choices') "
        "WHERE name = 'amount_view'",
      ).get();
      if (added.isEmpty) {
        await migrator.addColumn(listChoices, listChoices.amountView);
      }
    }),
    beforeOpen: (_) async {
      await customStatement('PRAGMA journal_mode = WAL');
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Runs [work], which [close] then waits for. Gives null, and runs nothing,
  /// once the database is closed: a write that comes after a sign-out is
  /// expected and dropped.
  Future<T?> runIfOpen<T extends Object>(Future<T> Function() work) async {
    if (_isClosing) return null;
    final done = Completer<void>();
    _working.add(done.future);
    try {
      return await work();
    } finally {
      done.complete();
      _working.remove(done.future);
    }
  }

  /// Says whether SQLite finds the whole file sound.
  Future<bool> checkIsSound() async {
    final found = await runIfOpen(
      () => customSelect('PRAGMA quick_check(1)').get(),
    );
    return found == null || found.single.data.values.single == 'ok';
  }

  /// Deletes what is kept of households that are not among [households].
  Future<void> deleteOtherHouseholds(Set<String> households) =>
      transaction(() async {
        // Lines, photos and choices go with their recipes.
        await (delete(
          recipeCopies,
        )..where((row) => row.household.isNotIn(households))).go();
        await (delete(
          cookbookCopies,
        )..where((row) => row.household.isNotIn(households))).go();
        await (delete(
          recipeSyncs,
        )..where((row) => row.household.isNotIn(households))).go();
        await (delete(
          listChoices,
        )..where((row) => row.household.isNotIn(households))).go();
      });

  /// Waits for the work under way and for the file to be closed, and for no
  /// listener.
  @override
  Future<void> close() async {
    _isClosing = true;
    await Future.wait(_working.toList());
    // Drift's close ends only once every listener of a stream was told, which a
    // paused one, such as that of a covered page, never is.
    unawaited(streamQueries.close());
    await executor.close();
  }
}
