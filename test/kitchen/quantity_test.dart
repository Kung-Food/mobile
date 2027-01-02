import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/unit.dart';

void main() {
  final two = Rational.fromInts(2);
  final three = Rational.fromInts(3);
  final negative = Rational.fromInts(-1);

  test('a third of a cup scaled by three is exactly one cup', () {
    expect(
      Quantity.exact(Rational.fromInts(1, 3), Unit.cup).scale(three),
      Quantity.exact(Rational.one, Unit.cup),
    );
  });

  test('numbers longer than 64 bits are scaled exactly', () {
    final large = BigInt.parse('123456789012345678901234567890');
    final quantity = Quantity.exact(Rational(large, BigInt.from(7)), Unit.gram);

    expect(
      quantity.scale(Rational(BigInt.from(21), large)),
      Quantity.exact(three, Unit.gram),
    );
  });

  test('quantities of another kind, amount or unit are not equal', () {
    final quantity = Quantity.exact(two, Unit.cup);

    expect(quantity, isNot(Quantity.approximate(two, Unit.cup)));
    expect(quantity, isNot(Quantity.exact(three, Unit.cup)));
    expect(quantity, isNot(Quantity.exact(two, Unit.tablespoon)));
    expect(
      Quantity.range(two, three, Unit.cup),
      isNot(Quantity.range(two, two, Unit.cup)),
    );
  });

  test('equal quantities have one hash', () {
    expect(
      Quantity.exact(Rational.fromInts(2, 4), Unit.cup).hashCode,
      Quantity.exact(Rational.fromInts(1, 2), Unit.cup).hashCode,
    );
  });

  test('a negative amount is refused', () {
    expect(() => Quantity.exact(negative, Unit.cup), throwsArgumentError);
    expect(() => Quantity.approximate(negative, Unit.cup), throwsArgumentError);
    expect(() => Quantity.range(negative, two, Unit.cup), throwsArgumentError);
  });

  test('a range whose high end is below its low end is refused', () {
    expect(() => Quantity.range(three, two), throwsArgumentError);
  });

  test('a negative factor is refused', () {
    expect(() => Quantity.exact(two).scale(negative), throwsArgumentError);
  });

  test('to taste has no amount to scale or convert', () {
    expect(Quantity.toTaste().scale(three), Quantity.toTaste());
    expect(() => Quantity.toTaste().convertTo(Unit.cup), throwsArgumentError);
  });

  test('a weight is not turned into a volume, nor a count into either', () {
    expect(
      () => Quantity.exact(two, Unit.pound).convertTo(Unit.cup),
      throwsArgumentError,
    );
    expect(
      () => Quantity.exact(two, Unit.cup).convertTo(Unit.gram),
      throwsArgumentError,
    );
    expect(() => Quantity.exact(two).convertTo(Unit.cup), throwsArgumentError);
  });

  test('a unit converts by its exact factor', () {
    final inch = Rational.fromInts(254, 100);

    expect(
      Quantity.exact(Rational.one, Unit.gallon).convertTo(Unit.milliliter),
      Quantity.exact(
        Rational.fromInts(231) * inch * inch * inch,
        Unit.milliliter,
      ),
    );
    expect(
      Quantity.range(Rational.one, two, Unit.pound).convertTo(Unit.gram),
      Quantity.range(
        Rational.fromInts(45359237, 100000),
        Rational.fromInts(45359237, 50000),
        Unit.gram,
      ),
    );
  });

  test('every unit is found by its code, and an unknown one is not', () {
    expect([for (final unit in Unit.all) Unit.find(unit.code)], Unit.all);
    expect({for (final unit in Unit.all) unit.code}.length, Unit.all.length);
    expect(Unit.find('furlong'), isNull);
  });
}
