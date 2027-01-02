import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/unit.dart';
import 'package:kung_food/kitchen/us_volume_display.dart';

/// The rows of US volumes are run through the quantity display.
void main() {
  test('what is no US volume is refused, as is a negative tolerance', () {
    final two = Rational.fromInts(2);

    for (final quantity in [
      Quantity.exact(two, Unit.pound),
      Quantity.exact(two, Unit.milliliter),
      Quantity.exact(two),
    ]) {
      expect(() => UsVolumeDisplay.display(quantity), throwsArgumentError);
    }
    expect(
      () => UsVolumeDisplay.display(
        Quantity.exact(two, Unit.cup),
        Rational.fromInts(-1, 20),
      ),
      throwsArgumentError,
    );
  });

  test('of two measures as near, the simpler and then the larger is shown', () {
    String show(int numerator, int denominator) => UsVolumeDisplay.display(
      Quantity.exact(Rational.fromInts(numerator, denominator), Unit.teaspoon),
    ).text;

    // One term before two, then the simpler fractions, then the larger first
    // measure; of those still equal, the first listed.
    expect(show(17, 4), '1½ tbsp');
    expect(show(17, 1), '¼ cup + 1½ tbsp');
    expect(show(163, 4), '¾ cup + 1½ tbsp');
    expect(show(87, 2), '¾ cup + 2 tbsp');
  });

  test('to taste shows no amount', () {
    expect(UsVolumeDisplay.display(Quantity.toTaste()).text, 'to taste');
  });
}
