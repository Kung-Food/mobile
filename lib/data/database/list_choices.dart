import 'package:drift/drift.dart';

/// What a person chose for a household's lists.
@DataClassName('ListChoiceRow')
class ListChoices extends Table {
  TextColumn get household => text()();

  /// Null is the default.
  TextColumn get recipeOrder => text().nullable()();

  @override
  Set<Column> get primaryKey => {household};
}
