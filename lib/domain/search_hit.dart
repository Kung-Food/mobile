import 'package:kung_food/domain/recipe_match.dart';

/// A recipe a search found.
class SearchHit {
  const SearchHit(this.recipeId, {this.match});

  final String recipeId;

  /// Null when the words are in different lines.
  final RecipeMatch? match;
}
