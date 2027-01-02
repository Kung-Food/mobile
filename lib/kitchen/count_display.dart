import 'package:kung_food/kitchen/display_amount.dart';
import 'package:kung_food/kitchen/display_form.dart';
import 'package:kung_food/kitchen/display_term.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/rational_rounding.dart';

/// Rounding of counts: the nearest eighth or third under one, the nearest half
/// from one, never zero for an amount above zero.
abstract final class CountDisplay {
  static final _half = Rational.fromInts(1, 2);

  static final _partsOfOne = [
    Rational.fromInts(1, 8),
    Rational.fromInts(1, 4),
    Rational.fromInts(1, 3),
    Rational.fromInts(3, 8),
    _half,
    Rational.fromInts(5, 8),
    Rational.fromInts(2, 3),
    Rational.fromInts(3, 4),
    Rational.fromInts(7, 8),
    Rational.one,
  ];

  static DisplayAmount roundCount(Rational count) {
    final rounded = count.sign > 0 && count < Rational.one
        ? _roundToPartOfOne(count)
        : RationalRounding.roundToNearest(count, _half);
    return DisplayAmount(DisplayForm.measure, [
      DisplayTerm(rounded, null),
    ], isExact: rounded == count);
  }

  /// The eighth or third nearest a count between zero and one; halfway rounds
  /// up.
  static Rational _roundToPartOfOne(Rational count) {
    var nearest = _partsOfOne.first;
    for (final part in _partsOfOne) {
      if (count * Rational.fromInts(2) >= nearest + part) nearest = part;
    }
    return nearest;
  }
}
