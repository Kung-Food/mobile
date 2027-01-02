import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/kitchen/count_names.dart';
import 'package:kung_food/kitchen/display_tolerance.dart';
import 'package:kung_food/kitchen/food_weight.dart';
import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/scale_mode.dart';
import 'package:kung_food/kitchen/scale_mode_display.dart';
import 'package:kung_food/kitchen/unit.dart';
import 'package:kung_food/kitchen/unit_system.dart';
import 'package:kung_food/kitchen/weight_view_display.dart';

import '../support/kitchen_tables.dart';

void main() {
  for (final row in readRows(scaleModeTables)) {
    test(row['id']! as String, () {
      final expected = row['expect']! as Map<String, Object?>;
      final input = parseQuantity(row['input']);
      final scale = parseFraction(row['scale']);
      final mode = ScaleMode.values.byName(row['mode']! as String);
      final names = switch (row['names']) {
        final Map<String, Object?> names => CountNames(
          names['singular']! as String,
          names['plural']! as String,
        ),
        _ => null,
      };

      final String text;
      if (row['view'] == 'weight') {
        final weight = row['weight'] as Map<String, Object?>?;
        final shown = WeightViewDisplay.display(
          input,
          weight == null ? null : FoodWeight(parseFraction(weight['grams'])),
          scale,
          mode: mode,
        );
        text = '${shown.isEstimate ? '~' : ''}${shown.shown.render(names)}';
      } else {
        final view = row['view'] == 'metric'
            ? UnitSystem.metric
            : UnitSystem.us;
        text = ScaleModeDisplay.display(input, scale, mode, view).render(names);
      }

      expect(text, expected['text']);
      expect(
        ScaleModeDisplay.shouldTasteAndAdjust(input, scale, mode),
        expected['tasteAndAdjust'],
      );
      expect(
        ScaleModeDisplay.isNotScaled(input, scale, mode),
        expected['notScaled'] ?? false,
      );
    });
  }

  test('a discrete count is shown as written at a factor of one', () {
    const counts = {(1, 2): '½', (3, 2): '1½'};

    for (final MapEntry(key: (numerator, denominator), value: text)
        in counts.entries) {
      final shown = ScaleModeDisplay.display(
        Quantity.exact(Rational.fromInts(numerator, denominator)),
        Rational.one,
        ScaleMode.discrete,
        UnitSystem.us,
      );

      expect(shown.text, text);
    }
  });

  test('the tolerance given is the one used', () {
    final quantity = Quantity.exact(Rational.fromInts(18, 25), Unit.cup);
    final texts = {
      DisplayTolerance.standard: '¾ cup',
      DisplayTolerance.strict: '⅔ cup + 1 tbsp',
    };

    for (final MapEntry(key: tolerance, value: text) in texts.entries) {
      final shown = ScaleModeDisplay.display(
        quantity,
        Rational.one,
        ScaleMode.linear,
        UnitSystem.us,
        tolerance,
      );

      expect(shown.text, text);
    }
  });
}
