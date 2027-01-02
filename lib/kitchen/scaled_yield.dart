import 'package:kung_food/kitchen/rational.dart';

/// A recipe's yield amount, or its range, after scaling.
class ScaledYield {
  const ScaledYield(this.amount, this.amountTo);

  final Rational amount;
  final Rational? amountTo;
}
