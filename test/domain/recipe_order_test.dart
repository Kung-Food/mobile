import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/recipe_order.dart';
import 'package:kung_food/domain/verdict_kind.dart';

import '../support/build_entry.dart';

void main() {
  final apple = buildEntry(
    'apple pie',
    created: '2026-03-01',
    viewed: '2026-05-01',
    cooked: '2026-06-01',
    minutes: 90,
    verdicts: {'Sam': VerdictKind.tolerated},
  );
  final eclair = buildEntry(
    'Éclair',
    created: '2026-02-01',
    updated: '2026-09-01',
    minutes: 20,
    verdicts: {'Sam': VerdictKind.loved, 'Robin': VerdictKind.refused},
  );
  final fig = buildEntry(
    'Fig tart',
    created: '2026-04-01',
    viewed: '2026-07-01',
    cooked: '2026-01-01',
    verdicts: {'Sam': VerdictKind.liked},
  );
  final all = [fig, eclair, apple];

  for (final (order, titles) in [
    (RecipeOrder.nameAscending, ['apple pie', 'Éclair', 'Fig tart']),
    (RecipeOrder.nameDescending, ['Fig tart', 'Éclair', 'apple pie']),
    (RecipeOrder.newest, ['Fig tart', 'apple pie', 'Éclair']),
    (RecipeOrder.edited, ['Éclair', 'Fig tart', 'apple pie']),
    (RecipeOrder.viewed, ['Fig tart', 'apple pie', 'Éclair']),
    (RecipeOrder.notCooked, ['Fig tart', 'apple pie', 'Éclair']),
    (RecipeOrder.cooked, ['apple pie', 'Fig tart', 'Éclair']),
    (RecipeOrder.liked, ['Fig tart', 'apple pie', 'Éclair']),
    (RecipeOrder.quickest, ['Éclair', 'apple pie', 'Fig tart']),
  ]) {
    test('the order ${order.name}', () {
      expect(listTitles(sortRecipes(all, order)), titles);
    });
  }

  test('equal ones are by name, folded and then as written', () {
    final same = [
      buildEntry('cafe'),
      buildEntry('Cake'),
      buildEntry('café'),
      buildEntry('Cafe'),
    ];
    expect(listTitles(sortRecipes(same, RecipeOrder.quickest)), [
      'Cafe',
      'cafe',
      'café',
      'Cake',
    ]);
  });
}
