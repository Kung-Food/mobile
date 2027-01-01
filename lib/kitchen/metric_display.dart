import 'package:kung_food/kitchen/display_amount.dart';
import 'package:kung_food/kitchen/display_form.dart';
import 'package:kung_food/kitchen/display_term.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/rational_rounding.dart';
import 'package:kung_food/kitchen/unit.dart';
import 'package:kung_food/kitchen/us_volume_display.dart';

/// Rounding of metric volumes in millilitres and masses in grams. A volume
/// under one US tablespoon is shown in teaspoons.
abstract final class MetricDisplay {
  static final _thousand = Rational.fromInts(1000);

  static final _volumeBands = [
    _makeBand(30, 1),
    _makeBand(100, 5),
    _makeBand(250, 10),
  ];

  static final _massBands = [
    _makeBand(10, 1),
    _makeBand(100, 5),
    _makeBand(500, 10),
  ];

  static final _lastStep = Rational.fromInts(25);

  static DisplayAmount roundVolume(Rational milliliters, Rational tolerance) =>
      milliliters.sign > 0 && milliliters < Unit.tablespoon.toBase
      ? UsVolumeDisplay.roundTeaspoons(
          milliliters.divideBy(Unit.teaspoon.toBase),
          tolerance,
        )
      : _round(milliliters, _volumeBands, Unit.milliliter, Unit.liter);

  static DisplayAmount roundMass(Rational grams) =>
      _round(grams, _massBands, Unit.gram, Unit.kilogram);

  static ({Rational upTo, Rational step}) _makeBand(int upTo, int step) =>
      (upTo: Rational.fromInts(upTo), step: Rational.fromInts(step));

  static DisplayAmount _round(
    Rational amount,
    List<({Rational upTo, Rational step})> bands,
    Unit small,
    Unit large,
  ) {
    if (amount.sign == 0) {
      return _buildAmount(Rational.zero, small, isExact: true);
    }
    var step = _lastStep;
    for (final band in bands) {
      if (amount <= band.upTo) {
        step = band.step;
        break;
      }
    }
    final rounded = RationalRounding.roundToNearest(amount, step);
    if (rounded.sign == 0) return DisplayAmount.pinch();
    final unit = rounded >= _thousand ? large : small;
    return _buildAmount(
      rounded.divideBy(unit.toBase),
      unit,
      isExact: rounded == amount,
    );
  }

  static DisplayAmount _buildAmount(
    Rational amount,
    Unit unit, {
    required bool isExact,
  }) => DisplayAmount(DisplayForm.measure, [
    DisplayTerm(amount, unit),
  ], isExact: isExact);
}
