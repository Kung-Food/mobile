import 'package:kung_food/kitchen/rational.dart';

/// A recipe to open, and the scale to start it at when a line gave one.
class RecipeLink {
  const RecipeLink(this.id, {required this.title, this.startScale});

  final String id;
  final String title;
  final Rational? startScale;
}
