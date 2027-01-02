import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/cook_note.dart';
import 'package:kung_food/domain/cook_summary.dart';
import 'package:kung_food/domain/food_warning.dart';
import 'package:kung_food/domain/nutrient.dart';
import 'package:kung_food/domain/nutrient_kind.dart';
import 'package:kung_food/domain/nutrition.dart';
import 'package:kung_food/domain/pan_reading.dart';
import 'package:kung_food/domain/recipe_line.dart';
import 'package:kung_food/domain/recipe_yield.dart';
import 'package:kung_food/features/recipe/recipe_page_words.dart';
import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/unit.dart';

void main() {
  Rational ratio(int n, [int d = 1]) => Rational.fromInts(n, d);

  test('servings are named by the yield, and one serving as one', () {
    const plain = RecipeYield();
    const cookies = RecipeYield(unit: 'cookies');

    expect(describeServingsLabel(plain), 'Servings');
    expect(describeServingsLabel(cookies), 'Cookies');
    expect(describeServingsUnit(plain, ratio(2)), 'servings');
    expect(describeServingsUnit(plain, ratio(1)), 'serving');
    expect(describeServingsUnit(cookies, ratio(1)), 'cookies');
  });

  test('the yield is said when the stepper does not say it all', () {
    ({String label, String text})? fact(RecipeYield recipeYield) =>
        buildYieldFact(recipeYield, ratio(2));

    expect(fact(RecipeYield(amount: ratio(4))), isNull);
    expect(fact(RecipeYield(amount: ratio(4), amountTo: ratio(6))), (
      label: 'Servings',
      text: '8 to 12',
    ));
    expect(
      fact(RecipeYield(amount: ratio(4), amountTo: ratio(6), unit: 'buns')),
      (label: 'Yield', text: '8 to 12 buns'),
    );
    expect(fact(const RecipeYield(unit: '9-inch pie')), (
      label: 'Yield',
      text: '9-inch pie',
    ));
    expect(fact(const RecipeYield()), isNull);
  });

  test('a factor is said as it is, or as what it is closest to', () {
    for (final (n, d, words) in [
      (3, 2, '1½×'),
      (3, 4, '¾×'),
      (2, 3, '⅔×'),
      (2, 1, '2×'),
      (23, 15, 'about 1½× (23/15)'),
      (99, 98, 'about 1× (99/98)'),
      (100, 99, 'about 1×'),
      (99, 100, 'about 1×'),
      (200000000, 136077711, 'about 1½×'),
    ]) {
      expect(formatFactor(ratio(n, d)), words);
    }
  });

  test('a multiplier is a number of times', () {
    for (final (n, d, words) in [
      (1, 4, '¼×'),
      (1, 3, '⅓×'),
      (1, 1, '1×'),
      (3, 2, '1½×'),
      (10, 1, '10×'),
    ]) {
      expect(formatMultiplier(ratio(n, d)), words);
    }
  });

  test('an estimate is said in words', () {
    expect(speakEstimate('~250 g'), 'about 250 g, estimated');
    expect(
      speakEstimate('~1 lb + 2 oz'),
      'about 1 pound + 2 ounces, estimated',
    );
    expect(speakEstimate('~1 oz'), 'about 1 ounce, estimated');
  });

  test('a warning names the food and who does not eat it', () {
    String warn(List<String> eaters, {required bool isAllergy}) =>
        describeFoodWarning(
          FoodWarning(
            foodName: 'Peanut',
            eaterNames: eaters,
            isAllergy: isAllergy,
          ),
        );

    expect(
      warn(['Robin'], isAllergy: true),
      'Contains peanut: Robin is allergic.',
    );
    expect(
      warn(['Ada', 'Robin', 'Sam'], isAllergy: true),
      'Contains peanut: Ada, Robin and Sam are allergic.',
    );
    expect(
      warn(['Robin'], isAllergy: false),
      'Contains peanut: Robin does not eat it.',
    );
    expect(
      warn(['Robin', 'Sam'], isAllergy: false),
      'Contains peanut: Robin and Sam do not eat it.',
    );
  });

  test('a nutrient has its name and unit, and one not whole is at least '
      'that', () {
    expect(
      describeNutrient(
        const Nutrient(
          kind: NutrientKind.calories,
          shown: '240',
          isPartial: false,
        ),
      ),
      (name: 'Calories', text: '240', spoken: '240', isIndented: false),
    );
    expect(
      describeNutrient(
        const Nutrient(kind: NutrientKind.fiber, shown: '2', isPartial: true),
      ),
      (name: 'Fiber', text: '≥ 2 g', spoken: 'at least 2 g', isIndented: true),
    );
    expect(
      describeNutrient(
        const Nutrient(
          kind: NutrientKind.sodium,
          shown: '300',
          isPartial: false,
        ),
      ).text,
      '300 mg',
    );
  });

  test('the basis of nutrition says what it is from', () {
    expect(
      describeNutritionBasis(
        const Nutrition(isPerServing: true, counted: 3, lines: 4),
      ),
      'Per serving, from 3 of 4 ingredients.',
    );
    expect(
      describeNutritionBasis(
        const Nutrition(isPerServing: false, counted: 1, lines: 1),
      ),
      'Whole recipe, from 1 of 1 ingredient.',
    );
  });

  test('a note is headed by when it is from, with the year only when it is '
      'not this one', () {
    String head(DateTime noted) => describeNoteHeading(
      CookSummary(
        lastCookedOn: DateTime.utc(2026, 12, 20),
        timesCooked: 2,
        lastNote: CookNote(text: 'Good', cookedOn: noted),
      ),
      today: DateTime(2026, 12, 23),
    );

    expect(head(DateTime.utc(2026, 12, 20)), 'Note from last time');
    expect(head(DateTime.utc(2026, 12, 17)), 'Note from 17 December');
    expect(head(DateTime.utc(2025, 12, 17)), 'Note from 17 December 2025');
  });

  test('how many times is once, then a count', () {
    expect(describeTimesCooked(1), 'Cooked once');
    expect(describeTimesCooked(3), 'Cooked 3 times');
  });

  test('a pan is described by its shape and size', () {
    for (final (typed, words) in [
      ('9.5 round', 'Round, 9.5 in across'),
      ('20 cm square', 'Square, 20 cm'),
      ('9x13', 'Rectangle, 9 × 13 in'),
    ]) {
      expect(describePan(readPan(typed)!), words);
    }
  });

  test('units on hand and what one weighs are named as people write '
      'them', () {
    expect(
      [
        for (final unit in [
          null,
          Unit.fluidOunce,
          Unit.milliliter,
          Unit.liter,
          Unit.cup,
          Unit.usLegalCup,
          Unit.metricCup,
        ])
          describeUnitChoice(unit),
      ],
      ['count', 'fl oz', 'mL', 'L', 'cup', 'US legal cup', 'metric cup'],
    );
    expect(describeEachWeight(null), 'What one weighs');
    expect(describeEachWeight(Unit.cup), 'What 1 cup weighs');
  });

  test('a line is its food and note, or else its text', () {
    const sour = RecipeLine(
      id: 'a',
      text: 'Bullet ½ cup sour cream (or crème fraîche)',
      food: 'sour cream',
      note: 'or crème fraîche',
    );
    const written = RecipeLine(id: 'b', text: 'a little oil');

    expect(describeLineLabel(sour), 'sour cream, or crème fraîche');
    expect(describeLineLabel(written), 'a little oil');
  });

  test('a line to scale from has its amount in its own units', () {
    final butter = RecipeLine(
      id: 'a',
      text: 'Bullet 250 g butter',
      food: 'butter',
      quantity: Quantity.exact(ratio(250), Unit.gram),
    );

    expect(describeWrittenAmountLine(butter), '250 g butter');
  });
}
