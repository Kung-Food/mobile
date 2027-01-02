import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/person.dart';
import 'package:kung_food/domain/verdict_kind.dart';

import '../support/build_entry.dart';

void main() {
  test('people are everyone with a verdict, by name', () {
    final people = listPeople([
      buildEntry('a', verdicts: {'sam': VerdictKind.liked}),
      buildEntry(
        'b',
        verdicts: {'Robin': VerdictKind.loved, 'sam': VerdictKind.loved},
      ),
    ]);

    expect([for (final person in people) person.name], ['Robin', 'sam']);
  });

  test(
    'a person has the colour of their place among the ids, round the six',
    () {
      final people = [
        for (final id in ['g', 'b', 'a', 'c', 'd', 'e', 'f'])
          Person(id: id, name: id),
      ];
      expect(chooseTone(people, 'a'), 0);
      expect(chooseTone(people, 'c'), 2);
      expect(chooseTone(people, 'g'), 0);
      expect(chooseTone(people, 'nobody'), 0);
    },
  );
}
