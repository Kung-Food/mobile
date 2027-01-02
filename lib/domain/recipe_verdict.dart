import 'package:kung_food/domain/verdict_kind.dart';

/// A person's newest verdict on a recipe.
class RecipeVerdict {
  const RecipeVerdict({
    required this.eaterId,
    required this.eaterName,
    required this.kind,
  });

  final String eaterId;
  final String eaterName;
  final VerdictKind kind;
}
