import 'package:drift/drift.dart';

/// The cookbooks of a household, in the server's order.
@DataClassName('CookbookCopyRow')
class CookbookCopies extends Table {
  TextColumn get household => text()();
  TextColumn get id => text()();
  IntColumn get position => integer()();
  TextColumn get listing => text()();

  @override
  Set<Column> get primaryKey => {household, id};
}
