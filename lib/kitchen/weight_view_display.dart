import 'package:kung_food/kitchen/dimension.dart';
import 'package:kung_food/kitchen/display_amount.dart';
import 'package:kung_food/kitchen/display_form.dart';
import 'package:kung_food/kitchen/displayed_quantity.dart';
import 'package:kung_food/kitchen/food_weight.dart';
import 'package:kung_food/kitchen/metric_display.dart';
import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/quantity_kind.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/scale_mode.dart';
import 'package:kung_food/kitchen/scale_mode_display.dart';
import 'package:kung_food/kitchen/unit.dart';
import 'package:kung_food/kitchen/unit_system.dart';
import 'package:kung_food/kitchen/us_weight_display.dart';
import 'package:kung_food/kitchen/weight_source.dart';
import 'package:kung_food/kitchen/weight_view_amount.dart';

/// Shows a line by weight, in grams or ounces and pounds. A volume under one US
/// tablespoon stays a volume.
abstract final class WeightViewDisplay {
  /// A count line with no weight to show is shown by its [mode]. A fixed line
  /// is weighed as written; a to-taste one reads to taste.
  static WeightViewAmount display(
    Quantity quantity,
    FoodWeight? estimate,
    Rational scale, {
    UnitSystem units = UnitSystem.metric,
    Rational? tolerance,
    ScaleMode mode = ScaleMode.linear,
  }) {
    if (mode == ScaleMode.toTaste && scale != Rational.one) {
      return WeightViewAmount(
        ScaleModeDisplay.display(quantity, scale, mode, units, tolerance),
        isEstimate: false,
      );
    }
    final factor = mode == ScaleMode.fixed ? Rational.one : scale;
    final scaled = quantity.scale(factor);
    if (estimate != null &&
        scaled.kind != QuantityKind.toTaste &&
        scaled.dimension != Dimension.mass &&
        !_isUnderATablespoon(scaled)) {
      final weight = _displayWeight(estimate, factor, units);
      if (weight != null) {
        return WeightViewAmount(
          weight,
          isEstimate: estimate.source == WeightSource.usda,
        );
      }
    }
    return WeightViewAmount(
      ScaleModeDisplay.display(quantity, factor, mode, units, tolerance),
      isEstimate: false,
    );
  }

  static bool _isUnderATablespoon(Quantity scaled) {
    if (scaled.dimension != Dimension.volume) return false;
    final milliliters = scaled.convertTo(Unit.milliliter);
    return (milliliters.hi ?? milliliters.lo) < Unit.tablespoon.toBase;
  }

  /// The estimate scaled, or null when its low end would show as a pinch.
  static DisplayedQuantity? _displayWeight(
    FoodWeight estimate,
    Rational scale,
    UnitSystem units,
  ) {
    DisplayAmount roundGrams(Rational grams) => units == UnitSystem.us
        ? UsWeightDisplay.roundOunces(grams.divideBy(Unit.ounce.toBase))
        : MetricDisplay.roundMass(grams);

    final low = roundGrams(estimate.grams * scale);
    if (low.form == DisplayForm.pinch) return null;
    final gramsTo = estimate.gramsTo;
    return gramsTo == null
        ? DisplayedQuantity(QuantityKind.exact, low)
        : DisplayedQuantity(
            QuantityKind.range,
            low,
            roundGrams(gramsTo * scale),
          );
  }
}
