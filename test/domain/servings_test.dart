import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/servings.dart';
import 'package:kung_food/kitchen/rational.dart';

void main() {
  test('typed servings are a whole or decimal number of at least 1', () {
    expect(readServings('6'), Rational.fromInts(6));
    expect(readServings(' 2.5 '), Rational.fromInts(5, 2));
    expect(readServings('1'), Rational.one);
    for (final text in [
      '',
      '0',
      '0.5',
      '-2',
      '1,5',
      '1/2',
      'six',
      '1.2345',
      '1234567',
    ]) {
      expect(readServings(text), isNull, reason: text);
    }
  });

  test('a step goes to the next whole number, and not below 1', () {
    Rational? step(int n, int d, int direction) =>
        stepServings(Rational.fromInts(n, d), direction);

    expect(step(4, 1, 1), Rational.fromInts(5));
    expect(step(4, 1, -1), Rational.fromInts(3));
    expect(step(5, 2, 1), Rational.fromInts(3));
    expect(step(5, 2, -1), Rational.fromInts(2));
    expect(step(1, 1, -1), isNull);
    expect(step(1, 2, -1), isNull);
    expect(step(1, 2, 1), Rational.one);
  });

  test('servings are written for their field as counts are rounded', () {
    for (final (n, d, text) in [
      (1, 4, '0.25'),
      (1, 3, '0.333'),
      (2, 3, '0.667'),
      (7, 8, '0.875'),
      (3, 4, '0.75'),
      (5, 2, '2.5'),
      (6, 1, '6'),
    ]) {
      expect(formatServingsInput(Rational.fromInts(n, d)), text);
    }
  });
}
