import 'package:kung_food/kitchen/display_amount.dart';
import 'package:kung_food/kitchen/display_form.dart';
import 'package:kung_food/kitchen/display_term.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/rational_rounding.dart';
import 'package:kung_food/kitchen/unit.dart';

/// Rounding of US weights, given in ounces.
abstract final class UsWeightDisplay {
  static final _quarter = Rational.fromInts(1, 4);
  static final _half = Rational.fromInts(1, 2);
  static final _third = Rational.fromInts(1, 3);
  static final _pound = Rational.fromInts(16);

  static DisplayAmount roundOunces(Rational ounces) {
    if (ounces.sign == 0) {
      return _buildAmount([
        DisplayTerm(Rational.zero, Unit.ounce),
      ], isExact: true);
    }
    final pounds = ounces.divideBy(_pound);
    if (RationalRounding.isMultipleOf(pounds, _quarter) ||
        RationalRounding.isMultipleOf(pounds, _third)) {
      return _buildAmount([DisplayTerm(pounds, Unit.pound)], isExact: true);
    }
    final step = ounces < Rational.one
        ? _quarter
        : ounces < _pound
        ? _half
        : Rational.one;
    final rounded = RationalRounding.roundToNearest(ounces, step);
    if (rounded.sign == 0) return DisplayAmount.pinch();
    final isExact = rounded == ounces;
    final roundedPounds = rounded.divideBy(_pound);
    if (RationalRounding.isMultipleOf(roundedPounds, _quarter)) {
      return _buildAmount([
        DisplayTerm(roundedPounds, Unit.pound),
      ], isExact: isExact);
    }
    if (rounded < _pound) {
      return _buildAmount([DisplayTerm(rounded, Unit.ounce)], isExact: isExact);
    }
    final whole = Rational(RationalRounding.floor(roundedPounds), BigInt.one);
    return _buildAmount([
      DisplayTerm(whole, Unit.pound),
      DisplayTerm(rounded - whole * _pound, Unit.ounce),
    ], isExact: isExact);
  }

  static DisplayAmount _buildAmount(
    List<DisplayTerm> terms, {
    required bool isExact,
  }) => DisplayAmount(DisplayForm.measure, terms, isExact: isExact);
}
