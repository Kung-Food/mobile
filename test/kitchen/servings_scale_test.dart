import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/scaled_yield.dart';
import 'package:kung_food/kitchen/servings_scale.dart';

import '../support/kitchen_tables.dart';

void main() {
  for (final row in readRows(servingsTables)) {
    test(row['id']! as String, () {
      final base = row['base']! as Map<String, Object?>;
      final expected = row['expect']! as Map<String, Object?>;
      final baseAmount = parseFraction(base['amount']);
      final wanted = parseOptionalFraction(row['wanted']);
      (Rational, ScaledYield) scaleRow() {
        final factor = wanted == null
            ? parseFraction(row['factor'])
            : ServingsScale.calculateFactor(baseAmount, wanted);
        return (
          factor,
          ServingsScale.scaleYield(
            baseAmount,
            parseOptionalFraction(base['to']),
            factor,
          ),
        );
      }

      if (expected['refused'] == true) {
        expect(scaleRow, throwsArgumentError);
        return;
      }
      final (factor, scaled) = scaleRow();

      if (expected['factor'] != null) {
        expect(factor, parseFraction(expected['factor']));
      }
      expect(scaled.amount, parseFraction(expected['amount']));
      expect(scaled.amountTo, parseOptionalFraction(expected['to']));
      expect(ServingsScale.formatYield(scaled), expected['text']);
    });
  }
}
