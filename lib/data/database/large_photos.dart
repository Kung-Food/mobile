import 'package:drift/drift.dart';
// drift_dev looks here for the table that the constraint names.
// ignore: unused_import
import 'package:kung_food/data/database/recipe_copies.dart';

/// The large photo of each recipe opened lately.
@DataClassName('LargePhotoRow')
class LargePhotos extends Table {
  TextColumn get household => text()();
  TextColumn get recipe => text()();
  TextColumn get version => text()();
  BlobColumn get bytes => blob()();
  DateTimeColumn get openedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {household, recipe};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (household, recipe) '
        'REFERENCES recipe_copies (household, id) ON DELETE CASCADE',
  ];
}
