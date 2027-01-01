import 'package:kung_food/kitchen/dimension.dart';
import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/quantity_kind.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/unit.dart';

/// Scaling from the amount of one ingredient on hand.
abstract final class AnchorScale {
  static final _tolerance = Rational.fromInts(1, 10);

  static final _multipliers = [
    Rational.fromInts(1, 4),
    Rational.fromInts(1, 3),
    Rational.fromInts(1, 2),
    Rational.fromInts(2, 3),
    Rational.fromInts(3, 4),
    for (var halves = 2; halves <= 20; halves++) Rational.fromInts(halves, 2),
  ];

  /// The amount on hand over the line's amount (the low end of a range), within
  /// one dimension. Null for a to-taste line, two dimensions, or an amount of
  /// zero or less.
  static Rational? calculateFactor(
    Quantity line,
    Rational have,
    Unit? haveUnit,
  ) {
    if (line.kind == QuantityKind.toTaste ||
        line.lo.sign <= 0 ||
        have.sign <= 0) {
      return null;
    }
    if (line.dimension != (haveUnit?.dimension ?? Dimension.count)) return null;
    final lineUnit = line.unit;
    return lineUnit != null && haveUnit != null
        ? (have * haveUnit.toBase).divideBy(line.lo * lineUnit.toBase)
        : have.divideBy(line.lo);
  }

  /// The weight on hand over the line's weight in grams, for a line written as
  /// a count or a volume. Null for any other line, or a weight of zero or less.
  static Rational? calculateFactorByWeight(
    Quantity line,
    Rational have,
    Unit haveUnit,
    Rational lineGrams,
  ) =>
      _isCountable(line) &&
          have.sign > 0 &&
          haveUnit.dimension == Dimension.mass &&
          lineGrams.sign > 0
      ? (have * haveUnit.toBase).divideBy(lineGrams)
      : null;

  /// A weight on hand over the line's low end times the weight of one, both in
  /// the same unit, for a line written as a count or a volume.
  static Rational? calculateFactorByEach(
    Quantity line,
    Rational have,
    Rational each,
  ) => _isCountable(line) && have.sign > 0 && each.sign > 0
      ? have.divideBy(line.lo * each)
      : null;

  /// The nearest of ¼, ⅓, ½, ⅔, ¾ and every half from 1 to 10, when it is not
  /// the factor itself and is within a tenth of it. Two equally near give the
  /// smaller.
  static Rational? offerMultiplier(Rational factor) {
    var nearest = _multipliers.first;
    for (final multiplier in _multipliers) {
      if (_measureDistance(multiplier, factor) <
          _measureDistance(nearest, factor)) {
        nearest = multiplier;
      }
    }
    return nearest != factor &&
            _measureDistance(nearest, factor).divideBy(factor) <= _tolerance
        ? nearest
        : null;
  }

  static bool _isCountable(Quantity line) =>
      line.kind != QuantityKind.toTaste &&
      line.lo.sign > 0 &&
      line.dimension != Dimension.mass;

  static Rational _measureDistance(Rational a, Rational b) =>
      a > b ? a - b : b - a;
}
