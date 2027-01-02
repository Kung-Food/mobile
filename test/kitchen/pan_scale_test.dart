import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/kitchen/anchor_scale.dart';
import 'package:kung_food/kitchen/pan.dart';
import 'package:kung_food/kitchen/pan_scale.dart';
import 'package:kung_food/kitchen/pan_unit.dart';
import 'package:kung_food/kitchen/rational.dart';

import '../support/kitchen_tables.dart';

void main() {
  for (final row in readRows(panTables)) {
    test(row['id']! as String, () {
      final expected = row['expect']! as Map<String, Object?>;

      final factor = PanScale.calculateFactor(
        _parsePan(row['recipe']),
        _parsePan(row['yours']),
      );

      expect(factor, parseOptionalFraction(expected['factor']));
      if (factor == null) {
        expect(expected['refused'], true);
      } else {
        expect(
          AnchorScale.offerMultiplier(factor),
          parseOptionalFraction(expected['offer']),
        );
      }
    });
  }

  test('a rectangle with no length has no factor', () {
    Pan cut(int width, int length) => Pan.rectangle(
      Rational.fromInts(width),
      Rational.fromInts(length),
      PanUnit.inch,
    );

    expect(PanScale.calculateFactor(cut(9, 0), cut(9, 13)), isNull);
    expect(PanScale.calculateFactor(cut(9, 13), cut(9, 0)), isNull);
  });
}

Pan _parsePan(Object? pan) {
  final row = pan! as Map<String, Object?>;
  final unit = switch (row['unit']) {
    'in' => PanUnit.inch,
    'cm' => PanUnit.centimetre,
    final other => throw StateError('Unknown pan unit $other.'),
  };
  return switch (row['shape']) {
    'round' => Pan.round(parseFraction(row['size']), unit),
    'square' => Pan.square(parseFraction(row['size']), unit),
    'rectangle' => Pan.rectangle(
      parseFraction(row['width']),
      parseFraction(row['length']),
      unit,
    ),
    final other => throw StateError('Unknown pan shape $other.'),
  };
}
