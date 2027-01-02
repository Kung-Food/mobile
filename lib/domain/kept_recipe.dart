import 'package:kung_food/domain/recipe.dart';

/// A recipe as the phone has it.
sealed class KeptRecipe {
  const KeptRecipe();
}

final class RecipeKept extends KeptRecipe {
  const RecipeKept(this.recipe);

  final Recipe recipe;
}

/// Kept, but not in a shape this app can read.
final class RecipeUnreadable extends KeptRecipe {
  const RecipeUnreadable([this.title]);

  final String? title;
}

final class RecipeNotKept extends KeptRecipe {
  const RecipeNotKept({this.isCopyWhole = false});

  /// Whether the kitchen's copy has every recipe, so that what it lacks is gone.
  final bool isCopyWhole;
}
