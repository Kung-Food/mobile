import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/recipe_entry.dart';
import 'package:kung_food/features/recipes/kept_recipes.dart';
import 'package:kung_food/ui/app_photo.dart';

/// A recipe's photo as it arrives. Only this is built again when it does.
class RecipePicture extends ConsumerWidget {
  const RecipePicture({required this.kitchen, required this.recipe, super.key});

  final Kitchen kitchen;
  final RecipeEntry recipe;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppPhoto(
    title: recipe.title,
    bytes: switch (recipe.photoVersion) {
      null => null,
      final version =>
        ref.watch(keptPhotoProvider(kitchen, recipe.id, version)).value,
    },
  );
}
