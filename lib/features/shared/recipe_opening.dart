import 'package:kung_food/data/recipes/recipe_opener.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/features/shared/failure_report.dart';

/// Does what opening a recipe asks of the server. A failure is reported and
/// shown nowhere.
Future<void> openRecipeAndReport(
  RecipeOpener opener,
  Kitchen kitchen,
  String recipeId,
) => reportFailure(
  opener.openRecipe(kitchen, recipeId),
  doing: 'while opening a recipe',
);
