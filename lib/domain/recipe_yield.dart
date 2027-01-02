import 'package:kung_food/kitchen/rational.dart';

/// What a recipe makes. With no [amount] the [unit] is the whole of it.
class RecipeYield {
  const RecipeYield({this.amount, this.amountTo, this.unit});

  /// Above zero.
  final Rational? amount;

  /// The high end of a range such as 4 to 6.
  final Rational? amountTo;

  final String? unit;
}
