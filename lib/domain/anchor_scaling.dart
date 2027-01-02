import 'package:kung_food/domain/ingredient_group.dart';
import 'package:kung_food/domain/recipe_line.dart';
import 'package:kung_food/domain/scaling_result.dart';
import 'package:kung_food/domain/weight_bridge.dart';
import 'package:kung_food/kitchen/anchor_scale.dart';
import 'package:kung_food/kitchen/dimension.dart';
import 'package:kung_food/kitchen/food_weight.dart';
import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/quantity_kind.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/unit.dart';
import 'package:kung_food/kitchen/weight_view_display.dart';

final _most = Rational.fromInts(100);
final _least = Rational.fromInts(1, 100);

final _weightUnits = [Unit.ounce, Unit.pound, Unit.gram, Unit.kilogram];
final _volumeUnits = [
  Unit.teaspoon,
  Unit.tablespoon,
  Unit.cup,
  Unit.fluidOunce,
  Unit.milliliter,
  Unit.liter,
];

final _decimal = RegExp(r'^(?:(\d{0,9})\.(\d{1,3})|(\d{1,9}))$');
final _fraction = RegExp(r'^(?:(\d{1,9})\s+)?(\d{1,9})/(\d{1,9})$');

/// Says whether a factor is within 100 times and a hundredth of the recipe.
bool isWithinScaleLimits(Rational factor) =>
    factor <= _most && factor >= _least;

/// Lists the lines that can set the scale: those with an amount above zero.
List<RecipeLine> listAnchorLines(List<IngredientGroup> groups) => [
  for (final group in groups)
    for (final line in group.lines)
      if (line.quantity case final quantity?
          when quantity.kind != QuantityKind.toTaste && quantity.lo.sign > 0)
        line,
];

/// Lists the units an amount on hand can be in for a line, null being a count.
List<Unit?> listUnitChoices(Quantity quantity) {
  final unit = quantity.unit;
  return [
    if (unit == null)
      null
    else if (unit.dimension != Dimension.mass) ...[
      ..._volumeUnits,
      if (!_volumeUnits.contains(unit)) unit,
    ],
    ..._weightUnits,
  ];
}

/// Finds how a weight on hand in [unit] reaches the line.
WeightBridge findWeightBridge(RecipeLine line, Unit? unit) {
  final quantity = line.quantity;
  if (quantity == null ||
      quantity.dimension == Dimension.mass ||
      unit?.dimension != Dimension.mass) {
    return const NoBridge();
  }
  if (line.weight case final weight?) {
    final shown = WeightViewDisplay.display(
      Quantity.exact(Rational.one),
      FoodWeight(weight.grams, source: weight.source),
      Rational.one,
      units: unit!.system,
    );
    // A weight too small to show leaves the count of one, which has no unit.
    if (shown.shown.low?.terms.firstOrNull?.unit != null) {
      return LineWeightBridge(
        weight.grams,
        shown.text,
        isEstimate: shown.isEstimate,
      );
    }
  }
  return AskedWeightBridge(quantity.unit);
}

/// Reads an amount above zero: a whole number, a decimal of up to three places,
/// a fraction or a mixed number. Gives null for anything else.
Rational? parsePositiveAmount(String text) {
  final value = text.trim();
  final Rational amount;
  if (_decimal.firstMatch(value) case final match?) {
    final places = match[2] ?? '';
    amount = Rational(
      BigInt.parse('${match[1] ?? match[3]}$places'),
      BigInt.from(10).pow(places.length),
    );
  } else if (_fraction.firstMatch(value) case final match?) {
    final bottom = BigInt.parse(match[3]!);
    if (bottom == BigInt.zero) return null;
    amount = Rational(
      BigInt.parse(match[1] ?? '0') * bottom + BigInt.parse(match[2]!),
      bottom,
    );
  } else {
    return null;
  }
  return amount.sign > 0 ? amount : null;
}

/// Works out the scale that an amount on hand of a line makes. A null [unit]
/// is the line's own, or a count.
ScalingResult computeAnchorScaling(
  RecipeLine line,
  String amountText,
  Unit? unit, [
  String eachText = '',
]) {
  final quantity = line.quantity!;
  if (amountText.trim().isEmpty) return const ScalingIdle();
  final have = parsePositiveAmount(amountText);
  if (have == null) return const ScalingInvalid();
  Rational? factor;
  switch (findWeightBridge(line, unit)) {
    case NoBridge():
      final haveUnit = quantity.unit == null ? null : unit ?? quantity.unit;
      factor = AnchorScale.calculateFactor(quantity, have, haveUnit);
    case LineWeightBridge(:final grams):
      factor = AnchorScale.calculateFactorByWeight(
        quantity,
        have,
        unit!,
        grams,
      );
    case AskedWeightBridge():
      if (eachText.trim().isEmpty) return const ScalingIdle();
      final each = parsePositiveAmount(eachText);
      if (each == null) return const ScalingInvalidEach();
      factor = AnchorScale.calculateFactorByEach(quantity, have, each);
  }
  if (factor == null) return const ScalingInvalid();
  if (!isWithinScaleLimits(factor)) return const ScalingOutOfRange();
  return ScalingReady(factor, AnchorScale.offerMultiplier(factor));
}
