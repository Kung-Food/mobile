import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/list_status.dart';
import 'package:kung_food/domain/match_kind.dart';
import 'package:kung_food/domain/recipe_match.dart';
import 'package:kung_food/domain/recipe_order.dart';
import 'package:kung_food/domain/verdict_kind.dart';
import 'package:kung_food/features/recipes/recipe_words.dart';
import 'package:kung_food/features/shared/cooking_words.dart';

import '../../support/build_entry.dart';

void main() {
  final today = DateTime(2027, 1, 1);

  test('the line under a name has the time and when it was last cooked', () {
    for (final (minutes, cooked, words) in [
      (25, '2026-12-31', '25 min · cooked yesterday'),
      (90, null, '1 hr 30 min · never cooked'),
      (120, '2026-12-27', '2 hr · cooked 5 days ago'),
      (null, '2026-12-01', 'Cooked 4 weeks ago'),
      (null, '2026-03-03', 'Cooked on 3 March 2026'),
      (null, '2027-01-01', 'Cooked today'),
      (null, null, 'Never cooked'),
    ]) {
      final recipe = buildEntry('a', minutes: minutes, cooked: cooked);
      expect(describeRecipeLine(recipe, today: today), words);
    }
  });

  test('the status of a search and of filters is said as on the web', () {
    String say(String term, int shown, {bool filtered = false}) =>
        describeListStatus(
          judgeListStatus(
            term: term,
            shown: shown,
            total: 5,
            isFiltered: filtered,
          )!,
        );
    expect(say('soup', 0), 'No recipes match "soup".');
    expect(
      say('soup', 0, filtered: true),
      'No recipes match "soup" with these filters.',
    );
    expect(say('soup', 1), '1 recipe matches "soup".');
    expect(say('soup', 2), '2 recipes match "soup".');
    expect(say('', 0, filtered: true), 'No recipes match these filters.');
    expect(say('', 2, filtered: true), '2 of 5 recipes.');
  });

  test('a verdict, a match and an order have words', () {
    expect(describeVerdict('Robin', VerdictKind.liked), 'Robin liked it');
    expect(
      describeMatch(
        const RecipeMatch(kind: MatchKind.ingredient, text: '400 g tomatoes'),
      ),
      'Ingredient: 400 g tomatoes',
    );
    expect(
      [for (final order in RecipeOrder.values) describeOrder(order)],
      [
        'Name A–Z',
        'Name Z–A',
        'Newest added',
        'Recently edited',
        'Recently viewed',
        'Not cooked lately',
        'Recently cooked',
        'Best liked',
        'Quickest',
      ],
    );
    expect(describeOrder(null), 'Best match');
  });
  test('recipes that could not be read are counted', () {
    expect(describeLeftOut(1), '1 recipe could not be read.');
    expect(describeLeftOut(3), '3 recipes could not be read.');
  });
}
