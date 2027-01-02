import 'package:drift/drift.dart';

/// How far the copy of each household's recipes is.
@DataClassName('RecipeSyncRow')
class RecipeSyncs extends Table {
  TextColumn get household => text()();

  /// How many recipes the server had at the last look.
  IntColumn get total => integer()();

  /// How many recipes the last sync left out, as not understood.
  IntColumn get leftOut => integer().withDefault(const Constant(0))();

  /// Null until the first whole sync.
  DateTimeColumn get syncedAt => dateTime().nullable()();

  /// The app's API level that the copies are read for.
  IntColumn get appLevel => integer()();

  @override
  Set<Column> get primaryKey => {household};
}
