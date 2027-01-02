import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/walk_accounts.dart';
import '../support/walk_app.dart';
import '../support/walk_recipes.dart';

// The app's fonts are not loaded here. The contrast is read from the pixels,
// and thin letters are paler on Linux; the test font draws solid blocks.
void main() {
  for (final brightness in Brightness.values) {
    testWidgets('the text of the shell and the gallery stands out in '
        '${brightness.name}', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      final semantics = tester.ensureSemantics();
      await startApp(tester, const Size(400, 800));

      await lookThroughApp(
        tester,
        () => expectLater(tester, meetsGuideline(textContrastGuideline)),
      );
      semantics.dispose();
    });

    testWidgets('the text of the screens of accounts and kitchens stands out '
        'in ${brightness.name}', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      final semantics = tester.ensureSemantics();

      await lookThroughAccounts(tester, const Size(400, 800), (where) async {
        await expectLater(
          tester,
          meetsGuideline(textContrastGuideline),
          reason: where,
        );
      });
      semantics.dispose();
    });

    testWidgets('the text of the recipes stands out in ${brightness.name}', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      final semantics = tester.ensureSemantics();

      await lookThroughRecipes(tester, const Size(400, 800), (where) async {
        await expectLater(
          tester,
          meetsGuideline(textContrastGuideline),
          reason: where,
        );
      });
      semantics.dispose();
    });
  }
}
