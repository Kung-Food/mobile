import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/ui/generated/app_colors.dart';

import '../../support/fake_recipe.dart';
import '../../support/load_fonts.dart';
import '../../support/open_recipe.dart';
import '../../support/signed_in_app.dart';
import '../../support/test_phone.dart';
import '../../support/walk_app.dart';
import '../../support/walk_recipe.dart';

/// Makes a line of one of a unit, of a food that scales as [mode] says.
Map<String, Object?> buildModeLine(String id, String mode) =>
    FakeRecipe.buildLine(id, {
      'quantity': FakeRecipe.buildFraction(1),
      'unit': 'tsp',
      'knownFood': {
        'id': id,
        'name': id,
        'category': 'other',
        'aisle': 'other',
        'scaleMode': mode,
      },
    });

/// Makes a line that uses the dough.
Map<String, Object?> buildDoughLine(
  String id, {
  int? times,
  bool hasAmount = false,
}) => FakeRecipe.buildLine(id, {
  if (hasAmount) ...{'quantity': FakeRecipe.buildFraction(1), 'unit': 'cup'},
  'subRecipe': {
    'id': 'dough',
    'title': 'Pizza dough',
    'scale': times == null ? null : FakeRecipe.buildFraction(times),
  },
});

/// A recipe with the lines that are shown with words of their own.
FakeRecipe buildOdd() => FakeRecipe(
  'odd',
  title: 'Odd pot',
  detail: {
    'yield': {
      'amount': FakeRecipe.buildFraction(4),
      'amountTo': null,
      'unit': null,
    },
    'ingredientGroups': [
      {
        'id': 'g',
        'name': null,
        'lines': [
          buildModeLine('salt', 'sublinear'),
          buildModeLine('spray', 'fixed'),
          buildDoughLine('plain'),
          buildDoughLine('unmatched', hasAmount: true),
          buildDoughLine('many', times: 200),
          // An amount in a unit this app does not know.
          FakeRecipe.buildLine('smidgen', {
            'quantity': FakeRecipe.buildFraction(1),
            'unit': 'smidgen',
            'subRecipe': {'id': 'dough', 'title': 'Pizza dough', 'scale': null},
          }),
        ],
      },
    ],
    'stepGroups': [
      {
        'id': 's',
        'name': null,
        'steps': [
          {
            'id': 'one',
            'text': 'Add salt and spray.',
            'links': [
              {'lineId': 'salt', 'start': 4, 'length': 4},
              {'lineId': 'spray', 'start': 13, 'length': 5},
            ],
          },
        ],
      },
    ],
    'copiedFrom': {
      'cookbookId': 'c',
      'recipeId': 'r',
      'householdName': 'Elm Street',
      'copiedAt': '2026-01-01T00:00:00Z',
    },
  },
);

void main() {
  late TestPhone phone;

  setUpAll(loadFonts);

  setUp(() async {
    phone = await createSignedInPhone();
    phone.home.recipes['flat'] = [buildOdd(), buildDough(), buildStew()];
  });

  testWidgets('a line says when it is not scaled or to be tasted, and so does '
      'the sheet of a step', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpPhone(tester, phone);
    await tapSettled(tester, findTab('Recipes'));
    await tapSettled(tester, find.text('Odd pot'));
    await chooseRecipeScale(tester, '2×');

    expect(find.text('taste and adjust'), findsOneWidget);
    expect(find.text('not scaled'), findsNWidgets(2));
    expect(find.bySemanticsLabel(RegExp('Scaled by 2×')), findsOneWidget);
    await tapSettled(tester, find.text('Instructions'));
    for (final (food, words) in [
      ('salt', 'taste and adjust'),
      ('spray', 'not scaled'),
    ]) {
      await tester.tapOnText(find.textRange.ofSubstring(food).first);
      await tester.pumpAndSettle();
      expect(find.text(words), findsOneWidget, reason: food);
      // The food is said once.
      expect(find.text(food), findsOneWidget, reason: food);
      await tapSettled(tester, find.bySemanticsLabel('Close'));
    }
    semantics.dispose();
  });

  testWidgets('a linked line is not scaled only when its amount matches no '
      'factor, and without one opens at its own kept scale', (tester) async {
    final semantics = tester.ensureSemantics();
    await openRecipePage(tester, phone, 'Pizza dough');
    await chooseRecipeScale(tester, '2×');
    await leavePage(tester);
    await tapSettled(tester, find.text('Odd pot'));

    expect(find.text('Recipe: Pizza dough'), findsOneWidget);
    // One has an amount with no factor, and one is shown as written.
    expect(find.text('Recipe: Pizza dough · Not scaled'), findsNWidgets(2));
    await tapSettled(tester, find.text('Recipe: Pizza dough'));
    expect(find.text('6 cups'), findsOneWidget);
    await leavePage(tester);
    await tapSettled(tester, find.text('Recipe: Pizza dough, at 200×'));
    expect(find.text('600 cups'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('an estimate is spoken and explained, and a copied recipe says '
      'whose it was', (tester) async {
    final semantics = tester.ensureSemantics();
    await openRecipePage(tester, phone, 'Bean stew');
    await chooseRecipeUnits(tester, 'Grams');

    expect(find.textContaining('~ means about'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('about 200 g, estimated')),
      findsOneWidget,
    );
    await leavePage(tester);
    await tapSettled(tester, find.text('Odd pot'));
    expect(find.text('Copied from Elm Street'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the result of a scaling sheet is told as it changes', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openRecipePage(tester, phone, 'Bean stew');
    await chooseRecipeScale(tester, 'From what you have');
    await tapSettled(tester, find.text('2 cups beans'));

    await tester.enterText(find.byType(EditableText).last, '5');
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.text('Scales the recipe by 2½×.')),
      isSemantics(isLiveRegion: true),
    );
    semantics.dispose();
  });

  testWidgets('an allergy is in the bad tone and what someone avoids in the '
      'caution tone', (tester) async {
    phone.home.recipes['flat'] = [
      FakeRecipe(
        'soup',
        title: 'Soup',
        detail: {
          'foodConflicts': [
            for (final (food, kind) in [
              ('Peanut', 'Allergy'),
              ('Okra', 'Avoids'),
            ])
              {
                'eaterId': 'eater-Robin',
                'eaterName': 'Robin',
                'food': food.toLowerCase(),
                'foodName': food,
                'kind': kind,
                'lineIds': <String>[],
              },
          ],
        },
      ),
    ];
    await openRecipePage(tester, phone, 'Soup');

    Color? readInk(String words) =>
        tester.widget<Text>(find.textContaining(words)).style?.color;

    expect(readInk('peanut'), AppColors.light.badInk);
    expect(readInk('okra'), AppColors.light.cautionInk);
  });
}
