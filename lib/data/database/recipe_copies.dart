import 'package:drift/drift.dart';

/// Every recipe of a household, as the server sent it.
@DataClassName('RecipeCopyRow')
class RecipeCopies extends Table {
  TextColumn get household => text()();
  TextColumn get id => text()();
  TextColumn get stamp => text()();

  /// The recipe's item in the recipe list, as JSON.
  TextColumn get listing => text()();

  /// What reading the recipe answers, as JSON.
  TextColumn get recipe => text()();

  @override
  Set<Column> get primaryKey => {household, id};
}
