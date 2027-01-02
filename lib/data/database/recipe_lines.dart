import 'package:drift/drift.dart';
// drift_dev looks here for the table that the constraint names.
// ignore: unused_import
import 'package:kung_food/data/database/recipe_copies.dart';

/// The lines of each recipe that a search reads.
@DataClassName('RecipeLineRow')
class RecipeLines extends Table {
  TextColumn get household => text()();
  TextColumn get recipe => text()();
  IntColumn get position => integer()();

  /// The name of a `MatchKind`.
  TextColumn get kind => text()();

  TextColumn get content => text().named('text')();
  TextColumn get folded => text()();

  @override
  Set<Column> get primaryKey => {household, recipe, position};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (household, recipe) '
        'REFERENCES recipe_copies (household, id) ON DELETE CASCADE',
  ];
}
