import 'package:kung_food/domain/nutrient.dart';

/// What a recipe holds, as the server estimates it.
class Nutrition {
  const Nutrition({
    required this.isPerServing,
    required this.counted,
    required this.lines,
    this.notCounted = const [],
    this.nutrients = const [],
  });

  /// Whether the figures are for one serving and not the whole recipe.
  final bool isPerServing;

  /// How many of the [lines] ingredient lines the figures are from.
  final int counted;

  final int lines;

  /// The lines that are not counted, as written.
  final List<String> notCounted;

  final List<Nutrient> nutrients;
}
