import 'package:kung_food/data/api/generated/api.dart';
import 'package:kung_food/data/recipes/recipe_mapping.dart';
import 'package:kung_food/domain/cook_note.dart';
import 'package:kung_food/domain/cook_summary.dart';
import 'package:kung_food/domain/food_conflict.dart';
import 'package:kung_food/domain/ingredient_group.dart';
import 'package:kung_food/domain/linked_recipe.dart';
import 'package:kung_food/domain/nutrient.dart';
import 'package:kung_food/domain/nutrient_kind.dart';
import 'package:kung_food/domain/nutrition.dart';
import 'package:kung_food/domain/recipe.dart';
import 'package:kung_food/domain/recipe_line.dart';
import 'package:kung_food/domain/recipe_source.dart';
import 'package:kung_food/domain/recipe_step.dart';
import 'package:kung_food/domain/recipe_verdict.dart';
import 'package:kung_food/domain/recipe_yield.dart';
import 'package:kung_food/domain/step_group.dart';
import 'package:kung_food/domain/step_link.dart';
import 'package:kung_food/domain/step_piece.dart';
import 'package:kung_food/kitchen/food_weight.dart';
import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/scale_mode.dart';
import 'package:kung_food/kitchen/unit.dart';
import 'package:kung_food/kitchen/weight_source.dart';

final _webAddress = RegExp('^https?://', caseSensitive: false);

/// Makes the recipe of the domain of what reading a recipe answers.
Recipe mapRecipe(RecipeDetail detail) {
  final lineIds = {
    for (final group in detail.ingredientGroups)
      for (final line in group.lines) line.id,
  };
  final photo = detail.photo;
  final cookLog = detail.cookLog;
  final nutrition = detail.nutrition;
  final provenance = detail.provenance;
  return Recipe(
    id: detail.id,
    title: detail.title,
    recipeYield: switch (detail.yield2) {
      null => null,
      final it => _mapYield(it),
    },
    prepMinutes: detail.prepMinutes,
    cookMinutes: detail.cookMinutes,
    totalMinutes: detail.totalMinutes,
    ingredientGroups: [
      for (final group in detail.ingredientGroups)
        IngredientGroup(
          name: group.name,
          lines: [for (final line in group.lines) _mapLine(line)],
        ),
    ],
    stepGroups: [
      for (final group in detail.stepGroups)
        StepGroup(
          name: group.name,
          steps: [for (final step in group.steps) _mapStep(step, lineIds)],
        ),
    ],
    notes: detail.notes ?? const [],
    tags: detail.tags ?? const [],
    cookSummary: cookLog == null ? null : _mapCookSummary(cookLog),
    foodConflicts: [
      for (final conflict
          in detail.foodConflicts ?? const <RecipeFoodConflictDetail>[])
        FoodConflict(
          eaterName: conflict.eaterName,
          food: conflict.food,
          foodName: conflict.foodName,
          isAllergy: conflict.kind == FoodExclusionKind.allergy,
        ),
    ],
    nutrition: nutrition == null ? null : _mapNutrition(nutrition),
    source: provenance == null ? null : _mapSource(provenance),
    copiedFrom: detail.copiedFrom?.householdName,
    photoVersion: photo?.state == PhotoState.ready ? photo?.version : null,
  );
}

/// Makes a line, shown as its text when it has an amount that cannot be shown
/// apart from it.
RecipeLine _mapLine(IngredientLineDetail line) {
  final quantity = _mapQuantity(line.quantity, line.quantityTo, line.unit);
  final weight = switch (line.weight) {
    null => null,
    final it => _mapWeight(it),
  };
  final hasAmount =
      line.quantity != null || line.quantityTo != null || line.unit != null;
  final isAsWritten = hasAmount
      ? quantity == null ||
            line.food == null ||
            (line.weight != null && weight == null)
      // Such as "about 2 cups flour", which the server could not read either.
      : _numberInText.hasMatch(line.text);
  final linked = switch (line.subRecipe) {
    null => null,
    final it => LinkedRecipe(
      id: it.id,
      title: it.title,
      factor: _mapPositive(it.scale),
    ),
  };
  if (isAsWritten) {
    return RecipeLine(
      id: line.id,
      text: line.text,
      linkedRecipe: linked,
      isAsWritten: true,
    );
  }
  return RecipeLine(
    id: line.id,
    text: line.text,
    food: line.food,
    note: line.note,
    quantity: quantity,
    weight: weight,
    foodScaleMode: _mapScaleMode(line.knownFood?.scaleMode),
    linkedRecipe: linked,
  );
}

/// A number with no letter, digit or point before it, which "00 flour" and
/// "B12" have none of.
final _numberInText = RegExp(
  r'(?<![\p{L}\p{N}.])(?:[1-9]|0?\.\d|[\u00BC-\u00BE\u2150-\u215E])',
  unicode: true,
);

/// Gives the amount, or null for none and for one this app cannot read.
Quantity? _mapQuantity(Fraction? from, Fraction? to, String? unitCode) {
  final low = _mapFraction(from);
  final unit = unitCode == null ? null : Unit.find(unitCode);
  if (low == null || (unitCode != null && unit == null)) return null;
  if (to == null) return Quantity.exact(low, unit);
  final high = _mapFraction(to);
  return high == null || high < low ? null : Quantity.range(low, high, unit);
}

FoodWeight? _mapWeight(IngredientWeightDetail weight) {
  final grams = _mapFraction(weight.grams);
  final gramsTo = _mapFraction(weight.gramsTo);
  if (grams == null || (weight.gramsTo != null && gramsTo == null)) return null;
  return FoodWeight(
    grams,
    gramsTo: gramsTo,
    source: weight.source == 'household'
        ? WeightSource.household
        : WeightSource.usda,
  );
}

/// Gives the fraction, or null for none, a negative one or a zero denominator.
Rational? _mapFraction(Fraction? fraction) =>
    fraction == null || fraction.numerator < 0 || fraction.denominator <= 0
    ? null
    : Rational.fromInts(fraction.numerator, fraction.denominator);

Rational? _mapPositive(Fraction? fraction) {
  final value = _mapFraction(fraction);
  return value == null || value.sign == 0 ? null : value;
}

ScaleMode _mapScaleMode(KnownFoodScaleMode? mode) => switch (mode) {
  KnownFoodScaleMode.discrete => ScaleMode.discrete,
  KnownFoodScaleMode.sublinear => ScaleMode.sublinear,
  KnownFoodScaleMode.fixed => ScaleMode.fixed,
  KnownFoodScaleMode.toTaste => ScaleMode.toTaste,
  _ => ScaleMode.linear,
};

RecipeYield _mapYield(YieldDetail detail) {
  final amount = _mapPositive(detail.amount);
  final amountTo = _mapPositive(detail.amountTo);
  return RecipeYield(
    amount: amount,
    amountTo: amount == null || amountTo == null || amountTo < amount
        ? null
        : amountTo,
    unit: detail.unit == '' ? null : detail.unit,
  );
}

RecipeStep _mapStep(StepDetail step, Set<String> lineIds) => RecipeStep(
  id: step.id,
  text: step.text,
  pieces: splitStepIntoPieces(step.text, [
    for (final link in step.links)
      StepLink(lineId: link.lineId, start: link.start, length: link.length),
  ], lineIds),
);

CookSummary _mapCookSummary(CookLogSummaryDetail log) {
  final note = log.lastNote;
  return CookSummary(
    lastCookedOn: parseDay(log.lastCookedOn),
    timesCooked: log.timesCooked,
    verdicts: [
      for (final verdict in log.verdicts)
        if (mapVerdictKind(verdict.verdict) case final kind?)
          RecipeVerdict(
            eaterId: verdict.eaterId,
            eaterName: verdict.eaterName,
            kind: kind,
          ),
    ],
    lastNote: note == null
        ? null
        : CookNote(text: note.text, cookedOn: parseDay(note.cookedOn)),
  );
}

Nutrition _mapNutrition(NutritionDetail nutrition) {
  final kinds = NutrientKind.values.asNameMap();
  return Nutrition(
    isPerServing: nutrition.basis == NutritionBasis.serving,
    counted: nutrition.counted,
    lines: nutrition.lines,
    notCounted: nutrition.notCounted,
    nutrients: [
      for (final nutrient in nutrition.nutrients)
        if (kinds[nutrient.key] case final kind?)
          Nutrient(
            kind: kind,
            shown: nutrient.shown,
            isPartial: nutrient.partial,
          ),
    ],
  );
}

/// Gives the source a page names, or null when there is nothing to say.
RecipeSource? _mapSource(RecipeProvenanceDetail provenance) {
  final url = _readWebAddress(provenance.sourceUrl);
  final driveFileId = provenance.driveFileId;
  return switch (provenance.kind) {
    RecipeSourceKind.assistant => AssistantSource(
      provenance.assistantTokenName ?? '',
      url: url,
    ),
    RecipeSourceKind.text => null,
    RecipeSourceKind.file =>
      driveFileId == null
          ? null
          : DriveSource(
              provenance.fileName ?? '',
              Uri.https('drive.google.com', '/open', {'id': driveFileId}),
            ),
    _ => url == null ? null : PageSource(url),
  };
}

/// Gives an address that may be a link: http or https with a host.
Uri? _readWebAddress(String? address) {
  if (address == null || !_webAddress.hasMatch(address)) return null;
  final url = Uri.tryParse(address);
  return url == null || url.host.isEmpty ? null : url;
}
