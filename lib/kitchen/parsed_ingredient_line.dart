import 'package:kung_food/kitchen/quantity.dart';

/// An ingredient line as read. A line that could not be read has only its
/// [original] text.
class ParsedIngredientLine {
  const ParsedIngredientLine(
    this.original, {
    this.quantity,
    this.food,
    this.note,
  });

  final String original;

  /// The amount and unit, if the line has one.
  final Quantity? quantity;

  final String? food;

  /// What follows the food, such as a preparation.
  final String? note;

  bool get isParsed => food != null;
}
