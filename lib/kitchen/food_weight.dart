import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/weight_source.dart';

/// A weight in grams, with the high end of a range, as the server gives it.
class FoodWeight {
  const FoodWeight(this.grams, {this.gramsTo, this.source = WeightSource.usda});

  final Rational grams;
  final Rational? gramsTo;
  final WeightSource source;
}
