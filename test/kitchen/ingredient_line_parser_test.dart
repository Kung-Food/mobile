import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/kitchen/ingredient_line_parser.dart';
import 'package:kung_food/kitchen/quantity.dart';

import '../support/kitchen_tables.dart';

/// What lines are put together from, to reach the reader's corners.
const _pieces = [
  '1', '0', '2', '10', '1/2', '1/0', '3/4', '0.5', '.5', '1.', ',', '.', //
  '(', ')', '()', ' ', '  ', '\t', '\u00a0', '½', '⅔', '⁄', '-', '–', '—', //
  'to', ' to ', 'of', 'cup', 'cups', 'c', 'T', 't', 'tbsp', 'fl', 'oz', //
  'fl oz', 'g', 'kg', 'ml', 'L', 'x', '×', 'can', '(14 oz)', 'salt', 'eggs', //
  'to taste', 'flour', 'sifted', '🍅', '99999999999999999999999',
];

void main() {
  for (final row in readRows(parseTables)) {
    test(row['id']! as String, () {
      final input = row['input']! as String;

      final parsed = IngredientLineParser.parse(input);

      expect(
        parsed.isParsed
            ? _describeLine(parsed.quantity, parsed.food, parsed.note)
            : 'unparsed',
        _describeExpectedLine(row['expect']! as Map<String, Object?>),
      );
      expect(parsed.original, input);
    });
  }

  // What the golden rows leave open, as the C# engine reads it.
  test('corners of a line are read as the server reads them', () {
    const lines = {
      // No mixed number, since 1/1 is not below one.
      '1-1/1 eggs': 'quantity=[range 1..1 -] food=[eggs] note=[null]',
      // A pack follows a count only.
      '1 cup x 400g tins':
          'quantity=[exact 1 cup] food=[x 400g tins] note=[null]',
      // U+0085 is a space to .NET.
      '1\u0085cup flour': 'quantity=[exact 1 cup] food=[flour] note=[null]',
      // A digit straight after a number is not part of it.
      '1½2 eggs': 'quantity=[exact 1 -] food=[½2 eggs] note=[null]',
      '1 cup OF flour': 'quantity=[exact 1 cup] food=[flour] note=[null]',
      '2 (14 oz) CANS tomatoes':
          'quantity=[exact 2 -] food=[tomatoes] note=[14 oz CANS]',
      '1 cup(packed) sugar':
          'quantity=[exact 1 cup] food=[sugar] note=[packed]',
      '5 gm salt': 'quantity=[exact 5 g] food=[salt] note=[null]',
      '1 tbl oil': 'quantity=[exact 1 tbsp] food=[oil] note=[null]',
      '⅗ cup milk': 'quantity=[exact 3/5 cup] food=[milk] note=[null]',
      '⅚ cup milk': 'quantity=[exact 5/6 cup] food=[milk] note=[null]',
    };

    for (final MapEntry(key: line, value: expected) in lines.entries) {
      final parsed = IngredientLineParser.parse(line);

      expect(
        _describeLine(parsed.quantity, parsed.food, parsed.note),
        expected,
        reason: line,
      );
    }
  });

  test('any text is read into its parts or none, and never fails', () {
    final random = Random(18);
    for (var i = 0; i < 5000; i++) {
      final line = i.isEven
          ? [
              for (var piece = random.nextInt(14); piece > 0; piece--)
                _pieces[random.nextInt(_pieces.length)],
            ].join()
          : String.fromCharCodes([
              for (var unit = random.nextInt(30); unit > 0; unit--)
                random.nextInt(i % 4 == 1 ? 128 : 0x10000),
            ]);

      final parsed = IngredientLineParser.parse(line);

      expect(parsed.original, line);
      if (parsed.isParsed) {
        expect(parsed.food, isNotEmpty, reason: line);
        expect(parsed.note, isNot(''), reason: line);
      } else {
        expect([parsed.quantity, parsed.note], [null, null], reason: line);
      }
    }
  });
}

String _describeLine(Quantity? quantity, String? food, String? note) {
  final amount = quantity == null
      ? ''
      : [
          quantity.kind.name,
          '${quantity.lo}${quantity.hi == null ? '' : '..${quantity.hi}'}',
          quantity.unit?.code ?? '-',
        ].join(' ');
  return 'quantity=[$amount] food=[$food] note=[$note]';
}

String _describeExpectedLine(Map<String, Object?> expected) {
  if (expected['parsed'] != true) return 'unparsed';
  final quantity = expected['quantity'] as Map<String, Object?>?;
  final to = quantity?['to'];
  final amount = quantity == null
      ? ''
      : [
          quantity['kind'],
          '${parseFraction(quantity['amount'])}'
              '${to == null ? '' : '..${parseFraction(to)}'}',
          quantity['unit'] ?? '-',
        ].join(' ');
  return 'quantity=[$amount] food=[${expected['food']}] '
      'note=[${expected['note']}]';
}
