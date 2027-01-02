import 'package:kung_food/domain/amount_view.dart';
import 'package:kung_food/domain/recipe_line.dart';
import 'package:kung_food/kitchen/line_scale_mode_resolver.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/scale_mode_display.dart';
import 'package:kung_food/kitchen/unit_system.dart';
import 'package:kung_food/kitchen/weight_view_display.dart';

/// The amount of a line at a scale, and what is said with it.
class ShownAmount {
  const ShownAmount(
    this.text, {
    this.isEstimate = false,
    this.isTasteAndAdjust = false,
    this.isNotScaled = false,
  });

  /// Empty for a line with no amount of its own.
  final String text;

  final bool isEstimate;
  final bool isTasteAndAdjust;
  final bool isNotScaled;
}

/// Gives what a line shows at [factor] in [view].
ShownAmount describeShownAmount(
  RecipeLine line,
  Rational factor,
  AmountView view,
) {
  final quantity = line.quantity;
  if (quantity == null) {
    return ShownAmount(
      '',
      isNotScaled: line.isAsWritten && factor != Rational.one,
    );
  }
  final mode = LineScaleModeResolver.resolveScaleMode(
    line.foodScaleMode,
    line.note,
  );
  final units = view == AmountView.us || view == AmountView.ounces
      ? UnitSystem.us
      : UnitSystem.metric;
  var isEstimate = false;
  String text;
  if (view == AmountView.grams || view == AmountView.ounces) {
    final weighed = WeightViewDisplay.display(
      quantity,
      line.weight,
      factor,
      units: units,
      mode: mode,
    );
    (text, isEstimate) = (weighed.text, weighed.isEstimate);
  } else {
    text = ScaleModeDisplay.display(quantity, factor, mode, units).text;
  }
  return ShownAmount(
    text,
    isEstimate: isEstimate,
    isTasteAndAdjust: ScaleModeDisplay.shouldTasteAndAdjust(
      quantity,
      factor,
      mode,
    ),
    isNotScaled: ScaleModeDisplay.isNotScaled(quantity, factor, mode),
  );
}
