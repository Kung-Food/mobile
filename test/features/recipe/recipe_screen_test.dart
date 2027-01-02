import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:kung_food/features/recipe/recipe_screen.dart';
import 'package:kung_food/ui/app_tabs.dart';
import 'package:kung_food/ui/cover/app_cover.dart';

import '../../support/load_fonts.dart';
import '../../support/signed_in_app.dart';
import '../../support/test_phone.dart';
import '../../support/walk_app.dart';
import '../../support/walk_recipe.dart';

const _view = '/api/households/flat/recipes/stew/view';
const _largePhoto = '/api/households/flat/recipes/stew/photo/1280.webp';

void main() {
  late TestPhone phone;

  setUpAll(loadFonts);

  setUp(() async {
    phone = await createSignedInPhone();
    phone.clock.time = DateTime(2026, 3, 10, 12);
    phone.home.recipes['flat'] = [buildStew(), buildDough()];
    phone.home.cookbooks['flat'] = [
      ('weeknights', 'Weeknights'),
      ('baking', 'Baking'),
    ];
  });

  Future<void> openStew(WidgetTester tester) async {
    await pumpPhone(tester, phone);
    await tapSettled(tester, findTab('Recipes'));
    await tapSettled(tester, find.text('Bean stew'));
  }

  Future<void> goBack(WidgetTester tester) =>
      tapSettled(tester, find.bySemanticsLabel('Back').last);

  /// Taps what may be below the screen.
  Future<void> tapText(WidgetTester tester, String words) =>
      tapSettled(tester, find.text(words).last);

  Future<void> chooseUnits(WidgetTester tester, String units) async {
    await tapSettled(tester, find.bySemanticsLabel(RegExp('^Units, ')).last);
    await tapText(tester, units);
  }

  Future<void> chooseScale(WidgetTester tester, String scale) async {
    await tapSettled(tester, find.bySemanticsLabel('More ways to scale').last);
    await tapText(tester, scale);
  }

  String readServingsField(WidgetTester tester) => tester
      .widget<EditableText>(find.byType(EditableText).last)
      .controller
      .text;

  testWidgets('a recipe has its facts, its warnings, what was thought of it '
      'and the note from last time', (tester) async {
    final semantics = tester.ensureSemantics();

    await openStew(tester);

    expect(
      find.text(
        'Servings 4 · Prep 15 min · Cook 30 min · Total 1 hr · '
        'cooked 5 days ago',
      ),
      findsOneWidget,
    );
    expect(find.text('Cooked 4 times'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Robin loved it')), findsOneWidget);
    expect(find.text('Contains peanut: Robin is allergic.'), findsOneWidget);
    expect(find.text('Note from last time'), findsOneWidget);
    expect(find.text('Less salt.'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a tap in the list tells the server and keeps the large photo, '
      'and the page does not wait for either', (tester) async {
    final semantics = tester.ensureSemantics();
    final holds = [
      phone.home.holds[_view] = Completer<void>(),
      phone.home.holds[_largePhoto] = Completer<void>(),
    ];

    await openStew(tester);

    expect(find.text('Cooked 4 times'), findsOneWidget);
    for (final hold in holds) {
      hold.complete();
    }
    await tester.pumpAndSettle();
    expect(phone.home.viewed, ['stew']);
    expect(
      phone.home.requests.map((request) => request.path),
      contains(_largePhoto),
    );
    semantics.dispose();
  });

  testWidgets('an opening that the server refuses says nothing', (
    tester,
  ) async {
    phone.home.intercept = (request) =>
        request.path == _view || request.path == _largePhoto
        ? http.Response('', 500)
        : null;

    await openStew(tester);

    expect(find.text('Cooked 4 times'), findsOneWidget);
    expect(find.text('That did not work. Try again.'), findsNothing);
    expect(find.byType(AppCover), findsOneWidget);
  });

  testWidgets(
    'units and a scale change the amounts at once, and are there when '
    'the recipe is opened again',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await openStew(tester);
      expect(find.text('2 cups'), findsOneWidget);

      await chooseScale(tester, '2×');
      expect(find.text('4 cups'), findsOneWidget);
      expect(readServingsField(tester), '8');
      await chooseUnits(tester, 'Grams');
      expect(find.text('~400 g'), findsOneWidget);

      await goBack(tester);
      await tapSettled(tester, find.text('Bean stew'));

      expect(find.text('~400 g'), findsOneWidget);
      await tapText(tester, 'Reset');
      expect(find.text('~200 g'), findsOneWidget);
      expect(find.text('Reset'), findsNothing);
      semantics.dispose();
    },
  );

  testWidgets('a whole number of servings applies at once, other text when the '
      'field is left or done is pressed, and text that does not read goes '
      'back', (tester) async {
    final semantics = tester.ensureSemantics();
    await openStew(tester);
    final field = find.byType(EditableText);

    await tester.enterText(field, '8');
    await tester.pumpAndSettle();
    expect(find.text('4 cups'), findsOneWidget);

    await tester.enterText(field, '2.');
    await tester.pumpAndSettle();
    expect(find.text('4 cups'), findsOneWidget);
    expect(readServingsField(tester), '2.');
    await tester.enterText(field, '2.0');
    await tester.pumpAndSettle();
    expect(find.text('4 cups'), findsOneWidget);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('1 cup'), findsOneWidget);

    await tester.enterText(field, '6.0');
    await tester.pumpAndSettle();
    // A tap elsewhere leaves the field.
    await tapText(tester, 'Bean stew');
    expect(find.text('3 cups'), findsOneWidget);

    for (final unread in ['', '0', 'many']) {
      await tester.enterText(field, unread);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(readServingsField(tester), '6', reason: unread);
    }

    await tapSettled(tester, find.bySemanticsLabel('More servings'));
    expect(readServingsField(tester), '7');
    await tapSettled(tester, find.bySemanticsLabel('Fewer servings'));
    expect(readServingsField(tester), '6');
    semantics.dispose();
  });

  testWidgets('a recipe that a line uses opens at the scale of the line, which '
      'is kept only when it is changed there', (tester) async {
    final semantics = tester.ensureSemantics();
    await openStew(tester);
    await chooseScale(tester, '2×');

    await tapText(tester, 'Recipe: Pizza dough, at 1×');

    expect(find.text('3 cups'), findsOneWidget);
    await goBack(tester);
    await chooseScale(tester, '1×');
    await tapText(tester, 'Recipe: Pizza dough, at ½×');
    expect(find.text('1½ cups'), findsOneWidget);
    await chooseUnits(tester, 'Metric');
    expect(find.text('350 mL'), findsOneWidget);
    await goBack(tester);
    await goBack(tester);

    // As the list opens it, it has its own scale and the units chosen there.
    await tapSettled(tester, find.text('Pizza dough'));
    expect(find.text('700 mL'), findsOneWidget);

    await goBack(tester);
    await tapSettled(tester, find.text('Bean stew'));
    await tapText(tester, 'Recipe: Pizza dough, at ½×');
    await chooseScale(tester, '3×');
    await goBack(tester);
    await goBack(tester);
    await tapSettled(tester, find.text('Pizza dough'));
    expect(find.text('2.125 L'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('from what you have scales by the amount of one line', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openStew(tester);
    await chooseScale(tester, 'From what you have');
    await tapText(tester, '2 cups beans');
    final amount = find.byType(EditableText).last;

    await tester.enterText(amount, 'some');
    await tester.pumpAndSettle();
    expect(
      find.text('Enter an amount above zero, such as 2.3 or 1 1/2.'),
      findsOneWidget,
    );
    await tester.enterText(amount, '5');
    await tester.pumpAndSettle();
    expect(find.text('Scales the recipe by 2½×.'), findsOneWidget);
    expect(find.text('Round to 2½×'), findsNothing);
    await tapText(tester, 'Scale');

    expect(find.text('5 cups'), findsOneWidget);
    expect(find.text('Scales the recipe by 2½×.'), findsNothing);
    semantics.dispose();
  });

  testWidgets('to your pan scales by the areas of the two pans', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openStew(tester);
    await chooseScale(tester, 'To your pan');

    expect(find.text('Square, 8 in'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).last, 'a bowl');
    await tester.pumpAndSettle();
    expect(
      find.text('Write a pan as 9x13, 8 in square or 23 cm round.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(EditableText).last, '8x16');
    await tester.pumpAndSettle();
    await tapText(tester, 'Scale');

    expect(find.text('4 cups'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a linked ingredient of a step gives its amount at this scale', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openStew(tester);
    await chooseScale(tester, '2×');
    await tapSettled(tester, find.text('Instructions'));

    expect(
      find.text('Amounts written in the steps are not scaled.'),
      findsOneWidget,
    );
    await tester.tapOnText(find.textRange.ofSubstring('the beans'));
    await tester.pumpAndSettle();

    expect(find.text('4 cups'), findsOneWidget);
    expect(find.bySemanticsLabel('Close'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('notes and nutrition have tabs only when there is something, and '
      'another tab starts at its top when the tabs are at the bar', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openStew(tester);
    Finder findTabOfPage(String label) =>
        find.descendant(of: find.byType(AppTabs), matching: find.text(label));
    for (final label in ['Ingredients', 'Instructions', 'Notes', 'Nutrition']) {
      expect(findTabOfPage(label), findsOneWidget);
    }
    expect(
      tester.getSemantics(findTabOfPage('Ingredients')),
      isSemantics(isSelected: true),
    );
    final page = tester.state<ScrollableState>(find.byType(Scrollable).first);

    // Above the bar, another tab leaves the page where it is.
    page.position.jumpTo(40);
    await tester.pumpAndSettle();
    await tester.tap(findTabOfPage('Notes'));
    await tester.pumpAndSettle();
    expect(page.position.pixels, 40);
    expect(
      find.text('Better the next day.', skipOffstage: false),
      findsOneWidget,
    );

    await tester.tap(findTabOfPage('Instructions'));
    await tester.pumpAndSettle();
    page.position.jumpTo(page.position.maxScrollExtent);
    await tester.pumpAndSettle();
    final tabsAtBar = tester.getTopLeft(find.byType(AppTabs)).dy;
    await tester.tap(findTabOfPage('Ingredients'));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.byType(AppTabs)).dy, tabsAtBar);
    expect(
      tester.getTopLeft(find.bySemanticsLabel('More ways to scale')).dy,
      greaterThan(tester.getBottomLeft(find.byType(AppTabs)).dy),
    );

    await goBack(tester);
    await tapSettled(tester, find.text('Pizza dough'));
    expect(find.text('Notes'), findsNothing);
    expect(find.text('Nutrition'), findsNothing);
    semantics.dispose();
  });

  testWidgets('the foot has the source, the cookbooks, the tags and the recipe '
      'on its server', (tester) async {
    await openStew(tester);

    await tapText(tester, 'example.com');
    await tapText(tester, 'Open on home.example.com');

    expect(find.text('Imported from'), findsOneWidget);
    expect(find.text('In Weeknights and Baking'), findsOneWidget);
    expect(find.text('Freezes well'), findsOneWidget);
    expect(phone.links.opened, [
      Uri.parse('https://example.com/stew'),
      Uri.parse('https://home.example.com/recipes/stew'),
    ]);
    phone.links.canOpen = false;
    await tapText(tester, 'Open on home.example.com');
    expect(find.text('Could not open the page.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
  });

  testWidgets('a recipe that is not on the phone says so, and one that goes '
      'while it is open says that it was deleted', (tester) async {
    phone.home.recipes['flat'] = [buildStew()];
    await openStew(tester);

    await tapText(tester, 'Recipe: Pizza dough, at ½×');

    expect(find.text('This recipe is not on the phone.'), findsOneWidget);
    expect(find.text('Open on home.example.com'), findsOneWidget);
    await goBack(tester);

    phone.home.recipes['flat'] = [];
    await pullRecipe(tester);

    expect(find.text('This recipe was deleted.'), findsOneWidget);
  });

  testWidgets('a recipe this version cannot read says so', (tester) async {
    phone.home.recipes['flat'] = [buildStew()];
    await pumpPhone(tester, phone);
    await tapSettled(tester, findTab('Recipes'));
    for (final database in phone.databases.databases.values) {
      database.execute("UPDATE recipe_copies SET recipe = '{}'");
    }

    await tapSettled(tester, find.text('Bean stew'));

    expect(
      find.text('This version of the app cannot read this recipe.'),
      findsOneWidget,
    );
    expect(find.text('Open on home.example.com'), findsOneWidget);
  });

  testWidgets(
    'a pull syncs the kitchen and asks for the large photo again, and '
    'says when that failed',
    (tester) async {
      phone.home.intercept = (request) =>
          request.path == _largePhoto ? http.Response('', 500) : null;
      await openStew(tester);
      phone.home.intercept = null;
      phone.home.requests.clear();

      await pullRecipe(tester);

      expect(
        phone.home.requests.map((request) => request.path),
        containsAllInOrder([
          '/api/households/flat/recipes/stamps',
          _largePhoto,
        ]),
      );

      phone.home.isUnreachable = true;
      await pullRecipe(tester);

      expect(find.text('Could not reach home.example.com.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 9));
      await tester.pumpAndSettle();
    },
  );

  group('the screen', () {
    testWidgets('stays on while a recipe is read, and also with another over '
        'it', (tester) async {
      await openStew(tester);
      expect(phone.screen.isHeldOn, isTrue);

      await tapText(tester, 'Recipe: Pizza dough, at ½×');
      expect(phone.screen.isHeldOn, isTrue);

      final semantics = tester.ensureSemantics();
      await tester.pumpAndSettle();
      await goBack(tester);
      expect(phone.screen.isHeldOn, isTrue);
      await goBack(tester);

      expect(phone.screen.isHeldOn, isFalse);
      semantics.dispose();
    });

    testWidgets('may sleep while another page covers the recipe', (
      tester,
    ) async {
      await openStew(tester);
      final navigator = Navigator.of(tester.element(find.byType(RecipeScreen)));

      unawaited(
        navigator.push(
          PageRouteBuilder<void>(
            pageBuilder: (context, _, _) => const SizedBox.expand(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(phone.screen.isHeldOn, isFalse);

      navigator.pop();
      await tester.pumpAndSettle();
      expect(phone.screen.isHeldOn, isTrue);
    });

    testWidgets('may sleep while the recipe is in a tab that is not shown', (
      tester,
    ) async {
      await openStew(tester);

      await tapSettled(tester, findTab('Plan'));
      expect(phone.screen.isHeldOn, isFalse);

      await tapSettled(tester, findTab('Recipes'));
      expect(phone.screen.isHeldOn, isTrue);
    });

    testWidgets('may sleep while the app is in the background', (tester) async {
      await openStew(tester);

      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      expect(phone.screen.isHeldOn, isFalse);

      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      expect(phone.screen.isHeldOn, isTrue);
    });
  });

  testWidgets('with the keyboard open on a small phone the buttons of the '
      'scaling sheets can be reached', (tester) async {
    final semantics = tester.ensureSemantics();
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildApp(phone));
    await tester.pumpAndSettle();
    await tapSettled(tester, findTab('Recipes'));
    await tapSettled(tester, find.text('Bean stew'));

    for (final (sheet, line, typed) in [
      ('From what you have', '2 cups beans', '4.3'),
      ('To your pan', null, '9x13'),
    ]) {
      // The controls are below the fold of a small phone.
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .jumpTo(200);
      await tester.pumpAndSettle();
      await chooseScale(tester, sheet);
      if (line != null) await tapText(tester, line);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.enterText(find.byType(EditableText).last, typed);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull, reason: sheet);
      for (final button in ['Scale exactly', RegExp('^Round to ')]) {
        final found = button is String
            ? find.text(button)
            : find.textContaining(button);
        await tester.ensureVisible(found);
        await tester.pumpAndSettle();
        expect(found.hitTestable(), findsOneWidget, reason: '$sheet $button');
        expect(
          tester.getBottomLeft(found).dy,
          lessThanOrEqualTo(568 - 300),
          reason: '$sheet $button',
        );
      }
      tester.view.resetViewInsets();
      await tapSettled(tester, find.bySemanticsLabel('Close'));
    }
    semantics.dispose();
  });
}
