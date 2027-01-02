import 'package:kung_food/domain/recipe_line.dart';

/// Ingredient lines that belong together.
class IngredientGroup {
  const IngredientGroup({this.name, this.lines = const []});

  final String? name;
  final List<RecipeLine> lines;
}
