import 'package:kung_food/domain/cook_summary.dart';
import 'package:kung_food/domain/food_conflict.dart';
import 'package:kung_food/domain/ingredient_group.dart';
import 'package:kung_food/domain/nutrition.dart';
import 'package:kung_food/domain/recipe_source.dart';
import 'package:kung_food/domain/recipe_yield.dart';
import 'package:kung_food/domain/step_group.dart';

/// A recipe as its page shows it.
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    this.recipeYield,
    this.prepMinutes,
    this.cookMinutes,
    this.totalMinutes,
    this.ingredientGroups = const [],
    this.stepGroups = const [],
    this.notes = const [],
    this.tags = const [],
    this.cookSummary,
    this.foodConflicts = const [],
    this.nutrition,
    this.source,
    this.copiedFrom,
    this.photoVersion,
  });

  final String id;
  final String title;
  final RecipeYield? recipeYield;
  final int? prepMinutes;
  final int? cookMinutes;
  final int? totalMinutes;
  final List<IngredientGroup> ingredientGroups;
  final List<StepGroup> stepGroups;
  final List<String> notes;
  final List<String> tags;

  /// Null for a recipe never cooked.
  final CookSummary? cookSummary;

  final List<FoodConflict> foodConflicts;
  final Nutrition? nutrition;
  final RecipeSource? source;

  /// The name of the household this one is a copy from.
  final String? copiedFrom;

  /// Null when the recipe has no photo that is ready.
  final String? photoVersion;
}
