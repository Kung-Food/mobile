import 'package:kung_food/domain/recipe_filters.dart';
import 'package:kung_food/domain/recipe_order.dart';

/// What a person has typed and chosen to narrow and sort the list.
class RecipeChoice {
  const RecipeChoice({
    this.term = '',
    this.filters = const RecipeFilters(),
    this.searchOrder,
  });

  final String term;
  final RecipeFilters filters;

  /// The order picked for a search; null is the best match first.
  final RecipeOrder? searchOrder;
}
