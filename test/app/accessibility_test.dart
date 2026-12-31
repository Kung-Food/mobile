import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/app/app.dart';
import 'package:kung_food/ui/app_tab_bar.dart';

import '../support/load_fonts.dart';

void main() {
  setUpAll(loadFonts);

  Future<void> startApp(WidgetTester tester, Size screen) async {
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(const KungFoodApp());
    await tester.pumpAndSettle();
  }

  Future<void> tapSettled(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder findTab(String label) =>
      find.descendant(of: find.byType(AppTabBar), matching: find.text(label));

  /// Scrolls the page on the screen from its top to its end, a screenful at a
  /// time, and calls [look] at each place.
  Future<void> lookDownPage(
    WidgetTester tester,
    Future<void> Function() look,
  ) async {
    final page = tester.state<ScrollableState>(find.byType(Scrollable).first);
    final step = page.position.viewportDimension * 0.6;
    for (var place = 0.0; ; place += step) {
      page.position.jumpTo(place.clamp(0, page.position.maxScrollExtent));
      await tester.pumpAndSettle();
      await look();
      if (place >= page.position.maxScrollExtent) break;
    }
  }

  const tabs = ['Tonight', 'Recipes', 'Plan', 'Pantry', 'Shopping'];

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

  for (final brightness in Brightness.values) {
    testWidgets('the shell and the gallery meet the guidelines in '
        '${brightness.name}', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      final semantics = tester.ensureSemantics();
      await startApp(tester, const Size(400, 800));

      Future<void> expectGuidelines() async {
        for (final guideline in [
          androidTapTargetGuideline,
          iOSTapTargetGuideline,
          labeledTapTargetGuideline,
          textContrastGuideline,
        ]) {
          await expectLater(tester, meetsGuideline(guideline));
        }
      }

      for (final tab in tabs.reversed) {
        await tapSettled(tester, findTab(tab));
        await expectGuidelines();
      }
      await tapSettled(tester, find.text('Gallery'));
      await lookDownPage(tester, expectGuidelines);
      semantics.dispose();
    });
  }
}
