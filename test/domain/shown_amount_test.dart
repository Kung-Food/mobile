import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/amount_view.dart';
import 'package:kung_food/domain/recipe_line.dart';
import 'package:kung_food/domain/shown_amount.dart';
import 'package:kung_food/kitchen/food_weight.dart';
import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/scale_mode.dart';
import 'package:kung_food/kitchen/unit.dart';
import 'package:kung_food/kitchen/weight_source.dart';

void main() {
  (String, bool, bool, bool) show(
    RecipeLine line, {
    int times = 1,
    AmountView view = AmountView.us,
  }) {
    final shown = describeShownAmount(line, Rational.fromInts(times), view);
    return (
      shown.text,
      shown.isEstimate,
      shown.isTasteAndAdjust,
      shown.isNotScaled,
    );
  }

  RecipeLine line({
    Quantity? quantity,
    FoodWeight? weight,
    ScaleMode mode = ScaleMode.linear,
    String? note,
  }) => RecipeLine(
    id: 'a',
    text: 'a line',
    food: 'food',
    note: note,
    quantity: quantity,
    weight: weight,
    foodScaleMode: mode,
  );

  final cup = Quantity.exact(Rational.one, Unit.cup);
  final flour = line(quantity: cup, weight: FoodWeight(Rational.fromInts(125)));

  test('an amount is scaled and shown in the units asked for', () {
    expect(show(flour, times: 2), ('2 cups', false, false, false));
    expect(show(flour, view: AmountView.metric), (
      '240 mL',
      false,
      false,
      false,
    ));
  });

  test('a weighed line is in grams or ounces, marked when it is an '
      'estimate', () {
    expect(show(flour, view: AmountView.grams), ('~130 g', true, false, false));
    expect(show(flour, view: AmountView.ounces), (
      '~4½ oz',
      true,
      false,
      false,
    ));
    final own = line(
      quantity: cup,
      weight: FoodWeight(
        Rational.fromInts(120),
        source: WeightSource.household,
      ),
    );
    expect(show(own, view: AmountView.grams), ('120 g', false, false, false));
  });

  test('seasoning that is scaled up is to be tasted', () {
    final salt = line(
      quantity: Quantity.exact(Rational.one, Unit.teaspoon),
      mode: ScaleMode.sublinear,
    );

    expect(show(salt), ('1 tsp', false, false, false));
    expect(show(salt, times: 2), ('2 tsp', false, true, false));
  });

  test('what a line is for changes how it scales, whatever its food', () {
    final greasing = line(quantity: cup, note: 'for greasing');
    final garnish = line(quantity: cup, note: 'chopped, to garnish');

    expect(show(greasing, times: 2), ('1 cup', false, false, true));
    expect(show(garnish, times: 2), ('to taste', false, false, false));
  });

  test('a line with no amount shows none', () {
    expect(show(line(), times: 2), ('', false, false, false));
  });

  test('a line shown as it was written says that it is not scaled', () {
    const written = RecipeLine(id: 'a', text: '2 glugs oil', isAsWritten: true);

    expect(show(written), ('', false, false, false));
    expect(show(written, times: 2), ('', false, false, true));
  });
}
