import 'package:kung_food/kitchen/rational.dart';

/// Rounding of exact fractions, for display.
abstract final class RationalRounding {
  static BigInt floor(Rational value) {
    final quotient = value.numerator ~/ value.denominator;
    return value.numerator.remainder(value.denominator).isNegative
        ? quotient - BigInt.one
        : quotient;
  }

  static BigInt ceil(Rational value) =>
      -floor(Rational(-value.numerator, value.denominator));

  /// The multiple of [step] nearest the value; halfway rounds up.
  static Rational roundToNearest(Rational value, Rational step) =>
      Rational(
        floor(value.divideBy(step) + Rational.fromInts(1, 2)),
        BigInt.one,
      ) *
      step;

  static bool isMultipleOf(Rational value, Rational step) =>
      value.divideBy(step).denominator == BigInt.one;
}
