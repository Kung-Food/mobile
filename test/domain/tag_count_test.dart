import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/tag_count.dart';
import 'package:kung_food/domain/tag_key.dart';

import '../support/build_entry.dart';

void main() {
  test('labels that differ in case, accents or spaces are one tag', () {
    expect(buildTagKey('  Crème   Fraîche '), buildTagKey('creme fraiche'));
  });

  test('a label is compared as the server compares it', () {
    expect(buildTagKey('Smørrebrød'), 'smørrebrød');
    expect(buildTagKey('Bacon’s'), 'bacon’s');
  });

  test('tags are counted, most used first, then by name, each as its newest '
      'recipe writes it', () {
    final counts = countTags([
      buildEntry('a', created: '2026-01-01', tags: ['dinner', 'Baking']),
      buildEntry('b', created: '2026-02-01', tags: ['Dinner', 'apple']),
    ]);

    expect(
      [for (final tag in counts) (tag.label, tag.count)],
      [('Dinner', 2), ('apple', 1), ('Baking', 1)],
    );
  });
}
