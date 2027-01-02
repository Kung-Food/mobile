import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/load_fonts.dart';
import '../support/walk_accounts.dart';
import '../support/walk_app.dart';
import '../support/walk_recipe.dart';
import '../support/walk_recipes.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('with the largest text on a small phone nothing overflows in the '
      'tabs, the gallery, its sheet or a toast', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 3.1;
    await startApp(tester, const Size(320, 568));
    for (final tab in tabs.reversed) {
      await tapSettled(tester, findTab(tab));
      expect(tester.takeException(), isNull, reason: tab);
    }

    await tapSettled(tester, find.text('Gallery'));
    await lookDownPage(tester, () async {
      expect(tester.takeException(), isNull);
    });

    await tapSettled(tester, find.text('Open a long sheet'));
    expect(tester.takeException(), isNull);
    await tapSettled(tester, find.text('Done'));

    await tapSettled(tester, find.text('Offer undo'));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Undo'));
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
  });

  testWidgets('what can be tapped in the shell and the gallery is large enough '
      'and has a name', (tester) async {
    final semantics = tester.ensureSemantics();
    await startApp(tester, const Size(400, 800));

    await lookThroughApp(tester, () async {
      for (final guideline in [
        androidTapTargetGuideline,
        iOSTapTargetGuideline,
        labeledTapTargetGuideline,
      ]) {
        await expectLater(tester, meetsGuideline(guideline));
      }
    });
    semantics.dispose();
  });

  testWidgets('with the largest text on a small phone nothing overflows in the '
      'screens of accounts and kitchens', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 3.1;

    await lookThroughAccounts(tester, const Size(320, 568), (where) async {
      expect(tester.takeException(), isNull, reason: where);
    });
  });

  testWidgets('what can be tapped in the screens of accounts and kitchens is '
      'large enough and has a name', (tester) async {
    final semantics = tester.ensureSemantics();

    await lookThroughAccounts(tester, const Size(400, 800), (where) async {
      for (final guideline in [
        androidTapTargetGuideline,
        iOSTapTargetGuideline,
        labeledTapTargetGuideline,
      ]) {
        await expectLater(tester, meetsGuideline(guideline), reason: where);
      }
    });
    semantics.dispose();
  });

  testWidgets('with the largest text on a small phone nothing overflows in the '
      'recipes', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 3.1;

    await lookThroughRecipes(tester, const Size(320, 568), (where) async {
      expect(tester.takeException(), isNull, reason: where);
    });
  });

  testWidgets('what can be tapped in the recipes is large enough and has a '
      'name', (tester) async {
    final semantics = tester.ensureSemantics();

    await lookThroughRecipes(tester, const Size(400, 800), (where) async {
      for (final guideline in [
        androidTapTargetGuideline,
        iOSTapTargetGuideline,
        labeledTapTargetGuideline,
      ]) {
        await expectLater(tester, meetsGuideline(guideline), reason: where);
      }
    });
    semantics.dispose();
  });

  testWidgets('with the largest text on a small phone nothing overflows in a '
      'recipe', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 3.1;

    await lookThroughRecipe(tester, const Size(320, 568), (where) async {
      expect(tester.takeException(), isNull, reason: where);
    });
  });

  testWidgets('what can be tapped in a recipe is large enough and has a name', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await lookThroughRecipe(tester, const Size(400, 800), (where) async {
      for (final guideline in [
        androidTapTargetGuideline,
        iOSTapTargetGuideline,
        labeledTapTargetGuideline,
      ]) {
        await expectLater(tester, meetsGuideline(guideline), reason: where);
      }
    });
    semantics.dispose();
  });
}
