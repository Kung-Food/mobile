import 'package:kung_food/domain/recipe_entry.dart';

/// The copy of a household's recipes as the phone has it at one moment.
class KeptCopy {
  const KeptCopy({
    required this.recipes,
    required this.total,
    required this.isWhole,
    this.leftOut = 0,
  });

  /// Those this app can read, in no order.
  final List<RecipeEntry> recipes;

  /// How many the server had when last asked.
  final int total;

  /// Whether it was ever whole, and all of it can be read.
  final bool isWhole;

  /// How many recipes the last sync could not read from the server.
  final int leftOut;

  int get kept => recipes.length;
}
