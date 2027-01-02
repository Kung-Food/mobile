import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:kung_food/data/database/kitchen_databases.dart';
import 'package:kung_food/features/recipe/recipe_screen.dart';
import 'package:kung_food/ui/app_photo.dart';

import '../../support/breakable_database_files.dart';
import '../../support/fake_recipe.dart';
import '../../support/fake_server.dart';
import '../../support/load_fonts.dart';
import '../../support/open_recipe.dart';
import '../../support/signed_in_app.dart';
import '../../support/test_phone.dart';
import '../../support/walk_app.dart';
import '../../support/walk_recipe.dart';

const _unread = 'The recipes on this phone could not be read.';

void main() {
  late TestPhone phone;
  late BreakableDatabaseFiles files;

  setUpAll(loadFonts);

  setUp(() async {
    files = BreakableDatabaseFiles();
    phone = TestPhone()..databaseFiles = files;
    await signInBefore(phone);
    phone.home.recipes['flat'] = [buildStew(), buildDough()];
    phone.home.cookbooks['flat'] = [
      ('weeknights', 'Weeknights'),
      ('baking', 'Baking'),
    ];
  });

  testWidgets('a recipe gone with its database, with no signal, is not called '
      'deleted', (tester) async {
    await openRecipePage(tester, phone, 'Bean stew');
    final data = ProviderScope.containerOf(
      tester.element(find.byType(RecipeScreen)),
    );
    final list = await phone.readKitchens(data);
    final kitchen = list.open!;
    final databases = data.read(kitchenDatabasesProvider);
    phone.home.isUnreachable = true;

    await databases.replaceDatabase(
      kitchen.server,
      kitchen.accountId,
      await databases.openDatabase(kitchen.server, kitchen.accountId),
    );
    await tester.pumpAndSettle();

    expect(find.text('This recipe is not on the phone.'), findsOneWidget);
    expect(find.text('This recipe was deleted.'), findsNothing);
  });

  /// A recipe of 4 with a line of flour, and one that uses another recipe.
  FakeRecipe buildLinking(String id, String title, String other, int cups) =>
      FakeRecipe(
        id,
        title: title,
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
                FakeRecipe.buildLine('flour', {
                  'quantity': FakeRecipe.buildFraction(cups),
                  'unit': 'cup',
                }),
                FakeRecipe.buildLine('again', {
                  'subRecipe': {'id': other, 'title': other, 'scale': null},
                }),
              ],
            },
          ],
        },
      );

  for (final isReplaced in [false, true]) {
    testWidgets('a recipe reopens as its page was left, whatever was chosen on '
        'another${isReplaced ? ', after a replaced database' : ''}', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      phone.home.recipes['flat'] = [
        buildLinking('a', 'Apple', 'b', 2),
        buildLinking('b', 'Bread', 'a', 3),
      ];
      await openRecipePage(tester, phone, 'Apple');
      if (isReplaced) {
        files.damageOpen();
        await pullRecipe(tester);
      }
      await tapSettled(tester, find.text('Recipe: b'));
      await chooseRecipeUnits(tester, 'Metric');
      await leavePage(tester);

      await chooseRecipeScale(tester, '2×');
      await leavePage(tester);
      await tapSettled(tester, find.text('Apple'));

      expect(find.text('4 cups'), findsOneWidget);
      semantics.dispose();
    });
  }

  testWidgets('a recipe gone while another was not understood is not called '
      'deleted', (tester) async {
    await openRecipePage(tester, phone, 'Bean stew');

    phone.home.recipes['flat'] = [
      buildDough(),
      FakeRecipe('odd', detail: {'ingredientGroups': 'not understood'}),
    ];
    await pullRecipe(tester);

    expect(find.text('This recipe is not on the phone.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
  });

  testWidgets('a recipe gone with all the others is called deleted once the '
      'sync ends', (tester) async {
    await openRecipePage(tester, phone, 'Bean stew');

    // None of the kept ones is left, so the copy is whole only at the end.
    phone.home.recipes['flat'] = [FakeRecipe('new')];
    await pullRecipe(tester);

    expect(find.text('This recipe was deleted.'), findsOneWidget);
  });

  testWidgets('two pages of one recipe do not move each other, and the scale '
      'chosen last is kept', (tester) async {
    final semantics = tester.ensureSemantics();
    // A recipe that a line of it uses again.
    phone.home.recipes['flat'] = [
      FakeRecipe(
        'loop',
        title: 'Loop',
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
                FakeRecipe.buildLine('flour', {
                  'quantity': FakeRecipe.buildFraction(2),
                  'unit': 'cup',
                }),
                FakeRecipe.buildLine('again', {
                  'subRecipe': {'id': 'loop', 'title': 'Loop', 'scale': null},
                }),
              ],
            },
          ],
        },
      ),
    ];
    await openRecipePage(tester, phone, 'Loop');
    await tapSettled(tester, find.text('Recipe: Loop'));

    await chooseRecipeUnits(tester, 'Metric');
    await chooseRecipeUnits(tester, 'US');
    await chooseRecipeScale(tester, '3×');
    await chooseRecipeUnits(tester, 'Metric');
    expect(find.text('1.425 L'), findsOneWidget);
    await leavePage(tester);

    expect(find.text('2 cups'), findsOneWidget);
    await leavePage(tester);
    await tapSettled(tester, find.text('Loop'));
    expect(find.text('1.425 L'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the amounts of another scale are never shown before the kept '
      'one is read', (tester) async {
    final semantics = tester.ensureSemantics();
    await openRecipePage(tester, phone, 'Bean stew');
    await chooseRecipeScale(tester, '2×');
    await leavePage(tester);
    final hold = files.holdReads('recipe_choices');

    await tester.tap(find.text('Bean stew'));
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('2 cups'), findsNothing);
    }
    hold.complete();
    await tester.pumpAndSettle();

    expect(find.text('4 cups'), findsOneWidget);
    semantics.dispose();
  });

  for (final table in ['recipe_copies', 'recipe_choices']) {
    testWidgets('a page that cannot read $table says so', (tester) async {
      await pumpPhone(tester, phone);
      await tapSettled(tester, findTab('Recipes'));
      files.damageOpen(unread: table);

      await tapSettled(tester, find.text('Bean stew'));

      expect(find.text(_unread), findsOneWidget);
      expect(find.text('2 cups'), findsNothing);
      // Opening the recipe may report the same damage.
      tester.takeException();
    });
  }

  testWidgets('a typed number that cannot be kept is told', (tester) async {
    final semantics = tester.ensureSemantics();
    await openRecipePage(tester, phone, 'Bean stew');
    files.damageOpen();

    await tester.enterText(find.byType(EditableText), '8');
    await tester.pumpAndSettle();

    expect(find.text('That did not work. Try again.'), findsOneWidget);
    expect(tester.takeException(), isNotNull);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    semantics.dispose();
  });

  testWidgets('the large photo and the cookbooks follow when the recipe is '
      'written again', (tester) async {
    await openRecipePage(tester, phone, 'Bean stew');
    expect(find.text('In Weeknights and Baking'), findsOneWidget);

    phone.home.recipes['flat'] = [
      buildStew()
        ..cookbookIds = ['baking']
        ..photoVersion = 'v2',
      buildDough(),
    ];
    // The sync stops after the recipes, so that only their copies are new.
    phone.home.intercept = (request) =>
        request.path.endsWith('/cookbooks') ? http.Response('', 500) : null;
    await pullRecipe(tester);

    expect(find.text('In Baking'), findsOneWidget);
    expect(
      tester.widget<AppPhoto>(find.byType(AppPhoto).last).bytes,
      FakeServer.buildPhotoBytes('v2 1280.webp'),
    );
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
  });

  group('the screen', () {
    testWidgets('may sleep on a recipe that is not on the phone', (
      tester,
    ) async {
      phone.home.recipes['flat'] = [buildStew()];
      await openRecipePage(tester, phone, 'Bean stew');

      await tapSettled(tester, find.text('Recipe: Pizza dough, at ½×'));

      expect(phone.screen.isHeldOn, isFalse);
    });

    testWidgets('may sleep once the recipe is deleted', (tester) async {
      await openRecipePage(tester, phone, 'Bean stew');

      phone.home.recipes['flat'] = [];
      await pullRecipe(tester);

      expect(phone.screen.isHeldOn, isFalse);
    });

    testWidgets('may sleep on a recipe that cannot be read', (tester) async {
      await pumpPhone(tester, phone);
      await tapSettled(tester, findTab('Recipes'));
      for (final database in files.databases.values) {
        database.execute("UPDATE recipe_copies SET recipe = '{}'");
      }

      await tapSettled(tester, find.text('Bean stew'));

      expect(phone.screen.isHeldOn, isFalse);
    });

    testWidgets('stays on while the app is only inactive', (tester) async {
      await openRecipePage(tester, phone, 'Bean stew');

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();

      expect(phone.screen.isHeldOn, isTrue);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    });
  });
}
