import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/kitchen/count_names.dart';
import 'package:kung_food/kitchen/display_tolerance.dart';
import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/quantity_display.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/unit.dart';
import 'package:kung_food/kitchen/unit_system.dart';

import '../support/describe_display.dart';
import '../support/kitchen_tables.dart';

void main() {
  for (final row in readRows(displayTables)) {
    test(row['id']! as String, () {
      final expected = row['expect']! as Map<String, Object?>;
      final names = row['names'] as Map<String, Object?>?;

      final shown = QuantityDisplay.display(
        parseQuantity(row['input']).scale(parseFraction(row['scale'])),
        row['view'] == 'metric' ? UnitSystem.metric : UnitSystem.us,
        parseFraction(row['tolerance']),
      );

      expect(describeDisplay(shown), describeExpectedDisplay(expected));
      expect(
        shown.render(
          names == null
              ? null
              : CountNames(
                  names['singular']! as String,
                  names['plural']! as String,
                ),
        ),
        expected['text'],
      );
    });
  }

  test('names are ignored for what is not a count', () {
    final shown = QuantityDisplay.display(
      Quantity.exact(Rational.fromInts(250), Unit.milliliter),
      UnitSystem.metric,
    );

    expect(shown.render(const CountNames('clove', 'cloves')), '250 mL');
  });

  test('without a tolerance the default one is used, of one in twenty', () {
    final quantity = Quantity.exact(Rational.fromInts(18, 25), Unit.cup);

    expect(DisplayTolerance.standard, Rational.fromInts(1, 20));
    expect(DisplayTolerance.strict, Rational.fromInts(3, 100));
    expect(QuantityDisplay.display(quantity, UnitSystem.us).text, '¾ cup');
  });

  test('a negative tolerance is refused', () {
    // No US volume, which would refuse it itself.
    expect(
      () => QuantityDisplay.display(
        Quantity.exact(Rational.one, Unit.gram),
        UnitSystem.metric,
        Rational.fromInts(-1, 20),
      ),
      throwsArgumentError,
    );
  });
}
