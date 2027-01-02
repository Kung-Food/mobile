import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_photo.dart';
import 'package:kung_food/ui/app_tabs.dart';

import '../../support/fake_recipe.dart';
import '../../support/fake_server.dart';
import '../../support/load_fonts.dart';
import '../../support/open_recipe.dart';
import '../../support/signed_in_app.dart';
import '../../support/test_phone.dart';
import '../../support/walk_app.dart';
import '../../support/walk_recipe.dart';

const _largePhoto = '/api/households/flat/recipes/stew/photo/1280.webp';

void main() {
  late TestPhone phone;

  setUpAll(loadFonts);

  setUp(() async {
    phone = await createSignedInPhone();
    phone.home.recipes['flat'] = [buildStew(), buildDough()];
  });

  /// Starts the app on a screen of this size and opens a recipe.
  Future<void> openOnScreen(
    WidgetTester tester,
    Size screen, [
    String title = 'Bean stew',
  ]) async {
    await startApp(tester, screen, phone: phone);
    await tapSettled(tester, findTab('Recipes'));
    await tapSettled(tester, find.text(title));
  }

  for (final width in [392.0, 360.0]) {
    testWidgets('on a screen $width wide the stepper, the units and "…" are '
        'one row', (tester) async {
      final semantics = tester.ensureSemantics();
      phone.home.recipes['flat'] = [
        buildDough()
          ..detail['yield'] = {
            'amount': FakeRecipe.buildFraction(2),
            'amountTo': null,
            'unit': 'flatbreads',
          },
      ];
      await openOnScreen(tester, Size(width, 800), 'Pizza dough');
      await chooseRecipeUnits(tester, 'Grams');

      final row = tester
          .getCenter(find.bySemanticsLabel('Fewer flatbreads'))
          .dy;
      for (final control in ['Units, Grams', 'More ways to scale']) {
        expect(
          tester.getCenter(find.bySemanticsLabel(control)).dy,
          row,
          reason: control,
        );
      }
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  }

  testWidgets('the stepper says its unit whole, or not at all', (tester) async {
    await openOnScreen(tester, const Size(392, 800));
    await chooseRecipeUnits(tester, 'Grams');
    final unit = find.text('servings');
    expect(unit, findsOneWidget);
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: unit, matching: find.byType(RichText)),
    );
    expect(
      paragraph.size.width,
      greaterThanOrEqualTo(paragraph.getMaxIntrinsicWidth(double.infinity)),
    );

    tester.view.physicalSize = const Size(320, 800);
    await tester.pumpAndSettle();
    expect(unit, findsNothing);
  });

  testWidgets('the back button is dark with a light arrow in the dark', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await openRecipePage(tester, phone, 'Bean stew');

    final arrow = tester.widget<Icon>(find.byIcon(AppIcon.back.data));

    expect(arrow.color!.computeLuminance(), greaterThan(0.5));
  });

  testWidgets('a source is one line with its address as the link, without '
      '"www."', (tester) async {
    phone.home.recipes['flat'] = [
      FakeRecipe(
        'soup',
        title: 'Soup',
        detail: {
          'provenance': {
            'sourceUrl': 'https://www.example.com/soup',
            'importId': null,
            'method': 'JsonLd',
            'importedAt': '2026-01-01T00:00:00Z',
            'parserVersion': 1,
            'kind': 'Url',
          },
        },
      ),
    ];
    await openRecipePage(tester, phone, 'Soup');

    expect(
      tester.getCenter(find.text('example.com')).dy,
      closeTo(tester.getCenter(find.text('Imported from')).dy, 1),
    );
  });

  testWidgets('the large photo takes the place of the small one', (
    tester,
  ) async {
    final hold = phone.home.holds[_largePhoto] = Completer<void>();
    await openRecipePage(tester, phone, 'Bean stew');
    List<int>? readShown() =>
        tester.widget<AppPhoto>(find.byType(AppPhoto).last).bytes;

    expect(readShown(), FakeServer.buildPhotoBytes('v1 320.webp'));
    hold.complete();
    await tester.pumpAndSettle();

    expect(readShown(), FakeServer.buildPhotoBytes('v1 1280.webp'));
  });

  for (final (screen, keyboard, textScale) in [
    (const Size(568, 320), 240.0, 1.0),
    (const Size(640, 360), 0.0, 3.1),
    (const Size(640, 360), 240.0, 3.1),
  ]) {
    testWidgets('on $screen with a keyboard of $keyboard and text of '
        '$textScale the page lays out, and the tabs scroll with it', (
      tester,
    ) async {
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      // Opened upright at the usual size, and then turned.
      await openOnScreen(tester, const Size(400, 800));
      tester.view.physicalSize = screen;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final page = tester.state<ScrollableState>(find.byType(Scrollable).first);
      page.position.jumpTo(page.position.maxScrollExtent);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(AppTabs).hitTestable(), findsNothing);
    });
  }
}
