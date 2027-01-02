import 'package:kung_food/data/recipes/recipe_repository.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/recipe_filters.dart';
import 'package:kung_food/domain/recipe_order.dart';
import 'package:kung_food/features/recipes/recipe_choice.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'recipe_choices.g.dart';

/// Holds the search, filters and sort of a kitchen's list while it is open.
@riverpod
class RecipeChoices extends _$RecipeChoices {
  @override
  RecipeChoice build(Kitchen kitchen) => const RecipeChoice();

  /// Takes what is typed. A search with no text ends the order picked for it.
  void changeTerm(String term) {
    final typed = term.trim();
    state = RecipeChoice(
      term: typed,
      filters: state.filters,
      searchOrder: typed.isEmpty ? null : state.searchOrder,
    );
  }

  void changeFilters(RecipeFilters filters) => state = RecipeChoice(
    term: state.term,
    filters: filters,
    searchOrder: state.searchOrder,
  );

  /// Ends the search and the filters.
  void clearAll() => state = const RecipeChoice();

  /// Sorts by [order], which is also kept as the list's own. Null is the best
  /// match of a search, which is not kept.
  Future<void> chooseOrder(RecipeOrder? order) async {
    final ref = this.ref;
    if (state.term.isNotEmpty) {
      state = RecipeChoice(
        term: state.term,
        filters: state.filters,
        searchOrder: order,
      );
    }
    if (order == null) return;
    final repository = await ref.read(recipeRepositoryProvider(kitchen).future);
    await repository.keepOrder(order);
  }
}
