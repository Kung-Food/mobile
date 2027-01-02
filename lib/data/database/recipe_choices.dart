import 'package:drift/drift.dart';
// drift_dev looks here for the table that the constraint names.
// ignore: unused_import
import 'package:kung_food/data/database/recipe_copies.dart';

/// The scale and units a person chose for a recipe.
@DataClassName('RecipeChoiceRow')
class RecipeChoices extends Table {
  TextColumn get household => text()();
  TextColumn get recipe => text()();

  /// A fraction, such as "3/2".
  TextColumn get scale => text()();

  /// The name of an `AmountView`.
  TextColumn get view => text()();

  @override
  Set<Column> get primaryKey => {household, recipe};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (household, recipe) '
        'REFERENCES recipe_copies (household, id) ON DELETE CASCADE',
  ];
}
