import 'package:drift/drift.dart';

/// What a person chose for a household's lists.
@DataClassName('ListChoiceRow')
class ListChoices extends Table {
  TextColumn get household => text()();

  /// Null is the default.
  TextColumn get recipeOrder => text().nullable()();

  /// The units chosen last, by the name of an `AmountView`; null until one is.
  TextColumn get amountView => text().nullable()();

  @override
  Set<Column> get primaryKey => {household};
}
