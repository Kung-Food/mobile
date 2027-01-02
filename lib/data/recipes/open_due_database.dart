import 'package:kung_food/data/database/kitchen_database.dart';
import 'package:kung_food/data/database/kitchen_databases.dart';
import 'package:kung_food/data/kitchens/kitchen_store.dart';
import 'package:kung_food/data/session/sign_in_sessions.dart';
import 'package:kung_food/data/session/token_store.dart';
import 'package:kung_food/domain/kitchen.dart';

/// Gives the database of a kitchen, null when it is not to be synced.
Future<KitchenDatabase?> openDueDatabase(
  KitchenStore store,
  SignInSessions sessions,
  KitchenDatabases databases,
  Kitchen kitchen,
) async {
  final key = TokenStore.buildKey(kitchen.server, kitchen.accountId);
  final generation = sessions.locks.readGeneration(key);
  final list = await store.readKitchens();
  // No await from here to the database: a sign-out meanwhile has deleted it.
  if (!list.isDue(kitchen) ||
      sessions.locks.readGeneration(key) != generation) {
    return null;
  }
  return databases.openDatabase(kitchen.server, kitchen.accountId);
}
