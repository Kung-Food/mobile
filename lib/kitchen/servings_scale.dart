import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/quantity_display.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/scaled_yield.dart';
import 'package:kung_food/kitchen/unit_system.dart';

/// Scaling by servings.
abstract final class ServingsScale {
  /// The factor from the base yield amount to the wanted one. Refuses a base or
  /// a wanted amount of zero or less.
  static Rational calculateFactor(Rational baseAmount, Rational wanted) {
    _ensurePositive(baseAmount, 'baseAmount');
    _ensurePositive(wanted, 'wanted');
    return wanted.divideBy(baseAmount);
  }

  /// The amount, and the high end of a range, times the factor. Refuses a
  /// factor of zero or less.
  static ScaledYield scaleYield(
    Rational amount,
    Rational? amountTo,
    Rational factor,
  ) {
    _ensurePositive(factor, 'factor');
    return ScaledYield(
      amount * factor,
      amountTo == null ? null : amountTo * factor,
    );
  }

  /// The yield as shown, rounded as a count is.
  static String formatYield(ScaledYield scaled) {
    final to = scaled.amountTo;
    return QuantityDisplay.display(
      to == null
          ? Quantity.exact(scaled.amount)
          : Quantity.range(scaled.amount, to),
      UnitSystem.us,
    ).text;
  }

  static void _ensurePositive(Rational value, String name) {
    if (value.sign <= 0) {
      throw ArgumentError.value(value, name, 'is not above zero');
    }
  }
}
