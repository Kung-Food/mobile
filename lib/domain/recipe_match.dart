import 'package:kung_food/domain/match_kind.dart';

/// The line of a recipe that has every word of a search.
class RecipeMatch {
  const RecipeMatch({required this.kind, required this.text});

  final MatchKind kind;
  final String text;
}
