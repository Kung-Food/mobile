import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:kung_food/data/database/kitchen_databases.dart';
import 'package:kung_food/data/recipes/recipe_syncer.dart';
import 'package:kung_food/ui/app_avatar_button.dart';
import 'package:kung_food/ui/app_chip.dart';
import 'package:kung_food/ui/cover/app_cover.dart';

import '../../support/fake_recipe.dart';
import '../../support/signed_in_app.dart';
import '../../support/test_phone.dart';
import '../../support/walk_app.dart';

void main() {
  late TestPhone phone;

  setUp(() async {
    phone = await createSignedInPhone();
    phone.clock.time = DateTime(2026, 3, 10, 12);
  });

  const copies = '/api/households/flat/recipes/copies';
  const stamps = '/api/households/flat/recipes/stamps';

  void keepOnServer(List<FakeRecipe> recipes) =>
      phone.home.recipes['flat'] = recipes;

  Future<void> openRecipes(WidgetTester tester) async {
    await pumpPhone(tester, phone);
    await tapSettled(tester, findTab('Recipes'));
  }

  Finder findLabel(String label) => find.bySemanticsLabel(label);

  Future<void> typeSearch(WidgetTester tester, String words) async {
    await tester.enterText(find.byType(EditableText), words);
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
  }

  /// Reads the names of [titles] that are on the screen, from the top.
  List<String> readShown(WidgetTester tester, List<String> titles) =>
      [
        for (final title in titles)
          if (find.text(title).evaluate().isNotEmpty) title,
      ]..sort(
        (a, b) => tester
            .getTopLeft(find.text(a))
            .dy
            .compareTo(tester.getTopLeft(find.text(b)).dy),
      );

  Future<void> pullList(WidgetTester tester) async {
    await tester.fling(find.text('Recipes').first, const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
  }

  List<FakeRecipe> buildThree() => [
    FakeRecipe(
      'a',
      title: 'Bean stew',
      totalMinutes: 90,
      tags: ['Vegetarian'],
      verdicts: [('Robin', 'Loved'), ('Sam', 'Refused')],
      cookbookIds: ['weeknights'],
    ),
    FakeRecipe(
      'b',
      title: 'Apple cake',
      totalMinutes: 25,
      lastCookedOn: '2026-03-09',
      tags: ['Baking'],
      ingredients: ['3 apples', '200 g flour'],
    ),
    FakeRecipe('c', title: 'Onion soup', ingredients: ['1 kg onions']),
  ];

  const names = ['Apple cake', 'Bean stew', 'Onion soup'];

  testWidgets('each recipe has its name, its time, when it was cooked and '
      'what each person thought', (tester) async {
    final semantics = tester.ensureSemantics();
    keepOnServer(buildThree());

    await openRecipes(tester);

    expect(readShown(tester, names), names);
    expect(find.text('25 min · cooked yesterday'), findsOneWidget);
    expect(find.text('1 hr 30 min · never cooked'), findsOneWidget);
    final row = tester.getSemantics(find.text('Bean stew'));
    expect(row.label, contains('Robin loved it'));
    expect(row.label, contains('Sam refused it'));
    expect(row.flagsCollection.isButton, isTrue);
    semantics.dispose();
  });

  testWidgets('a recipe has its drawn cover until its photo is on the phone', (
    tester,
  ) async {
    keepOnServer([FakeRecipe('a', title: 'Bean stew', photoVersion: 'v1')]);
    final hold = Completer<void>();
    phone.home.holds['/api/households/flat/recipes/a/photo/320.webp'] = hold;

    await openRecipes(tester);

    expect(find.byType(AppCover), findsOneWidget);
    expect(find.byType(Image), findsNothing);

    hold.complete();
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('a pull fetches what changed', (tester) async {
    keepOnServer(buildThree());
    await openRecipes(tester);
    keepOnServer([FakeRecipe('d', title: 'Dumplings')]);

    await pullList(tester);

    expect(find.text('Dumplings'), findsOneWidget);
    expect(find.text('Bean stew'), findsNothing);
  });

  testWidgets('a pull that cannot reach the server says so, and the list '
      'stays', (tester) async {
    keepOnServer(buildThree());
    await openRecipes(tester);
    phone.home.isUnreachable = true;

    await pullList(tester);

    expect(find.text('Could not reach home.example.com.'), findsOneWidget);
    expect(readShown(tester, names), names);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
  });

  testWidgets('with nothing copied and no connection the page says why, and '
      'tries again', (tester) async {
    keepOnServer(buildThree());
    phone.home.isUnreachable = true;
    await openRecipes(tester);

    const why =
        'Could not reach home.example.com. '
        'Your recipes come when there is a connection.';
    expect(find.text(why), findsOneWidget);

    phone.home.isUnreachable = false;
    await tapSettled(tester, find.text('Try again'));

    expect(find.text(why), findsNothing);
    expect(readShown(tester, names), names);
  });

  testWidgets('a server that does not give the recipes is said so', (
    tester,
  ) async {
    keepOnServer(buildThree());
    phone.home.intercept = (request) =>
        request.path == stamps ? http.Response('No', 500) : null;

    await openRecipes(tester);

    expect(
      find.text('home.example.com did not give your recipes.'),
      findsOneWidget,
    );
  });

  testWidgets('a household with no recipes says so', (tester) async {
    await openRecipes(tester);

    expect(find.text('No recipes yet.'), findsOneWidget);
    expect(find.text('Add the first one on home.example.com.'), findsOneWidget);
  });

  testWidgets('while the first copy runs the page says how far it is', (
    tester,
  ) async {
    keepOnServer([for (var at = 0; at < 60; at++) FakeRecipe('$at')]);
    final first = Completer<void>();
    final second = Completer<void>();
    phone.home.holds[copies] = first;

    await openRecipes(tester);

    expect(find.text('Getting your recipes: 0 of 60.'), findsOneWidget);

    phone.home.holds[copies] = second;
    first.complete();
    await tester.pumpAndSettle();

    expect(find.text('Getting your recipes: 25 of 60.'), findsOneWidget);
    expect(find.text('Recipe 0'), findsOneWidget);

    second.complete();
    await tester.pumpAndSettle();

    expect(find.textContaining('Getting your recipes'), findsNothing);
  });

  testWidgets('a search answers a moment after the last key, and a row found '
      'by another part says which', (tester) async {
    keepOnServer(buildThree());
    await openRecipes(tester);

    await tester.enterText(find.byType(EditableText), 'apple');
    await tester.pump(const Duration(milliseconds: 249));
    expect(readShown(tester, names), names);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();

    expect(readShown(tester, names), ['Apple cake']);
    expect(find.text('1 recipe matches "apple".'), findsOneWidget);
    expect(find.textContaining('Ingredient:'), findsNothing);

    await typeSearch(tester, 'flour');

    expect(find.text('Ingredient: 200 g flour'), findsOneWidget);

    await tapSettled(tester, find.byTooltip('Clear the search'));

    expect(readShown(tester, names), names);
    expect(find.textContaining('flour'), findsNothing);
  });

  testWidgets('the phone\'s search key answers at once', (tester) async {
    keepOnServer(buildThree());
    await openRecipes(tester);

    await tester.enterText(find.byType(EditableText), 'onion');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(readShown(tester, names), ['Onion soup']);
  });

  testWidgets('with no match the page says so, and Clear ends the search and '
      'the filters', (tester) async {
    final semantics = tester.ensureSemantics();
    keepOnServer(buildThree());
    await openRecipes(tester);
    await tapSettled(tester, findLabel('Filters'));
    await tapSettled(tester, find.text('Never cooked').last);
    await tapSettled(tester, find.text('Show 2 recipes'));

    await typeSearch(tester, 'apple');

    expect(
      find.text('No recipes match "apple" with these filters.'),
      findsOneWidget,
    );
    await tapSettled(tester, find.text('Clear'));

    expect(readShown(tester, names), names);
    expect(find.text('apple'), findsNothing);
    expect(findLabel('Filters'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the list and the counts follow each filter, which a chip takes '
      'away, and Clear all ends them', (tester) async {
    final semantics = tester.ensureSemantics();
    keepOnServer(buildThree());
    phone.home.cookbooks['flat'] = [('weeknights', 'Weeknights')];
    await openRecipes(tester);

    await tapSettled(tester, findLabel('Filters'));
    expect(findLabel('Weeknights (1)'), findsOneWidget);
    expect(findLabel('Baking (1)'), findsOneWidget);

    await tapSettled(tester, findLabel('Robin'));

    expect(find.text('Show 1 recipe'), findsOneWidget);
    expect(find.text('1 of 3 recipes.'), findsOneWidget);
    expect(findLabel('Baking (0)'), findsOneWidget);
    expect(
      tester.getSemantics(findLabel('Baking (0)')).flagsCollection.isEnabled,
      Tristate.isFalse,
    );

    await tapSettled(tester, findLabel('Vegetarian (1)'));
    await tapSettled(tester, find.text('Show 1 recipe'));

    expect(findLabel('Filters, 2 on'), findsOneWidget);
    expect(readShown(tester, names), ['Bean stew']);

    await tapSettled(tester, findLabel('Remove Liked by Robin'));

    expect(findLabel('Filters, 1 on'), findsOneWidget);
    expect(findLabel('Remove Vegetarian'), findsOneWidget);

    await tapSettled(tester, findLabel('Filters, 1 on'));
    await tapSettled(tester, find.text('Clear all'));
    await tapSettled(tester, find.text('Show 3 recipes'));

    expect(readShown(tester, names), names);
    expect(findLabel('Remove Vegetarian'), findsNothing);
    semantics.dispose();
  });

  testWidgets('the time and the cookbook narrow the list too', (tester) async {
    final semantics = tester.ensureSemantics();
    keepOnServer(buildThree());
    phone.home.cookbooks['flat'] = [('weeknights', 'Weeknights')];
    await openRecipes(tester);

    await tapSettled(tester, findLabel('Filters'));
    await tapSettled(tester, findLabel('30 min'));

    expect(find.text('Show 1 recipe'), findsOneWidget);

    await tapSettled(tester, findLabel('Any time'));
    await tapSettled(tester, findLabel('Weeknights (1)'));
    await tapSettled(tester, find.text('Show 1 recipe'));

    expect(readShown(tester, names), ['Bean stew']);
    expect(findLabel('Remove Weeknights'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a chosen order sorts the list, is said, and is still there when '
      'the app is opened again', (tester) async {
    final semantics = tester.ensureSemantics();
    keepOnServer(buildThree());
    await openRecipes(tester);

    await tapSettled(tester, findLabel('Sort, Name A–Z'));
    expect(find.text('Best match'), findsNothing);
    await tapSettled(tester, find.text('Quickest'));

    expect(readShown(tester, names), ['Apple cake', 'Bean stew', 'Onion soup']);
    expect(findLabel('Remove Quickest'), findsOneWidget);

    await tapSettled(tester, findLabel('Sort, Quickest'));
    await tapSettled(tester, find.text('Name Z–A'));
    await tester.pumpWidget(const SizedBox());
    await openRecipes(tester);

    expect(readShown(tester, names), ['Onion soup', 'Bean stew', 'Apple cake']);

    await tapSettled(tester, findLabel('Remove Name Z–A'));

    expect(readShown(tester, names), names);
    semantics.dispose();
  });

  testWidgets('a search is sorted by its best match until another order is '
      'picked, and a cleared one goes back', (tester) async {
    final semantics = tester.ensureSemantics();
    keepOnServer([
      FakeRecipe('a', title: 'Apple tart', totalMinutes: 60),
      FakeRecipe(
        'b',
        title: 'Cole slaw',
        ingredients: ['1 apple'],
        totalMinutes: 10,
      ),
    ]);
    const found = ['Apple tart', 'Cole slaw'];
    await openRecipes(tester);
    await tapSettled(tester, findLabel('Sort, Name A–Z'));
    await tapSettled(tester, find.text('Name Z–A'));

    await typeSearch(tester, 'apple');

    expect(readShown(tester, found), ['Apple tart', 'Cole slaw']);

    await tapSettled(tester, findLabel('Sort, Best match'));
    await tapSettled(tester, find.text('Quickest'));

    expect(readShown(tester, found), ['Cole slaw', 'Apple tart']);

    await tapSettled(tester, findLabel('Remove Quickest'));

    expect(findLabel('Sort, Best match'), findsOneWidget);
    expect(readShown(tester, found), ['Apple tart', 'Cole slaw']);

    await tapSettled(tester, findLabel('Sort, Best match'));
    await tapSettled(tester, find.text('Newest added'));
    await tapSettled(tester, find.byTooltip('Clear the search'));

    expect(findLabel('Sort, Newest added'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the search and the filters are gone after a switch, and '
      'nothing of the last kitchen shows', (tester) async {
    final semantics = tester.ensureSemantics();
    phone.home.households = {
      'flat': ('Flat', false),
      'cabin': ('Cabin', false),
    };
    keepOnServer(buildThree());
    phone.home.recipes['cabin'] = [FakeRecipe('d', title: 'Dumplings')];
    await openRecipes(tester);
    await tapSettled(tester, findLabel('Filters'));
    await tapSettled(tester, find.text('Never cooked').last);
    await tapSettled(tester, find.text('Show 2 recipes'));
    await typeSearch(tester, 'onion');

    Future<void> switchTo(String household) async {
      await tapSettled(tester, findTab('Tonight'));
      await tapSettled(tester, find.byType(AppAvatarButton));
      await tapSettled(tester, find.text(household));
      await tapSettled(tester, findTab('Recipes'));
    }

    await switchTo('Cabin');

    expect(find.text('Dumplings'), findsOneWidget);
    expect(find.text('Onion soup'), findsNothing);
    expect(find.text('onion'), findsNothing);
    expect(findLabel('Filters'), findsOneWidget);

    await switchTo('Flat');

    expect(readShown(tester, names), names);
    expect(find.text('onion'), findsNothing);
    semantics.dispose();
  });

  testWidgets('a tap opens a page for the recipe, which is not built yet', (
    tester,
  ) async {
    keepOnServer(buildThree());
    await openRecipes(tester);

    await tapSettled(tester, find.text('Bean stew'));

    expect(find.text('This screen is not built yet.'), findsOneWidget);
    expect(find.text('Bean stew'), findsOneWidget);
    expect(find.text('Apple cake'), findsNothing);
  });

  testWidgets('with very large text the picture is above the name', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    keepOnServer([FakeRecipe('a', title: 'Bean stew')]);

    await openRecipes(tester);

    expect(
      tester.getBottomLeft(find.byType(AppCover)).dy,
      lessThan(tester.getTopLeft(find.text('Bean stew')).dy),
    );
  });

  testWidgets('recipes that cannot be read are said so, and Try again reads '
      'them', (tester) async {
    // The app reports what it cannot open, which is no failure of the test.
    final report = FlutterError.onError;
    FlutterError.onError = (_) {};
    const why = 'The recipes on this phone could not be read.';
    try {
      keepOnServer(buildThree());
      phone.databases.openFailure = const FileSystemException('Held.');

      await openRecipes(tester);

      expect(find.text(why), findsOneWidget);
      expect(find.textContaining('Getting'), findsNothing);

      phone.databases.openFailure = null;
      await tapSettled(tester, find.text('Try again'));
    } finally {
      FlutterError.onError = report;
    }

    expect(find.text(why), findsNothing);
    expect(readShown(tester, names), names);
  });

  testWidgets('a phone that cannot keep what came is said so, on the page and '
      'after a pull', (tester) async {
    keepOnServer(buildThree());
    phone.home.isUnreachable = true;
    await openRecipes(tester);
    phone.home.isUnreachable = false;
    for (final database in phone.databases.databases.values) {
      database.execute(
        'CREATE TRIGGER full BEFORE INSERT ON recipe_copies '
        "BEGIN SELECT RAISE(ABORT, 'database or disk is full'); END",
      );
    }
    const why = 'Could not keep your recipes on this phone. It may be full.';

    await tapSettled(tester, find.text('Try again'));

    expect(find.text(why), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    await pullList(tester);

    expect(find.text(why), findsNWidgets(2));
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
  });

  testWidgets('a chosen person or cookbook that is gone narrows nothing until '
      'they are back', (tester) async {
    final semantics = tester.ensureSemantics();
    keepOnServer(buildThree());
    phone.home.cookbooks['flat'] = [('weeknights', 'Weeknights')];
    await openRecipes(tester);
    await tapSettled(tester, findLabel('Filters'));
    await tapSettled(tester, findLabel('Robin'));
    await tapSettled(tester, findLabel('Weeknights (1)'));
    await tester.ensureVisible(findLabel('Vegetarian (1)'));
    await tapSettled(tester, findLabel('Vegetarian (1)'));
    await tapSettled(tester, find.text('Show 1 recipe'));

    keepOnServer([
      FakeRecipe('c', title: 'Onion soup', tags: ['Vegetarian']),
    ]);
    phone.home.cookbooks['flat'] = [];
    await pullList(tester);

    expect(find.text('Onion soup'), findsOneWidget);
    expect(findLabel('Filters, 1 on'), findsOneWidget);
    expect(find.textContaining('Liked by'), findsNothing);
    expect(find.text('Cookbook'), findsNothing);
    // The chip of the tag, and not the tag on a row.
    await tapSettled(tester, find.widgetWithText(AppChip, 'Vegetarian'));
    expect(findLabel('Filters'), findsOneWidget);

    keepOnServer(buildThree());
    phone.home.cookbooks['flat'] = [('weeknights', 'Weeknights')];
    await pullList(tester);

    expect(findLabel('Filters, 2 on'), findsOneWidget);
    expect(readShown(tester, names), ['Bean stew']);
    semantics.dispose();
  });

  testWidgets('a pull that is refused lets a kitchen the person has left go', (
    tester,
  ) async {
    keepOnServer(buildThree());
    await openRecipes(tester);
    phone.home.households = {'cabin': ('Cabin', false)};
    final before = phone.home.listRequests('/api/households').length;

    await pullList(tester);

    expect(phone.home.listRequests('/api/households'), hasLength(before + 1));
    expect(find.text('Bean stew'), findsNothing);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
  });

  testWidgets('no 11th tag can be chosen', (tester) async {
    final semantics = tester.ensureSemantics();
    final tags = [for (var at = 10; at < 21; at++) 'tag$at'];
    keepOnServer([FakeRecipe('a', title: 'Bean stew', tags: tags)]);
    await openRecipes(tester);
    await tapSettled(tester, findLabel('Filters'));

    for (final tag in tags.take(10)) {
      await tester.ensureVisible(findLabel('$tag (1)'));
      await tapSettled(tester, findLabel('$tag (1)'));
    }
    await tester.ensureVisible(findLabel('tag20 (1)'));

    expect(
      tester.getSemantics(findLabel('tag20 (1)')).flagsCollection.isEnabled,
      Tristate.isFalse,
    );
    semantics.dispose();
  });

  testWidgets('a search takes at most 200 characters', (tester) async {
    await openRecipes(tester);

    await typeSearch(tester, 'a' * 250);

    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      hasLength(200),
    );
  });

  /// Syncs before the app is pumped, as on a phone used before.
  Future<void> syncBefore() async {
    final data = phone.startData();
    final kitchen = (await phone.readKitchens(data)).open!;
    await data.read(recipeSyncerProvider).syncKitchen(kitchen);
    await (await data
            .read(kitchenDatabasesProvider)
            .openDatabase(kitchen.server, kitchen.accountId))
        .close();
    data.dispose();
  }

  testWidgets(
    'kept recipes that this app cannot read are not said to be none',
    (tester) async {
      keepOnServer(buildThree());
      await syncBefore();
      // As one kept for a level before, without a field that is now required.
      for (final database in phone.databases.databases.values) {
        database.execute("UPDATE recipe_copies SET listing = '{}'");
        database.execute('UPDATE recipe_syncs SET app_level = app_level - 1');
      }
      phone.home.isUnreachable = true;

      await openRecipes(tester);

      expect(find.text('No recipes yet.'), findsNothing);
      expect(find.textContaining('Could not reach'), findsOneWidget);

      phone.home.isUnreachable = false;
      final hold = Completer<void>();
      phone.home.holds[copies] = hold;
      await tapSettled(tester, find.text('Try again'));

      expect(find.text('Getting your recipes: 0 of 3.'), findsOneWidget);

      hold.complete();
      await tester.pumpAndSettle();

      expect(readShown(tester, names), names);
    },
  );

  testWidgets('how many recipes could not be read is said under the controls', (
    tester,
  ) async {
    keepOnServer(buildThree());
    phone.home.intercept = (request) =>
        request.url.queryParametersAll['id']?.contains('a') ?? false
        ? http.Response('[{"nothing": true}]', 200)
        : null;

    await openRecipes(tester);

    expect(find.text('1 recipe could not be read.'), findsOneWidget);
    expect(find.text('Apple cake'), findsOneWidget);

    phone.home.intercept = null;
    await pullList(tester);

    expect(find.textContaining('could not be read'), findsNothing);
  });

  testWidgets('a pull fetches the photos too, without waiting for them', (
    tester,
  ) async {
    await openRecipes(tester);
    keepOnServer([FakeRecipe('a', title: 'Bean stew', photoVersion: 'v1')]);
    final hold = Completer<void>();
    phone.home.holds['/api/households/flat/recipes/a/photo/320.webp'] = hold;

    await pullList(tester);

    expect(find.text('Bean stew'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    hold.complete();
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('photos that cannot be kept are reported, and the page says '
      'nothing of them', (tester) async {
    final reported = <FlutterErrorDetails>[];
    final report = FlutterError.onError;
    FlutterError.onError = reported.add;
    try {
      await openRecipes(tester);
      for (final database in phone.databases.databases.values) {
        database.execute(
          'CREATE TRIGGER full BEFORE INSERT ON recipe_photos '
          "BEGIN SELECT RAISE(ABORT, 'database or disk is full'); END",
        );
      }
      keepOnServer([FakeRecipe('a', title: 'Bean stew', photoVersion: 'v1')]);

      await pullList(tester);
    } finally {
      FlutterError.onError = report;
    }

    expect(
      [for (final details in reported) '${details.context}'],
      ['while fetching the photos'],
    );
    expect(find.text('Bean stew'), findsOneWidget);
    expect(find.textContaining('Could not'), findsNothing);
  });
  testWidgets('a kitchen that had none and cannot get its first says so, and '
      'not that there are none', (tester) async {
    await openRecipes(tester);
    keepOnServer([for (var at = 0; at < 5; at++) FakeRecipe('$at')]);
    phone.home.intercept = (request) => request.path == copies
        ? throw http.ClientException('No connection.')
        : null;
    const notice = 'Your recipes come when there is a connection.';

    await pullList(tester);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();

    expect(find.textContaining(notice), findsOneWidget);
    expect(find.text('No recipes yet.'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await openRecipes(tester);

    expect(find.textContaining(notice), findsOneWidget);
    expect(find.text('No recipes yet.'), findsNothing);
  });

  testWidgets('Try again replaces a database that a sync does not mend', (
    tester,
  ) async {
    // The app reports what it cannot read, which is no failure of the test.
    final report = FlutterError.onError;
    FlutterError.onError = (_) {};
    const why = 'The recipes on this phone could not be read.';
    try {
      keepOnServer(buildThree());
      await syncBefore();
      // A table no sync reads is gone, and the file is not sound.
      for (final database in phone.databases.databases.values) {
        database
          ..execute('DROP TABLE list_choices')
          ..execute('CREATE TABLE unsound (x INTEGER CHECK (x > 0))')
          ..execute('PRAGMA ignore_check_constraints = ON')
          ..execute('INSERT INTO unsound VALUES (-1)')
          ..execute('PRAGMA ignore_check_constraints = OFF');
      }
      await openRecipes(tester);
      expect(find.text(why), findsOneWidget);

      await tapSettled(tester, find.text('Try again'));
    } finally {
      FlutterError.onError = report;
    }

    expect(find.text(why), findsNothing);
    expect(readShown(tester, names), names);
  });
}
