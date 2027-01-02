import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/kitchen/ingredient_line_parser.dart';
import 'package:kung_food/kitchen/rational.dart';

void main() {
  test('an amount typed on its own is read to an exact fraction', () {
    const amounts = {
      '2': '2',
      '1 1/2': '3/2',
      '1-1/2': '3/2',
      '1½': '3/2',
      '½': '1/2',
      '3/4': '3/4',
      '2.5': '5/2',
      '.25': '1/4',
      ' 1  1/2 ': '3/2',
      '1⁄3': '1/3',
    };

    for (final MapEntry(key: text, value: amount) in amounts.entries) {
      final Rational? read = IngredientLineParser.parseAmount(text);

      expect('$read', amount, reason: text);
    }
  });

  test('what is not one amount is not read', () {
    for (final text in [
      '', '  ', 'two', '1/0', '2 cups', '-1', '1/2 1/2', '1 1/2 3', //
      '2x', '1,5',
    ]) {
      expect(IngredientLineParser.parseAmount(text), isNull, reason: text);
    }
  });

  test('a unit name is found as a line reads it', () {
    const names = {
      'cup': 'cup',
      'Cups': 'cup',
      'tbsp.': 'tbsp',
      'T': 'tbsp',
      't': 'tsp',
      'fl oz': 'floz',
      'fluid ounces': 'floz',
      'grams': 'g',
      'L': 'l',
    };

    for (final MapEntry(key: name, value: code) in names.entries) {
      expect(IngredientLineParser.findUnit(name)?.code, code, reason: name);
    }
  });

  test('a word that is no unit is not found', () {
    for (final name in ['', 'pinch', 'cups of', '2 cups', 'parsec']) {
      expect(IngredientLineParser.findUnit(name), isNull, reason: name);
    }
  });
}
