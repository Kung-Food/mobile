import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_photo.dart';
import 'package:kung_food/ui/app_stepper.dart';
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

  for (final (amount, unit, value) in [
    (FakeRecipe.buildFraction(4), null, '4'),
    (FakeRecipe.buildFraction(120), null, '120'),
    (FakeRecipe.buildFraction(8, 3), null, '2.667'),
    (FakeRecipe.buildFraction(3), 'flatbreads', '3'),
  ]) {
    testWidgets('the stepper shows $value whole and says '
        '${unit ?? 'servings'} on every width and text size', (tester) async {
      final semantics = tester.ensureSemantics();
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      phone.home.recipes['flat'] = [
        buildDough()
          ..detail['yield'] = {
            'amount': amount,
            'amountTo': null,
            'unit': unit,
          },
      ];
      final name = unit ?? 'servings';
      await openOnScreen(tester, const Size(430, 900), 'Pizza dough');
      final stepper = find.byType(AppStepper);
      expect(
        tester.getSemantics(find.byType(EditableText)).label,
        '${name[0].toUpperCase()}${name.substring(1)}',
      );

      for (final units in ['US', 'Metric', 'Grams', 'Ounces']) {
        tester.platformDispatcher.textScaleFactorTestValue = 1;
        tester.view.physicalSize = const Size(430, 900);
        await tester.pumpAndSettle();
        await chooseRecipeUnits(tester, units);
        for (final width in [320.0, 360.0, 392.0, 430.0]) {
          for (final textScale in [1.0, 1.2, 1.3, 2.0]) {
            final at = '$units, $width wide, text at $textScale';
            tester.view.physicalSize = Size(width, 900);
            tester.platformDispatcher.textScaleFactorTestValue = textScale;
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: at);

            final number = tester.renderObject<RenderEditable>(
              find.byElementPredicate(
                (element) => element.renderObject is RenderEditable,
              ),
            );
            expect(
              number.size.width,
              greaterThanOrEqualTo(
                number.getMaxIntrinsicWidth(double.infinity) - 3,
              ),
              reason: at,
            );

            final said = find.descendant(
              of: stepper,
              matching: find.text(name),
            );
            expect(said, findsOneWidget, reason: at);
            final words = tester.renderObject<RenderParagraph>(
              find.descendant(of: said, matching: find.byType(RichText)),
            );
            expect(words.didExceedMaxLines, isFalse, reason: at);

            final fewer = tester.getRect(
              find.bySemanticsLabel(RegExp('^Fewer ')),
            );
            final button = tester.getRect(
              find.bySemanticsLabel('Units, $units'),
            );
            // Beside the box they are level with it, and else under it.
            if (button.top < fewer.bottom) {
              final more = tester.getRect(
                find.bySemanticsLabel(RegExp('^More $name')),
              );
              expect(button.center.dy, fewer.center.dy, reason: at);
              expect(button.left - more.right, closeTo(9, 0.5), reason: at);
            }
          }
        }
      }
      semantics.dispose();
    });
  }

  testWidgets('the back button is dark with a light arrow in the dark', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await openRecipePage(tester, phone, 'Bean stew');

    final arrow = tester.widget<Icon>(find.byIcon(AppIcon.back.data));
    final ground = tester.widget<DecoratedBox>(
      find
          .ancestor(
            of: find.byIcon(AppIcon.back.data),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );

    expect(arrow.color!.computeLuminance(), greaterThan(0.5));
    expect(
      (ground.decoration as ShapeDecoration).color!.computeLuminance(),
      lessThan(0.2),
    );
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
