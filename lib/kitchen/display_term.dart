import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/unit.dart';

/// One measure of a shown amount. A count has no [unit].
class DisplayTerm {
  const DisplayTerm(this.amount, this.unit);

  final Rational amount;
  final Unit? unit;
}
