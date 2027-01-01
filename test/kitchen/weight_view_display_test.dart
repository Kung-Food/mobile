import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/kitchen/display_tolerance.dart';
import 'package:kung_food/kitchen/food_weight.dart';
import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/scale_mode.dart';
import 'package:kung_food/kitchen/unit.dart';
import 'package:kung_food/kitchen/unit_system.dart';
import 'package:kung_food/kitchen/weight_source.dart';
import 'package:kung_food/kitchen/weight_view_display.dart';

import '../support/kitchen_tables.dart';

void main() {
  for (final row in readRows(weightViewTables)) {
    test(row['id']! as String, () {
      final expected = row['expect']! as Map<String, Object?>;
      final weight = row['weight'] as Map<String, Object?>?;

      final shown = WeightViewDisplay.display(
        parseQuantity(row['input']),
        weight == null
            ? null
            : FoodWeight(
                parseFraction(weight['grams']),
                gramsTo: parseOptionalFraction(weight['gramsTo']),
                source: weight['source'] == 'household'
                    ? WeightSource.household
                    : WeightSource.usda,
              ),
        parseFraction(row['scale']),
        units: row['view'] == 'us' ? UnitSystem.us : UnitSystem.metric,
      );

      expect(shown.text, expected['text']);
      expect(shown.isEstimate, expected['estimate']);
    });
  }

  FoodWeight weigh(int grams) => FoodWeight(Rational.fromInts(grams));

  test('the tolerance given is the one used', () {
    final quantity = Quantity.exact(Rational.fromInts(18, 25), Unit.cup);
    final texts = {
      DisplayTolerance.standard: '¾ cup',
      DisplayTolerance.strict: '⅔ cup + 1 tbsp',
    };

    for (final MapEntry(key: tolerance, value: text) in texts.entries) {
      final shown = WeightViewDisplay.display(
        quantity,
        null,
        Rational.one,
        units: UnitSystem.us,
        tolerance: tolerance,
      );

      expect(shown.text, text);
    }
  });

  test('a weight stated in pounds is shown from itself', () {
    final shown = WeightViewDisplay.display(
      Quantity.exact(Rational.one, Unit.pound),
      weigh(999),
      Rational.one,
    );

    expect(shown.text, '450 g');
    expect(shown.isEstimate, isFalse);
  });

  test('a scaled to-taste count reads to taste, whatever it weighs', () {
    final two = Rational.fromInts(2);

    final shown = WeightViewDisplay.display(
      Quantity.exact(two),
      weigh(100),
      two,
      mode: ScaleMode.toTaste,
    );

    expect(shown.text, 'to taste');
    expect(shown.isEstimate, isFalse);
  });
}
