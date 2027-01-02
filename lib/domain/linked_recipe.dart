import 'package:kung_food/kitchen/rational.dart';

/// A recipe of the household that an ingredient line uses.
class LinkedRecipe {
  const LinkedRecipe({required this.id, required this.title, this.factor});

  final String id;
  final String title;

  /// How much of it the line asks for; null when the server cannot tell.
  final Rational? factor;
}
