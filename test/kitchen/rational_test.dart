import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/kitchen/rational.dart';

void main() {
  test('a fraction is kept in lowest terms with its sign above', () {
    expect('${Rational.fromInts(2, 6)}', '1/3');
    expect('${Rational.fromInts(-1, -3)}', '1/3');
    expect('${Rational.fromInts(1, -3)}', '-1/3');
    expect('${Rational.fromInts(4, 2)}', '2');
    expect('${Rational.fromInts(0, -5)}', '0');
    expect(Rational.fromInts(2, 6).hashCode, Rational.fromInts(1, 3).hashCode);
  });

  test('fractions order by value', () {
    final third = Rational.fromInts(1, 3);
    final half = Rational.fromInts(1, 2);

    expect(third < half, isTrue);
    expect(half > third, isTrue);
    expect(third <= third, isTrue);
    expect(third >= half, isFalse);
    expect(Rational.fromInts(-1, 2) < Rational.zero, isTrue);
    expect(third.compareTo(Rational.fromInts(2, 6)), 0);
  });

  test('a zero denominator and a division by zero are refused', () {
    expect(() => Rational.fromInts(1, 0), throwsArgumentError);
    expect(() => Rational.one.divideBy(Rational.zero), throwsArgumentError);
  });
}
