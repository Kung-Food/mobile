import 'package:kung_food/kitchen/count_display.dart';
import 'package:kung_food/kitchen/dimension.dart';
import 'package:kung_food/kitchen/display_amount.dart';
import 'package:kung_food/kitchen/display_tolerance.dart';
import 'package:kung_food/kitchen/displayed_quantity.dart';
import 'package:kung_food/kitchen/metric_display.dart';
import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/quantity_kind.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/unit.dart';
import 'package:kung_food/kitchen/unit_system.dart';
import 'package:kung_food/kitchen/us_volume_display.dart';
import 'package:kung_food/kitchen/us_weight_display.dart';

/// Shows a quantity in a unit system: converts within its dimension, then
/// rounds. The tolerance applies to US volumes and to metric volumes under a
/// tablespoon. Volume is never converted to weight here.
abstract final class QuantityDisplay {
  static DisplayedQuantity display(
    Quantity quantity,
    UnitSystem view, [
    Rational? tolerance,
  ]) {
    final allowed = tolerance ?? DisplayTolerance.standard;
    if (allowed.sign < 0) {
      throw ArgumentError.value(allowed, 'tolerance', 'is negative');
    }
    if (quantity.kind == QuantityKind.toTaste) {
      return const DisplayedQuantity.toTaste();
    }
    return switch ((quantity.dimension, view)) {
      (Dimension.count, _) => _displayRangeEnds(
        quantity,
        CountDisplay.roundCount,
      ),
      (Dimension.volume, UnitSystem.us) => UsVolumeDisplay.display(
        quantity.convertTo(Unit.teaspoon),
        allowed,
      ),
      (Dimension.volume, UnitSystem.metric) => _displayRangeEnds(
        quantity.convertTo(Unit.milliliter),
        (milliliters) => MetricDisplay.roundVolume(milliliters, allowed),
      ),
      (Dimension.mass, UnitSystem.us) => _displayRangeEnds(
        quantity.convertTo(Unit.ounce),
        UsWeightDisplay.roundOunces,
      ),
      (Dimension.mass, UnitSystem.metric) => _displayRangeEnds(
        quantity.convertTo(Unit.gram),
        MetricDisplay.roundMass,
      ),
    };
  }

  static DisplayedQuantity _displayRangeEnds(
    Quantity quantity,
    DisplayAmount Function(Rational) round,
  ) {
    final high = quantity.hi;
    return DisplayedQuantity(
      quantity.kind,
      round(quantity.lo),
      high == null ? null : round(high),
    );
  }
}
