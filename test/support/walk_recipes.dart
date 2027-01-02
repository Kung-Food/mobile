import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_recipe.dart';
import 'signed_in_app.dart';
import 'walk_app.dart';

/// Shows the recipe list with recipes, its filters with some on, its sort, a
/// search with no match and a copy that cannot be made, and calls [look] at
/// each place.
Future<void> lookThroughRecipes(
  WidgetTester tester,
  Size screen,
  Future<void> Function(String where) look,
) async {
  // Some controls are found by what a screen reader calls them.
  final semantics = tester.ensureSemantics();
  final phone = await createSignedInPhone();
  phone.home.cookbooks['flat'] = [('weeknights', 'Weeknights')];
  phone.home.recipes['flat'] = [
    FakeRecipe(
      'a',
      title: 'Slow cooked aubergine with chickpeas',
      totalMinutes: 95,
      tags: ['Vegetarian', 'Freezes well'],
      ingredients: ['2 aubergines'],
      cookbookIds: ['weeknights'],
      verdicts: [
        ('Robin', 'Loved'),
        ('Sam', 'Liked'),
        ('Casey', 'Tolerated'),
        ('Noor', 'Refused'),
      ],
    ),
    FakeRecipe('b', title: 'Plain rice'),
  ];
  await startApp(tester, screen, phone: phone);
  await tapSettled(tester, findTab('Recipes'));
  await lookDownPage(tester, () => look('the list'));
  // A screen reader is not told of what is far above the screen.
  tester
      .state<ScrollableState>(find.byType(Scrollable).first)
      .position
      .jumpTo(0);
  await tester.pumpAndSettle();

  await tapSettled(tester, find.bySemanticsLabel('Sort, Name A–Z'));
  await look('the sort');
  await tapSettled(tester, find.text('Quickest'));

  await tapSettled(tester, find.bySemanticsLabel('Filters'));
  await look('the filters');
  await tapSettled(tester, find.bySemanticsLabel('Robin'));
  await look('the filters with one on');
  await tapSettled(tester, find.textContaining('Show '));

  await tester.enterText(find.byType(EditableText), 'nothing like this');
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
  await look('no match');

  await tester.pumpWidget(const SizedBox());
  final away = await createSignedInPhone();
  away.home.isUnreachable = true;
  await startApp(tester, screen, phone: away);
  await tapSettled(tester, findTab('Recipes'));
  await look('recipes that could not be copied');
  semantics.dispose();
}
