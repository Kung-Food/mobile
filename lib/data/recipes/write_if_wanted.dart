import 'package:kung_food/data/database/kitchen_database.dart';

/// Runs a write in one transaction, or gives null, and writes nothing, when
/// the kitchen is no longer wanted or its database is closed.
Future<T?> writeIfWanted<T extends Object>(
  KitchenDatabase database,
  Future<bool> Function() isWanted,
  Future<T> Function() write,
) async {
  final done = await database.runIfOpen(
    () => database.transaction(
      () async => (value: await isWanted() ? await write() : null),
    ),
  );
  return done?.value;
}
