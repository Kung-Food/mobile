import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/kitchen/line_scale_mode_resolver.dart';
import 'package:kung_food/kitchen/scale_mode.dart';

import '../support/kitchen_tables.dart';

void main() {
  for (final row in readRows(lineModeTables)) {
    test(row['id']! as String, () {
      expect(
        LineScaleModeResolver.resolveScaleMode(
          ScaleMode.values.byName(row['foodMode']! as String),
          row['lineNote'] as String?,
        ),
        ScaleMode.values.byName(row['expect']! as String),
      );
    });
  }

  test('a phrase with a letter right beside it does not match', () {
    for (final note in ['onto serve', 'éto serve', 'to serveé']) {
      expect(
        LineScaleModeResolver.resolveScaleMode(ScaleMode.linear, note),
        ScaleMode.linear,
        reason: note,
      );
    }
  });
}
