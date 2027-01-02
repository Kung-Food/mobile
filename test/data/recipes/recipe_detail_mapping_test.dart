import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/data/recipes/recipe_repository.dart';
import 'package:kung_food/domain/kept_recipe.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/nutrient_kind.dart';
import 'package:kung_food/domain/recipe.dart';
import 'package:kung_food/domain/recipe_line.dart';
import 'package:kung_food/domain/recipe_source.dart';
import 'package:kung_food/domain/step_piece.dart';
import 'package:kung_food/domain/verdict_kind.dart';
import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/scale_mode.dart';
import 'package:kung_food/kitchen/unit.dart';
import 'package:kung_food/kitchen/weight_source.dart';

import '../../support/fake_recipe.dart';
import '../../support/recipe_phone.dart';

const _buildLine = FakeRecipe.buildLine;
const _buildFraction = FakeRecipe.buildFraction;

void main() {
  late RecipePhone recipes;
  late Kitchen flat;

  setUp(() async {
    recipes = RecipePhone();
    addTearDown(() => recipes.data.dispose());
    flat = await recipes.signIn();
  });

  /// Reads the recipe the phone keeps of one the server answers with [detail].
  Future<Recipe> keep(Map<String, Object?> detail) async {
    recipes.phone.home.recipes['flat'] = [FakeRecipe('a', detail: detail)];
    await recipes.sync(flat);
    final RecipeRepository repository = await recipes.readRepository(flat);
    return (await repository.watchRecipe('a').first as RecipeKept).recipe;
  }

  Future<List<RecipeLine>> keepLines(List<Map<String, Object?>> lines) async =>
      (await keep({
        'ingredientGroups': [
          {'id': 'g', 'name': 'Sauce', 'lines': lines},
        ],
      })).ingredientGroups.single.lines;

  test('a line has its amount, its weight, how its food scales and the recipe '
      'it uses', () async {
    final line = (await keepLines([
      _buildLine('flour', {
        'quantity': _buildFraction(1, 2),
        'quantityTo': _buildFraction(3, 4),
        'unit': 'cup',
        'note': 'sifted',
        'weight': {
          'grams': _buildFraction(60),
          'gramsTo': _buildFraction(90),
          'source': 'household',
          'estimate': false,
          'basis': {
            'measure': 'cup',
            'preparation': null,
            'grams': _buildFraction(120),
          },
        },
        'knownFood': {
          'id': 'flour',
          'name': 'Flour',
          'category': 'Baking',
          'aisle': 'Baking',
          'scaleMode': 'discrete',
        },
        'subRecipe': {
          'id': 'dough',
          'title': 'Dough',
          'scale': _buildFraction(1, 2),
        },
      }),
    ])).single;

    expect(
      line.quantity,
      Quantity.range(
        Rational.fromInts(1, 2),
        Rational.fromInts(3, 4),
        Unit.cup,
      ),
    );
    expect(
      (line.weight?.grams, line.weight?.gramsTo, line.weight?.source),
      (Rational.fromInts(60), Rational.fromInts(90), WeightSource.household),
    );
    expect(
      (line.food, line.note, line.foodScaleMode, line.isAsWritten),
      ('flour', 'sifted', ScaleMode.discrete, false),
    );
    expect(
      (
        line.linkedRecipe?.id,
        line.linkedRecipe?.title,
        line.linkedRecipe?.factor,
      ),
      ('dough', 'Dough', Rational.fromInts(1, 2)),
    );
  });

  test('a line whose amount, unit or weight this app cannot read is its text, '
      'and never the food without the amount', () async {
    final one = _buildFraction(1);
    final lines = await keepLines([
      _buildLine('unit', {'quantity': one, 'unit': 'glug'}),
      _buildLine('zero', {'quantity': _buildFraction(1, 0)}),
      _buildLine('negative', {'quantity': _buildFraction(-1)}),
      _buildLine('range', {'quantity': _buildFraction(2), 'quantityTo': one}),
      _buildLine('high', {'quantity': one, 'quantityTo': _buildFraction(1, 0)}),
      _buildLine('lone', {'unit': 'cup'}),
      _buildLine('nameless', {'quantity': one, 'food': null}),
      _buildLine('weight', {
        'quantity': one,
        'weight': {
          'grams': _buildFraction(1, 0),
          'gramsTo': null,
          'source': 'usda',
          'estimate': true,
          'basis': {'measure': 'cup', 'preparation': null, 'grams': one},
        },
      }),
    ]);

    for (final line in lines) {
      expect(
        (line.text, line.food, line.quantity, line.weight, line.isAsWritten),
        ('${line.id} as written', null, null, null, true),
        reason: line.id,
      );
    }
    expect((await keepLines([_buildLine('salt')])).single.isAsWritten, isFalse);
  });

  test('a line with a number that the server read no amount from is its text, '
      'which is never scaled', () async {
    Future<bool> checkIsAsWritten(String text) async => (await keepLines([
      _buildLine('a', {'text': text, 'quantity': null, 'unit': null}),
    ])).single.isAsWritten;

    for (final text in ['about 2 cups flour', 'juice of ½ lemon', '(3) eggs']) {
      expect(await checkIsAsWritten(text), isTrue, reason: text);
    }
    for (final text in ['salt to taste', '00 flour, to dust']) {
      expect(await checkIsAsWritten(text), isFalse, reason: text);
    }
  });

  test('a line with no amount is marked as not read when a number stands on '
      'its own in it', () async {
    const marked = ['•2 cups', '+2 tbsp', '(3) eggs', 'Flour:2 cups', '0,5 l'];
    const plain = ['00 flour', 'B12'];

    final lines = await keepLines([
      for (final text in [...marked, ...plain])
        _buildLine(text, {'text': text}),
    ]);

    expect([
      for (final line in lines)
        if (line.isAsWritten) line.text,
    ], marked);
  });

  test('a step is cut where it names a line of the recipe', () async {
    final recipe = await keep({
      'ingredientGroups': [
        {
          'id': 'g',
          'name': null,
          'lines': [_buildLine('eggs')],
        },
      ],
      'stepGroups': [
        {
          'id': 's',
          'name': 'Custard',
          'steps': [
            {
              'id': 'one',
              'text': 'Whisk eggs now.',
              'links': [
                {'lineId': 'eggs', 'start': 6, 'length': 4},
                {'lineId': 'gone', 'start': 11, 'length': 3},
              ],
            },
          ],
        },
      ],
    });

    expect(recipe.stepGroups.single.name, 'Custard');
    expect(recipe.stepGroups.single.steps.single.pieces, const [
      StepPiece('Whisk '),
      StepPiece('eggs', lineId: 'eggs'),
      StepPiece(' now.'),
    ]);
  });

  test('a recipe has what the server says of it', () async {
    final recipe = await keep({
      'yield': {
        'amount': _buildFraction(4),
        'amountTo': _buildFraction(6),
        'unit': 'buns',
      },
      'prepMinutes': 15,
      'cookMinutes': 30,
      'totalMinutes': 60,
      'notes': ['Freezes well.'],
      'tags': ['Baking'],
      'cookLog': {
        'lastCookedOn': '2026-12-20',
        'timesCooked': 4,
        'verdicts': [
          {
            'eaterId': 'r',
            'eaterName': 'Robin',
            'verdict': 'Loved',
            'cookedOn': '2026-12-20',
          },
          {
            'eaterId': 's',
            'eaterName': 'Sam',
            'verdict': 'Devoured',
            'cookedOn': '2026-12-20',
          },
        ],
        'lastNote': {'text': 'Less salt', 'cookedOn': '2026-12-01'},
      },
      'foodConflicts': [
        {
          'eaterId': 'r',
          'eaterName': 'Robin',
          'food': 'peanut',
          'foodName': 'Peanut',
          'kind': 'Allergy',
          'lineIds': <String>[],
        },
        {
          'eaterId': 's',
          'eaterName': 'Sam',
          'food': 'okra',
          'foodName': 'Okra',
          'kind': 'Dreads',
          'lineIds': <String>[],
        },
      ],
      'nutrition': {
        'basis': 'serving',
        'servings': _buildFraction(4),
        'counted': 3,
        'lines': 4,
        'notCounted': ['a pinch of love'],
        'nutrients': [
          {
            'key': 'calories',
            'amount': _buildFraction(240),
            'shown': '240',
            'partial': true,
          },
          {
            'key': 'magic',
            'amount': _buildFraction(1),
            'shown': '1',
            'partial': false,
          },
        ],
      },
      'copiedFrom': {
        'householdName': 'Cabin',
        'cookbookId': 'c',
        'recipeId': 'r',
        'copiedAt': '2026-01-01T00:00:00Z',
      },
    });

    expect(
      (recipe.recipeYield?.amount, recipe.recipeYield?.amountTo),
      (Rational.fromInts(4), Rational.fromInts(6)),
    );
    expect(recipe.recipeYield?.unit, 'buns');
    expect(
      (recipe.prepMinutes, recipe.cookMinutes, recipe.totalMinutes),
      (15, 30, 60),
    );
    expect(
      (recipe.notes.single, recipe.tags.single, recipe.copiedFrom),
      ('Freezes well.', 'Baking', 'Cabin'),
    );
    final cooked = recipe.cookSummary!;
    expect(
      (cooked.lastCookedOn, cooked.timesCooked, cooked.verdicts.single.kind),
      (DateTime.utc(2026, 12, 20), 4, VerdictKind.loved),
    );
    expect(
      (cooked.lastNote?.text, cooked.lastNote?.cookedOn),
      ('Less salt', DateTime.utc(2026, 12, 1)),
    );
    expect(
      [for (final it in recipe.foodConflicts) (it.foodName, it.isAllergy)],
      [('Peanut', true), ('Okra', false)],
    );
    final nutrition = recipe.nutrition!;
    expect(
      (nutrition.isPerServing, nutrition.counted, nutrition.lines),
      (true, 3, 4),
    );
    expect(nutrition.notCounted, ['a pinch of love']);
    expect(
      [for (final it in nutrition.nutrients) (it.kind, it.shown, it.isPartial)],
      [(NutrientKind.calories, '240', true)],
    );
  });

  test('a yield with no amount that can be read is its words only', () async {
    for (final amount in [null, _buildFraction(1, 0), _buildFraction(0)]) {
      final recipe = await keep({
        'yield': {
          'amount': amount,
          'amountTo': _buildFraction(6),
          'unit': 'a tin',
        },
      });

      expect(
        (
          recipe.recipeYield?.amount,
          recipe.recipeYield?.amountTo,
          recipe.recipeYield?.unit,
        ),
        (null, null, 'a tin'),
      );
    }
  });

  test('a source has a link only when its address is http or https', () async {
    Future<RecipeSource?> keepSource(Map<String, Object?> provenance) async =>
        (await keep({
          'provenance': {
            'sourceUrl': null,
            'importId': null,
            'method': 'JsonLd',
            'importedAt': '2026-01-01T00:00:00Z',
            'parserVersion': 1,
            ...provenance,
          },
        })).source;

    final page = await keepSource({
      'kind': 'Url',
      'sourceUrl': 'HTTPS://example.com/soup',
    });
    expect((page as PageSource).url.host, 'example.com');
    for (final address in [
      null,
      'javascript:alert(1)',
      'ftp://example.com',
      'https://',
    ]) {
      expect(
        await keepSource({'kind': 'Url', 'sourceUrl': address}),
        isNull,
        reason: '$address',
      );
    }
    final assistant = await keepSource({
      'kind': 'Assistant',
      'assistantTokenName': 'Helper',
      'sourceUrl': 'data:text/html,x',
    });
    expect(
      ((assistant as AssistantSource).tokenName, assistant.url),
      ('Helper', null),
    );
    final drive = await keepSource({
      'kind': 'File',
      'fileName': 'soup.pdf',
      'driveFileId': 'a b',
    });
    expect(
      '${(drive as DriveSource).url}',
      'https://drive.google.com/open?id=a+b',
    );
    expect(await keepSource({'kind': 'File', 'fileName': 'a.pdf'}), isNull);
    expect(await keepSource({'kind': 'Text'}), isNull);
  });
}
