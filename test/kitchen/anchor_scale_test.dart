import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/kitchen/anchor_scale.dart';

import '../support/kitchen_tables.dart';

void main() {
  for (final row in readRows(anchorTables)) {
    test(row['id']! as String, () {
      final expected = row['expect']! as Map<String, Object?>;
      final have = row['have']! as Map<String, Object?>;
      final line = parseQuantity(row['line']);
      final amount = parseFraction(have['amount']);
      final unit = parseUnit(have['unit']);

      final factor = switch (row['by']) {
        null => AnchorScale.calculateFactor(line, amount, unit),
        'weight' => AnchorScale.calculateFactorByWeight(
          line,
          amount,
          unit!,
          parseFraction(row['lineGrams']),
        ),
        'each' => AnchorScale.calculateFactorByEach(
          line,
          amount,
          parseFraction(row['each']),
        ),
        final other => throw StateError('Unknown anchor row by $other.'),
      };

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
}
