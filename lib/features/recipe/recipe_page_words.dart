import 'package:kung_food/domain/cook_summary.dart';
import 'package:kung_food/domain/food_warning.dart';
import 'package:kung_food/domain/nutrient.dart';
import 'package:kung_food/domain/nutrient_kind.dart';
import 'package:kung_food/domain/nutrition.dart';
import 'package:kung_food/domain/recipe.dart';
import 'package:kung_food/domain/recipe_line.dart';
import 'package:kung_food/domain/recipe_yield.dart';
import 'package:kung_food/domain/time_fact.dart';
import 'package:kung_food/domain/shown_amount.dart';
import 'package:kung_food/domain/amount_view.dart';
import 'package:kung_food/domain/pan_reading.dart';
import 'package:kung_food/domain/time_kind.dart';
import 'package:kung_food/domain/time_since.dart';
import 'package:kung_food/domain/weight_bridge.dart';
import 'package:kung_food/features/shared/cooking_words.dart';
import 'package:kung_food/features/shared/day_words.dart';
import 'package:kung_food/kitchen/display_amount.dart';
import 'package:kung_food/kitchen/display_form.dart';
import 'package:kung_food/kitchen/display_term.dart';
import 'package:kung_food/kitchen/displayed_quantity.dart';
import 'package:kung_food/kitchen/pan.dart';
import 'package:kung_food/kitchen/pan_shape.dart';
import 'package:kung_food/kitchen/pan_unit.dart';
import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/quantity_display.dart';
import 'package:kung_food/kitchen/quantity_kind.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/servings_scale.dart';
import 'package:kung_food/kitchen/unit.dart';
import 'package:kung_food/kitchen/unit_system.dart';

const weightNote =
    '~ means about: the weight is estimated from averages for that food.';

/// Names the servings field: the yield's unit, or "Servings".
String describeServingsLabel(RecipeYield recipeYield) {
  final unit = recipeYield.unit;
  return unit == null
      ? 'Servings'
      : '${unit[0].toUpperCase()}${unit.substring(1)}';
}

/// Says what is counted, after the number.
String describeServingsUnit(RecipeYield recipeYield, Rational servings) {
  final unit = recipeYield.unit ?? 'servings';
  return unit == 'servings' && servings == Rational.one ? 'serving' : unit;
}

/// Gives the yield for the facts at a scale, when the servings field does not
/// say it all: a range, or words with no amount.
({String label, String text})? buildYieldFact(
  RecipeYield recipeYield,
  Rational factor,
) {
  final RecipeYield(:amount, :amountTo, :unit) = recipeYield;
  if (amount == null) {
    return unit == null ? null : (label: 'Yield', text: unit);
  }
  if (amountTo == null) return null;
  final text = ServingsScale.formatYield(
    ServingsScale.scaleYield(amount, amountTo, factor),
  );
  return unit == null
      ? (label: 'Servings', text: text)
      : (label: 'Yield', text: '$text $unit');
}

/// Names one of a recipe's times.
String describeTimeKind(TimeKind kind) => switch (kind) {
  TimeKind.prep => 'Prep',
  TimeKind.cook => 'Cook',
  TimeKind.total => 'Total',
};

final _mostSaidExactly = BigInt.from(100);

/// Says a factor as "1½×", or what it is closest to, with the exact fraction
/// when both its numbers are under 100.
String formatFactor(Rational factor) {
  final shown = QuantityDisplay.display(
    Quantity.exact(factor),
    UnitSystem.us,
  ).low!;
  final text = '${DisplayedQuantity(QuantityKind.exact, shown).text}×';
  if (shown.isExact) return text;
  return factor.numerator < _mostSaidExactly &&
          factor.denominator < _mostSaidExactly
      ? 'about $text ($factor)'
      : 'about $text';
}

/// Says a multiplier that is offered, with the glyphs a recipe uses.
String formatMultiplier(Rational multiplier) {
  final amount = DisplayAmount(DisplayForm.measure, [
    DisplayTerm(multiplier, null),
  ], isExact: true);
  return '${DisplayedQuantity(QuantityKind.exact, amount).text}×';
}

final _shortUnits = RegExp(r'(\S+) (oz|lb)(?!\w)');

/// Says an estimate's text in words, for a screen reader.
String speakEstimate(String text) {
  final spoken = text.replaceFirst('~', '').replaceAllMapped(_shortUnits, (
    match,
  ) {
    final unit = match[2] == 'oz' ? 'ounce' : 'pound';
    return '${match[1]} $unit${match[1] == '1' ? '' : 's'}';
  });
  return 'about $spoken, estimated';
}

/// Says a food warning as a sentence.
String describeFoodWarning(FoodWarning warning) {
  final FoodWarning(:foodName, :eaterNames, :isAllergy) = warning;
  final isMany = eaterNames.length > 1;
  final names = _joinNames(eaterNames);
  final reason = isAllergy
      ? '${isMany ? 'are' : 'is'} allergic'
      : '${isMany ? 'do' : 'does'} not eat it';
  return 'Contains ${foodName.toLowerCase()}: $names $reason.';
}

/// Gives the row of one nutrient, and what a screen reader says for it.
({String name, String text, String spoken, bool isIndented}) describeNutrient(
  Nutrient nutrient,
) {
  final (name, unit, isIndented) = switch (nutrient.kind) {
    NutrientKind.calories => ('Calories', '', false),
    NutrientKind.fat => ('Fat', ' g', false),
    NutrientKind.saturatedFat => ('Saturated fat', ' g', true),
    NutrientKind.carbohydrate => ('Carbohydrate', ' g', false),
    NutrientKind.fiber => ('Fiber', ' g', true),
    NutrientKind.sugars => ('Sugars', ' g', true),
    NutrientKind.protein => ('Protein', ' g', false),
    NutrientKind.sodium => ('Sodium', ' mg', false),
  };
  final amount = '${nutrient.shown}$unit';
  return (
    name: name,
    text: nutrient.isPartial ? '≥ $amount' : amount,
    spoken: nutrient.isPartial ? 'at least $amount' : amount,
    isIndented: isIndented,
  );
}

/// Says what the figures are of, and from how many lines.
String describeNutritionBasis(Nutrition nutrition) {
  final of = nutrition.isPerServing ? 'Per serving' : 'Whole recipe';
  final lines = nutrition.lines == 1 ? 'ingredient' : 'ingredients';
  return '$of, from ${nutrition.counted} of ${nutrition.lines} $lines.';
}

/// Heads the note of a recipe, which must have one, by when it is from.
String describeNoteHeading(CookSummary summary, {required DateTime today}) {
  if (summary.isNoteFromLastCook) return 'Note from last time';
  final day = summary.lastNote!.cookedOn;
  return 'Note from ${describeDay(day, hasYear: day.year != today.year)}';
}

/// Says how often a recipe was cooked.
String describeTimesCooked(int times) =>
    times == 1 ? 'Cooked once' : 'Cooked $times times';

/// Says how a typed pan was read.
String describePan(Pan pan) {
  final width = formatPanNumber(pan.width);
  final unit = pan.unit == PanUnit.inch ? 'in' : 'cm';
  return switch (pan.shape) {
    PanShape.round => 'Round, $width $unit across',
    PanShape.square => 'Square, $width $unit',
    PanShape.rectangle =>
      'Rectangle, $width × ${formatPanNumber(pan.length)} $unit',
  };
}

/// Names a unit an amount on hand can be in, null being a count.
String describeUnitChoice(Unit? unit) => switch (unit?.code) {
  null => 'count',
  'floz' => 'fl oz',
  'ml' => 'mL',
  'l' => 'L',
  'cup-us-legal' => 'US legal cup',
  'cup-metric' => 'metric cup',
  final code => code,
};

/// Asks for the weight of one of a line's measure.
String describeEachWeight(Unit? per) => per == null
    ? 'What one weighs'
    : 'What 1 ${describeUnitChoice(per)} weighs';

/// Says a line's food and note, or its text when it has no food apart.
String describeLineLabel(RecipeLine line) {
  final RecipeLine(:food, :note, :text) = line;
  if (food == null) return text;
  return note == null || note.isEmpty ? food : '$food, $note';
}

/// Says a line at the recipe's own scale and in its own units.
String describeWrittenAmountLine(RecipeLine line) {
  final view = line.quantity?.unit?.system == UnitSystem.metric
      ? AmountView.metric
      : AmountView.us;
  final amount = describeShownAmount(line, Rational.one, view).text;
  return '$amount ${describeLineLabel(line)}'.trim();
}

/// Joins names as a sentence does: "A, B and C".
String _joinNames(List<String> names) => names.length > 1
    ? '${names.sublist(0, names.length - 1).join(', ')} and ${names.last}'
    : names.join();

/// Says which cookbooks a recipe is in.
String describeCookbooks(List<String> names) => 'In ${_joinNames(names)}';

/// Says the facts of a recipe at a scale on one line, empty when there is
/// none.
String describeRecipeFacts(
  Recipe recipe,
  Rational factor, {
  required DateTime today,
}) {
  final yieldFact = switch (recipe.recipeYield) {
    null => null,
    final it => buildYieldFact(it, factor),
  };
  return [
    if (yieldFact != null) '${yieldFact.label} ${yieldFact.text}',
    for (final fact in listTimeFacts(
      prep: recipe.prepMinutes,
      cook: recipe.cookMinutes,
      total: recipe.totalMinutes,
    ))
      '${describeTimeKind(fact.kind)} ${describeMinutes(fact.minutes)}',
    if (recipe.cookSummary case final cooked?)
      'cooked ${describeTimeSince(measureTimeSince(cooked.lastCookedOn, today))}',
  ].join(' · ');
}

/// Says what line of another recipe a line is, and at what scale. One with
/// [isUnmatched] has an amount that gives no scale.
String describeLinkedRecipe(
  String title,
  Rational? factor, {
  required bool isUnmatched,
}) {
  if (factor != null) return 'Recipe: $title, at ${formatFactor(factor)}';
  return isUnmatched ? 'Recipe: $title · Not scaled' : 'Recipe: $title';
}

/// Names the units amounts are shown in.
String describeView(AmountView view) => switch (view) {
  AmountView.us => 'US',
  AmountView.metric => 'Metric',
  AmountView.grams => 'Grams',
  AmountView.ounces => 'Ounces',
};

/// Says that a factor is past what a recipe can be scaled by.
String describeOutOfRange() =>
    'That is more than 100 times the recipe, or less than a hundredth of it.';

/// Says what a scale worked out from a line comes to, and by what weight.
String describeScaling(Rational factor, WeightBridge bridge) {
  final weight = switch (bridge) {
    LineWeightBridge(:final text) => ", taking the recipe's amount as $text",
    NoBridge() || AskedWeightBridge() => '',
  };
  return 'Scales the recipe by ${formatFactor(factor)}$weight.';
}

/// Says that an assistant saved a recipe, and with what token.
String describeAssistant(String tokenName, {required bool hasUrl}) {
  final token = tokenName.isEmpty ? '' : ' (token: $tokenName)';
  return 'Saved by an assistant$token${hasUrl ? ' from' : ''}';
}

/// Names the site of an address, without "www.".
String describeSite(Uri address) =>
    address.host.replaceFirst(RegExp(r'^www\.'), '');
