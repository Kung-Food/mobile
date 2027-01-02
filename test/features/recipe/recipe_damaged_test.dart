import 'package:flutter_test/flutter_test.dart';

import '../../support/breakable_database_files.dart';
import '../../support/load_fonts.dart';
import '../../support/signed_in_app.dart';
import '../../support/test_phone.dart';
import '../../support/walk_app.dart';
import '../../support/walk_recipe.dart';

void main() {
  late TestPhone phone;
  late BreakableDatabaseFiles files;

  setUpAll(loadFonts);

  setUp(() async {
    files = BreakableDatabaseFiles();
    phone = TestPhone()..databaseFiles = files;
    await signInBefore(phone);
    phone.home.recipes['flat'] = [buildStew(), buildDough()];
  });

  Future<void> openStew(WidgetTester tester) async {
    await pumpPhone(tester, phone);
    await tapSettled(tester, findTab('Recipes'));
    await tapSettled(tester, find.text('Bean stew'));
  }

  /// Chooses 2×, leaves the page and opens it again.
  Future<void> checkScaleIsKept(WidgetTester tester) async {
    await tapSettled(tester, find.bySemanticsLabel('More ways to scale'));
    await tapSettled(tester, find.text('2×'));
    await tapSettled(tester, find.bySemanticsLabel('Back').last);
    await tapSettled(tester, find.text('Bean stew'));
    expect(find.text('4 cups'), findsOneWidget);
  }

  testWidgets('a database found damaged by a pull on a recipe is replaced, the '
      'recipe comes back and a scale is kept again', (tester) async {
    final semantics = tester.ensureSemantics();
    await openStew(tester);
    files.damageOpen();

    await pullRecipe(tester);

    expect(find.text('2 cups'), findsOneWidget);
    await checkScaleIsKept(tester);
    semantics.dispose();
  });

  testWidgets('"Try again" on a recipe that cannot be read replaces a damaged '
      'database', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpPhone(tester, phone);
    await tapSettled(tester, findTab('Recipes'));
    files.damageOpen(unread: 'recipe_choices');
    await tapSettled(tester, find.text('Bean stew'));
    expect(
      find.text('The recipes on this phone could not be read.'),
      findsOneWidget,
    );

    phone.home.requests.clear();

    await tapSettled(tester, find.text('Try again'));

    expect(find.text('2 cups'), findsOneWidget);
    expect([
      for (final request in phone.home.requests)
        if (request.path.contains('/photo/')) request.path,
    ], contains('/api/households/flat/recipes/stew/photo/1280.webp'));
    await checkScaleIsKept(tester);
    semantics.dispose();
  });
}
