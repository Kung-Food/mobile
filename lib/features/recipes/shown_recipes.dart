import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/person.dart';
import 'package:kung_food/domain/recipe_entry.dart';
import 'package:kung_food/domain/recipe_filters.dart';
import 'package:kung_food/domain/recipe_match.dart';
import 'package:kung_food/domain/recipe_order.dart';
import 'package:kung_food/features/recipes/kept_recipes.dart';
import 'package:kung_food/features/recipes/recipe_choices.dart';
import 'package:kung_food/features/recipes/recipe_hits.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'shown_recipes.g.dart';

/// What the list shows, worked out from what is kept and what is chosen.
class ShownRecipes {
  const ShownRecipes({
    required this.rows,
    required this.matches,
    required this.found,
    required this.total,
    required this.term,
    required this.filters,
    required this.order,
  });

  /// Filtered and in order.
  final List<RecipeEntry> rows;

  /// Where a search found a recipe, by recipe id.
  final Map<String, RecipeMatch> matches;

  /// What the search found, or every recipe, before the filters.
  final List<RecipeEntry> found;

  /// How many recipes the household has.
  final int total;

  /// The search these are the answer to, empty for none.
  final String term;

  final RecipeFilters filters;

  /// Null is the best match first.
  final RecipeOrder? order;
}

/// Gives everyone with a verdict on a recipe of the kitchen, by name.
@riverpod
List<Person> recipePeople(Ref ref, Kitchen kitchen) =>
    listPeople(ref.watch(keptCopyProvider(kitchen)).value?.recipes ?? const []);

/// Gives each person's colour, by eater id.
@riverpod
Map<String, int> personColours(Ref ref, Kitchen kitchen) {
  final people = ref.watch(recipePeopleProvider(kitchen));
  return {
    for (final person in people) person.id: chooseTone(people, person.id),
  };
}

/// Gives what the list shows, null until the phone has read it.
@riverpod
ShownRecipes? shownRecipes(Ref ref, Kitchen kitchen) {
  final recipes = ref.watch(keptCopyProvider(kitchen)).value?.recipes;
  final kept = ref.watch(keptOrderProvider(kitchen)).value;
  final answer = ref.watch(recipeHitsProvider(kitchen)).value;
  final choice = ref.watch(recipeChoicesProvider(kitchen));
  if (recipes == null || kept == null || answer == null) return null;

  final cookbooks = ref.watch(keptCookbooksProvider(kitchen)).value;
  final filters = choice.filters.leaveOutGone(
    people: {
      for (final person in ref.watch(recipePeopleProvider(kitchen))) person.id,
    },
    cookbooks: cookbooks == null
        ? null
        : {for (final cookbook in cookbooks) cookbook.id},
  );

  var found = recipes;
  final matches = <String, RecipeMatch>{};
  if (answer.hits case final hits?) {
    final byId = {for (final recipe in recipes) recipe.id: recipe};
    found = [for (final hit in hits) ?byId[hit.recipeId]];
    for (final hit in hits) {
      if (hit.match case final match?) matches[hit.recipeId] = match;
    }
  }
  final order = answer.hits == null ? kept : choice.searchOrder;
  final filtered = filters.filterRecipes(found);
  return ShownRecipes(
    rows: order == null ? filtered : sortRecipes(filtered, order),
    matches: matches,
    found: found,
    total: recipes.length,
    term: answer.term,
    filters: filters,
    order: order,
  );
}
