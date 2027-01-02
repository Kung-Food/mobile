import 'dart:typed_data';

import 'package:kung_food/data/recipes/recipe_repository.dart';
import 'package:kung_food/domain/amount_view.dart';
import 'package:kung_food/domain/kept_recipe.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/scale_choice.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'recipe_page.g.dart';

/// Gives a recipe as the phone has it.
@riverpod
Stream<KeptRecipe> keptRecipe(
  Ref ref,
  Kitchen kitchen,
  String recipeId,
) async* {
  final repository = await ref.watch(recipeRepositoryProvider(kitchen).future);
  yield* repository.watchRecipe(recipeId);
}

/// Gives the large photo of one version of a recipe's, null while it is not on
/// the phone.
@riverpod
Stream<Uint8List?> keptLargePhoto(
  Ref ref,
  Kitchen kitchen,
  String recipeId,
  String version,
) async* {
  final repository = await ref.watch(recipeRepositoryProvider(kitchen).future);
  yield* repository.watchLargePhoto(recipeId, version);
}

/// Gives the names of the cookbooks a recipe is in.
@riverpod
Stream<List<String>> keptCookbookNames(
  Ref ref,
  Kitchen kitchen,
  String recipeId,
) async* {
  final repository = await ref.watch(recipeRepositoryProvider(kitchen).future);
  yield* repository.watchCookbookNames(recipeId);
}

/// The scale and units kept for a recipe.
@riverpod
class KeptChoice extends _$KeptChoice {
  @override
  Stream<ScaleChoice> build(Kitchen kitchen, String recipeId) async* {
    final repository = await ref.watch(
      recipeRepositoryProvider(kitchen).future,
    );
    yield* repository.watchChoice(recipeId);
  }

  /// Keeps the scale and units of a page a person chose on.
  Future<void> keepChoice({
    required Rational scale,
    required AmountView view,
  }) async {
    final opening = ref.read(recipeRepositoryProvider(kitchen).future);
    await (await opening).keepChoice(recipeId, scale: scale, view: view);
  }
}
