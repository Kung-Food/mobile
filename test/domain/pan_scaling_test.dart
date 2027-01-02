import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/pan_scaling.dart';
import 'package:kung_food/domain/scaling_result.dart';
import 'package:kung_food/kitchen/rational.dart';

void main() {
  Rational ratio(int n, [int d = 1]) => Rational.fromInts(n, d);

  test('the scale is by the areas, with a multiplier when one is close', () {
    expect(
      computePanScaling('9 in round', '9x13'),
      ScalingReady(ratio(5876, 3195), ratio(2)),
    );
    expect(
      computePanScaling('8 in square', '9x13'),
      ScalingReady(ratio(117, 64), ratio(2)),
    );
    expect(
      computePanScaling('9 in round', '12 in'),
      ScalingReady(ratio(16, 9)),
    );
  });

  test('says nothing until your pan is typed', () {
    expect(computePanScaling('9 in round', ''), isA<ScalingIdle>());
    expect(computePanScaling('', ' '), isA<ScalingIdle>());
  });

  test('refuses what is no pan, and what is past the limits', () {
    for (final (recipe, yours) in [
      ('big', ''),
      ('', '9x13'),
      ('9 in', 'big'),
      ('9 in', '0'),
      ('9 in', '9x0'),
    ]) {
      expect(
        computePanScaling(recipe, yours),
        isA<ScalingInvalid>(),
        reason: '$recipe|$yours',
      );
    }
    for (final yours in ['500 in', '0.5 in']) {
      expect(computePanScaling('9 in', yours), isA<ScalingOutOfRange>());
    }
  });
}
