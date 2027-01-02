import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/ui/app_tabs.dart';

import 'fake_recipe.dart';
import 'signed_in_app.dart';
import 'walk_app.dart';

const _line = FakeRecipe.buildLine;
const _ratio = FakeRecipe.buildFraction;

/// A recipe with something of everything a recipe page shows.
FakeRecipe buildStew() => FakeRecipe(
  'stew',
  title: 'Bean stew',
  photoVersion: 'v1',
  photoEdges: [320, 1280],
  cookbookIds: ['weeknights', 'baking'],
  lastCookedOn: '2026-03-05',
  verdicts: [('Robin', 'Loved')],
  detail: {
    'yield': {'amount': _ratio(4), 'amountTo': null, 'unit': null},
    'prepMinutes': 15,
    'cookMinutes': 30,
    'totalMinutes': 60,
    'ingredientGroups': [
      {
        'id': 'pot',
        'name': 'For the pot',
        'lines': [
          _line('beans', {
            'quantity': _ratio(2),
            'unit': 'cup',
            'weight': {
              'grams': _ratio(200),
              'gramsTo': null,
              'source': 'usda',
              'estimate': true,
              'basis': {
                'measure': 'cup',
                'preparation': null,
                'grams': _ratio(200),
              },
            },
          }),
          _line('dough', {
            'subRecipe': {
              'id': 'dough',
              'title': 'Pizza dough',
              'scale': _ratio(1, 2),
            },
          }),
        ],
      },
    ],
    'stepGroups': [
      {
        'id': 'steps',
        'name': null,
        'steps': [
          {
            'id': 'one',
            'text': 'Rinse the beans.',
            'links': [
              {'lineId': 'beans', 'start': 6, 'length': 9},
            ],
          },
          {
            'id': 'two',
            'text': 'Bake in an 8 inch square tin until it is done.',
            'links': <Object>[],
          },
        ],
      },
    ],
    'notes': ['Freezes for a month.', 'Better the next day.'],
    'tags': ['Freezes well'],
    'cookLog': {
      'lastCookedOn': '2026-03-05',
      'timesCooked': 4,
      'verdicts': [
        {
          'eaterId': 'eater-Robin',
          'eaterName': 'Robin',
          'verdict': 'Loved',
          'cookedOn': '2026-03-05',
        },
      ],
      'lastNote': {'text': 'Less salt.', 'cookedOn': '2026-03-05'},
    },
    'foodConflicts': [
      {
        'eaterId': 'eater-Robin',
        'eaterName': 'Robin',
        'food': 'peanut',
        'foodName': 'Peanut',
        'kind': 'Allergy',
        'lineIds': <String>[],
      },
    ],
    'nutrition': {
      'basis': 'serving',
      'servings': _ratio(4),
      'counted': 1,
      'lines': 2,
      'notCounted': ['dough'],
      'nutrients': [
        {
          'key': 'calories',
          'amount': _ratio(240),
          'shown': '240',
          'partial': true,
        },
      ],
    },
    'provenance': {
      'sourceUrl': 'https://example.com/stew',
      'importId': null,
      'method': 'JsonLd',
      'importedAt': '2026-01-01T00:00:00Z',
      'parserVersion': 1,
      'kind': 'Url',
    },
  },
);

/// The recipe that the stew uses, with neither photo nor notes.
FakeRecipe buildDough() => FakeRecipe(
  'dough',
  title: 'Pizza dough',
  detail: {
    'yield': {'amount': _ratio(2), 'amountTo': null, 'unit': 'bases'},
    'ingredientGroups': [
      {
        'id': 'bowl',
        'name': null,
        'lines': [
          _line('flour', {'quantity': _ratio(3), 'unit': 'cup'}),
        ],
      },
    ],
  },
);

/// Shows the recipe page with its tabs, its sheets and a recipe that is not on
/// the phone, on a screen of this size, and calls [look] at each place.
Future<void> lookThroughRecipe(
  WidgetTester tester,
  Size screen,
  Future<void> Function(String where) look,
) async {
  // Some controls are found by what a screen reader calls them.
  final semantics = tester.ensureSemantics();
  final phone = await createSignedInPhone();
  phone.home.cookbooks['flat'] = [('weeknights', 'Weeknights')];
  phone.home.recipes['flat'] = [buildStew()];
  await startApp(tester, screen, phone: phone);
  await tapSettled(tester, findTab('Recipes'));
  await tapSettled(tester, find.text('Bean stew'));

  ScrollPosition readPage() =>
      tester.state<ScrollableState>(find.byType(Scrollable).first).position;

  /// Scrolls until a control is built and on the screen, and taps it.
  Future<void> reach(Finder finder) async {
    readPage().jumpTo(0);
    await tester.pumpAndSettle();
    while (finder.hitTestable().evaluate().isEmpty &&
        readPage().pixels < readPage().maxScrollExtent) {
      readPage().jumpTo(readPage().pixels + 100);
      await tester.pumpAndSettle();
    }
    await tapSettled(tester, finder);
  }

  Finder findTabOfPage(String label) => find.descendant(
    of: find.byType(AppTabs),
    matching: find.text(label, skipOffstage: false),
    skipOffstage: false,
  );

  for (final tab in ['Ingredients', 'Instructions', 'Notes', 'Nutrition']) {
    readPage().jumpTo(0);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      findTabOfPage(tab),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tapSettled(tester, findTabOfPage(tab));
    readPage().jumpTo(0);
    await tester.pumpAndSettle();
    await lookDownPage(tester, () => look('the tab $tab'));
  }

  await tester.scrollUntilVisible(
    findTabOfPage('Ingredients'),
    -100,
    scrollable: find.byType(Scrollable).first,
  );
  await tapSettled(tester, findTabOfPage('Ingredients'));

  await reach(find.bySemanticsLabel('Units, US'));
  await look('the units');
  await tapSettled(tester, find.bySemanticsLabel('Close'));

  await reach(find.bySemanticsLabel('More ways to scale'));
  await look('the ways to scale');
  await tapSettled(tester, find.text('From what you have'));
  await look('the lines to scale from');
  await tapSettled(tester, find.text('2 cups beans').last);
  await tester.enterText(find.byType(EditableText).last, '4.3');
  await tester.pumpAndSettle();
  await look('from what you have');
  await tapSettled(tester, find.bySemanticsLabel('Close'));

  await reach(find.bySemanticsLabel('More ways to scale'));
  await tapSettled(tester, find.text('To your pan'));
  await tester.enterText(find.byType(EditableText).last, 'a bowl');
  await tester.pumpAndSettle();
  await look('to your pan');
  await tapSettled(tester, find.bySemanticsLabel('Close'));

  await reach(find.textContaining('Recipe: Pizza dough'));
  await look('a recipe that is not on the phone');
  semantics.dispose();
}

/// Pulls the recipe page on the screen down from its top.
Future<void> pullRecipe(WidgetTester tester) async {
  final page = tester.state<ScrollableState>(find.byType(Scrollable).first);
  page.position.jumpTo(0);
  await tester.pumpAndSettle();
  await tester.fling(find.byType(Scrollable).first, const Offset(0, 500), 1000);
  await tester.pumpAndSettle();
}
