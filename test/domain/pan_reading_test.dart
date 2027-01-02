import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/pan_reading.dart';

void main() {
  String? format(String typed) => switch (readPan(typed)) {
    null => null,
    final pan => formatPanInput(pan),
  };

  const typed = [
    ('9', '9 in round'),
    ('9 in', '9 in round'),
    ('9"', '9 in round'),
    ('9-inch', '9 in round'),
    ('9 inches round', '9 in round'),
    ('9.5 round', '9.5 in round'),
    ('8 1/2 in round', '8.5 in round'),
    ('23 cm', '23 cm round'),
    ('23 cm round', '23 cm round'),
    ('8 square', '8 in square'),
    ('8 in square', '8 in square'),
    ('20 cm square', '20 cm square'),
    ('9x13', '9x13 in'),
    ('9 x 13', '9x13 in'),
    ('9×13', '9x13 in'),
    ('9-by-13', '9x13 in'),
    ('9 by 13', '9x13 in'),
    ('9x13-inch', '9x13 in'),
    ('9x13 inches', '9x13 in'),
    ('9x13"', '9x13 in'),
    ('23x33 cm', '23x33 cm'),
    ('8x8', '8 in square'),
    ('  9X13  ', '9x13 in'),
    ('big', null),
    ('', null),
    ('0', null),
    ('0x13', null),
    ('-9', null),
    ('9x', null),
    ('9x13 round', null),
    ('9 round square', null),
    ('9 furlongs', null),
    ('1.5 1/2', null),
  ];

  test('a typed pan is read, and written back one way', () {
    for (final (input, canonical) in typed) {
      expect(format(input), canonical, reason: input);
      if (canonical != null) expect(format(canonical), canonical);
    }
  });

  for (final (name, steps, canonical) in [
    ('a round pan', ['Grease a 9-inch round cake pan.'], '9 in round'),
    (
      'a rectangle',
      ['Heat the oven. Pour into a 9x13-inch baking dish.'],
      '9x13 in',
    ),
    ('the first of two sizes', ['Use a 9x13-inch (23x33 cm) pan.'], '9x13 in'),
    ('a size in cm', ['Line a 23 cm springform pan.'], '23 cm round'),
    ('a square pan', ['Pour into an 8-inch square baking pan.'], '8 in square'),
    ('a spaced inch', ['Butter a 9 inch pie plate.'], '9 in round'),
    (
      'a skillet',
      ['Heat a 10-inch cast-iron skillet over medium.'],
      '10 in round',
    ),
    ('a tin', ['Line a 20 cm round tin with paper.'], '20 cm round'),
    ('a loaf pan with a width', ['Grease a 9x5-inch loaf pan.'], '9x5 in'),
    (
      'the first match across steps',
      [
        'Preheat the oven.',
        'Grease a 8-inch square pan.',
        'Use a 9x13-inch pan next time.',
      ],
      '8 in square',
    ),
    (
      'no size before a pan word',
      ['Cut into 2-inch squares.', 'Bake 25 minutes in the oven.'],
      null,
    ),
    ('a size in another sentence', ['Roll to 9 inches. Place in a pan.'], null),
    ('no size at all', ['Grease a baking pan.'], null),
    ('a bundt pan', ['Grease a 10-inch bundt pan.'], null),
    ('a tube pan', ['Use a 10-inch tube pan.'], null),
    ('a ring pan', ['Use a 9-inch ring pan.'], null),
    ('a muffin tin', ['Fill a 12-cup muffin tin.'], null),
    ('a loaf pan with one number', ['Grease a 9-inch loaf pan.'], null),
    ('a size in cups', ['Use an 8-cup baking dish.'], null),
    ('minutes before a pan', ['Bake 25 minutes, then cool in the pan.'], null),
    (
      'a bundt first and a round after',
      ['Not a 10-inch bundt pan. Use a 9-inch round pan.'],
      '9 in round',
    ),
    ('no steps', <String>[], null),
  ]) {
    test('the pan in the steps: $name', () {
      final pan = findPanInSteps(steps);

      expect(pan == null ? null : formatPanInput(pan), canonical);
    });
  }
}
