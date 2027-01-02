import 'package:kung_food/domain/step_piece.dart';

/// One step of a recipe.
class RecipeStep {
  const RecipeStep({
    required this.id,
    required this.text,
    this.pieces = const [],
  });

  final String id;
  final String text;

  /// The text in order, cut where it names an ingredient line.
  final List<StepPiece> pieces;
}
