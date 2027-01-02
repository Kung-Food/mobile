import 'dart:typed_data';

import 'package:kung_food/data/recipes/recipe_repository.dart';
import 'package:kung_food/data/recipes/recipe_syncer.dart';
import 'package:kung_food/domain/cookbook_entry.dart';
import 'package:kung_food/domain/kept_copy.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/recipe_order.dart';
import 'package:kung_food/domain/sync_status.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'kept_recipes.g.dart';

/// Gives a kitchen's copy of the recipes.
@riverpod
Stream<KeptCopy> keptCopy(Ref ref, Kitchen kitchen) async* {
  final repository = await ref.watch(recipeRepositoryProvider(kitchen).future);
  yield* repository.watchCopy();
}

@riverpod
Stream<List<CookbookEntry>> keptCookbooks(Ref ref, Kitchen kitchen) async* {
  final repository = await ref.watch(recipeRepositoryProvider(kitchen).future);
  yield* repository.watchCookbooks();
}

@riverpod
Stream<RecipeOrder> keptOrder(Ref ref, Kitchen kitchen) async* {
  final repository = await ref.watch(recipeRepositoryProvider(kitchen).future);
  yield* repository.watchOrder();
}

/// Gives the list photo of one version of a recipe's, null while it is not on
/// the phone.
@riverpod
Stream<Uint8List?> keptPhoto(
  Ref ref,
  Kitchen kitchen,
  String recipeId,
  String version,
) async* {
  final repository = await ref.watch(recipeRepositoryProvider(kitchen).future);
  yield* repository.watchPhoto(recipeId, version);
}

@riverpod
Stream<SyncStatus> syncStatus(Ref ref, Kitchen kitchen) =>
    ref.watch(recipeSyncerProvider).watchStatus(kitchen);
