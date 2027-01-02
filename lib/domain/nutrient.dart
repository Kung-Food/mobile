import 'package:kung_food/domain/nutrient_kind.dart';

/// One figure of a recipe's nutrition.
class Nutrient {
  const Nutrient({
    required this.kind,
    required this.shown,
    required this.isPartial,
  });

  final NutrientKind kind;

  /// The amount rounded by the server, without its unit.
  final String shown;

  /// Whether some lines have no figure, so that there is at least this much.
  final bool isPartial;
}
