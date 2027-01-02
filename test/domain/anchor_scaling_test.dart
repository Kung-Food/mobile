import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/anchor_scaling.dart';
import 'package:kung_food/domain/ingredient_group.dart';
import 'package:kung_food/domain/recipe_line.dart';
import 'package:kung_food/domain/scaling_result.dart';
import 'package:kung_food/domain/weight_bridge.dart';
import 'package:kung_food/kitchen/food_weight.dart';
import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/unit.dart';
import 'package:kung_food/kitchen/weight_source.dart';

void main() {
  Rational ratio(int n, [int d = 1]) => Rational.fromInts(n, d);
  RecipeLine line(String id, Quantity? quantity, [FoodWeight? weight]) =>
      RecipeLine(id: id, text: id, quantity: quantity, weight: weight);
  Quantity exact(int n, [Unit? unit, int d = 1]) =>
      Quantity.exact(ratio(n, d), unit);

  final chicken = line('chicken', exact(3, Unit.pound, 2));
  final eggs = line('eggs', exact(2));
  final breasts = line('breasts', exact(2));
  final flour = line('flour', exact(2, Unit.cup));
  final largeEggs = line('large', exact(3), FoodWeight(ratio(150)));

  test('an amount is a number, a fraction or a mixed number above zero', () {
    for (final (text, expected) in [
      ('2', '2'),
      ('2.3', '23/10'),
      ('0.125', '1/8'),
      ('.5', '1/2'),
      ('3/4', '3/4'),
      ('1 1/2', '3/2'),
      ('  1  1/2 ', '3/2'),
      ('1000', '1000'),
    ]) {
      expect('${parsePositiveAmount(text)}', expected, reason: text);
    }
    for (final text in [
      '',
      'abc',
      '0',
      '0.0',
      '0/3',
      '-1',
      '1.2345',
      '1/0',
      '1 1',
      '1/2/3',
      '2 lb',
      '1,5',
      '1e3',
      '1 3/2x',
    ]) {
      expect(parsePositiveAmount(text), isNull, reason: text);
    }
  });

  test('the lines with an amount can set the scale, in recipe order', () {
    final lines = listAnchorLines([
      IngredientGroup(
        lines: [
          line('a', exact(2, Unit.cup)),
          line('b', null),
          line('c', Quantity.toTaste()),
        ],
      ),
      IngredientGroup(
        lines: [
          line('d', exact(0, Unit.gram)),
          line('e', Quantity.range(ratio(1), ratio(2))),
          line('f', exact(3)),
        ],
      ),
    ]);

    expect([for (final line in lines) line.id], ['a', 'e', 'f']);
  });

  test('the units on hand fit the line, and a weight is always one', () {
    List<String> codes(Quantity quantity) => [
      for (final unit in listUnitChoices(quantity)) unit?.code ?? 'count',
    ];
    const weights = ['oz', 'lb', 'g', 'kg'];
    const volumes = ['tsp', 'tbsp', 'cup', 'floz', 'ml', 'l'];

    expect(codes(exact(1, Unit.pound)), weights);
    expect(codes(exact(1, Unit.cup)), [...volumes, ...weights]);
    expect(codes(exact(1, Unit.quart)), [...volumes, 'qt', ...weights]);
    expect(codes(exact(2)), ['count', ...weights]);
  });

  group('a weight on hand', () {
    (String, bool)? weigh(RecipeLine line, Unit unit) =>
        switch (findWeightBridge(line, unit)) {
          LineWeightBridge(:final text, :final isEstimate) => (
            text,
            isEstimate,
          ),
          _ => null,
        };

    test('is compared with the line weight, marked when it is an '
        'estimate', () {
      expect(weigh(largeEggs, Unit.gram), ('~150 g', true));
      final own = FoodWeight(ratio(180), source: WeightSource.household);
      expect(weigh(line('e', exact(3), own), Unit.gram), ('180 g', false));
      final range = FoodWeight(ratio(100), gramsTo: ratio(150));
      expect(weigh(line('e', exact(3), range), Unit.gram), ('~100 g', true));
      final cups = line('f', exact(2, Unit.cup), FoodWeight(ratio(250)));
      expect(weigh(cups, Unit.ounce), ('~9 oz', true));
    });

    test('asks what one of the measure weighs when the line has no '
        'weight', () {
      Unit? ask(RecipeLine line) =>
          (findWeightBridge(line, Unit.gram) as AskedWeightBridge).per;

      expect(ask(eggs), isNull);
      expect(ask(flour), Unit.cup);
    });

    test('is not needed for a count, a volume or a line that is a weight', () {
      expect(findWeightBridge(largeEggs, null), isA<NoBridge>());
      expect(findWeightBridge(flour, Unit.cup), isA<NoBridge>());
      expect(findWeightBridge(chicken, Unit.gram), isA<NoBridge>());
    });
  });

  group('the scale from an amount on hand', () {
    test('offers ½× for 260 g of 500 g, and nothing for 300 g', () {
      final weighed = line('flour', exact(500, Unit.gram));

      expect(
        computeAnchorScaling(weighed, '260', Unit.gram),
        ScalingReady(ratio(13, 25), ratio(1, 2)),
      );
      expect(
        computeAnchorScaling(weighed, '300', Unit.gram),
        ScalingReady(ratio(3, 5)),
      );
    });

    test('is exact, with a simple multiplier when one is close', () {
      expect(
        computeAnchorScaling(chicken, '2.3', null),
        ScalingReady(ratio(23, 15), ratio(3, 2)),
      );
      expect(
        computeAnchorScaling(chicken, '3', Unit.pound),
        ScalingReady(ratio(2)),
      );
      final three = line('a', exact(3, Unit.cup));
      expect(
        (computeAnchorScaling(three, '1.05', null) as ScalingReady).offer,
        ratio(1, 3),
      );
      expect(
        (computeAnchorScaling(
          chicken,
          '1000',
          Unit.gram,
        ) as ScalingReady).offer,
        ratio(3, 2),
      );
      expect(computeAnchorScaling(eggs, '3', null), ScalingReady(ratio(3, 2)));
    });

    test('says nothing before an amount is typed', () {
      expect(computeAnchorScaling(chicken, ' ', null), isA<ScalingIdle>());
    });

    test('refuses what is no amount, and what is past the limits', () {
      for (final text in ['abc', '0', '-2', '1/0']) {
        expect(
          computeAnchorScaling(chicken, text, null),
          isA<ScalingInvalid>(),
          reason: text,
        );
      }
      for (final text in ['151', '0.01']) {
        expect(
          computeAnchorScaling(chicken, text, null),
          isA<ScalingOutOfRange>(),
          reason: text,
        );
      }
      expect(isWithinScaleLimits(ratio(100)), isTrue);
      expect(isWithinScaleLimits(ratio(1, 100)), isTrue);
    });

    test('is by the line weight for a weight on hand', () {
      expect(
        computeAnchorScaling(largeEggs, '225', Unit.gram),
        ScalingReady(ratio(3, 2)),
      );
    });

    test('is by what one weighs, once that is typed', () {
      ScalingResult scale(String each) =>
          computeAnchorScaling(breasts, '2.3', Unit.pound, each);

      expect(scale(''), isA<ScalingIdle>());
      expect(scale('3/4'), ScalingReady(ratio(23, 15), ratio(3, 2)));
      for (final text in ['abc', '0', '-1']) {
        expect(scale(text), isA<ScalingInvalidEach>(), reason: text);
      }
    });

    test('counts a line that has a weight when a count is on hand', () {
      final weighed = line('b', exact(2), FoodWeight(ratio(300)));

      expect(
        computeAnchorScaling(weighed, '3', null),
        ScalingReady(ratio(3, 2)),
      );
    });
  });
}
