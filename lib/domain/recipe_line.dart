import 'package:kung_food/domain/linked_recipe.dart';
import 'package:kung_food/kitchen/food_weight.dart';
import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/scale_mode.dart';

/// One ingredient line of a recipe.
class RecipeLine {
  const RecipeLine({
    required this.id,
    required this.text,
    this.food,
    this.note,
    this.quantity,
    this.weight,
    this.foodScaleMode = ScaleMode.linear,
    this.linkedRecipe,
    this.isAsWritten = false,
  });

  final String id;

  /// The line exactly as it was written.
  final String text;

  /// Null when the line is shown as its [text].
  final String? food;

  final String? note;
  final Quantity? quantity;
  final FoodWeight? weight;

  /// The scale mode of the line's food, which its [note] may change.
  final ScaleMode foodScaleMode;

  final LinkedRecipe? linkedRecipe;

  /// Whether the line has an amount that this app cannot show apart, so that
  /// its [text] is shown and never scaled.
  final bool isAsWritten;
}
