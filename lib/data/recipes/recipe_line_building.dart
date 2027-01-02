import 'package:kung_food/data/api/generated/recipes/models/recipe_detail.dart';
import 'package:kung_food/data/database/kitchen_database.dart';
import 'package:kung_food/domain/match_kind.dart';
import 'package:kung_food/domain/search_words.dart';

/// Makes the lines of a recipe that a search reads, the title first.
List<RecipeLineRow> buildRecipeLines(String household, RecipeDetail recipe) {
  final lines = [
    (MatchKind.title, recipe.title),
    for (final tag in recipe.tags ?? const <String>[]) (MatchKind.tag, tag),
    for (final group in recipe.ingredientGroups)
      for (final line in group.lines) (MatchKind.ingredient, line.text),
    for (final note in recipe.notes ?? const <String>[]) (MatchKind.note, note),
    for (final group in recipe.stepGroups)
      for (final step in group.steps) (MatchKind.step, step.text),
  ];
  return [
    for (final (position, (kind, text)) in lines.indexed)
      RecipeLineRow(
        household: household,
        recipe: recipe.id,
        position: position,
        kind: kind.name,
        content: text,
        folded: foldForSearch(text),
      ),
  ];
}
