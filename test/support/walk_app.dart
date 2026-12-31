import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/app/app.dart';
import 'package:kung_food/ui/app_tab_bar.dart';

/// Starts the app on a screen of this size.
Future<void> startApp(WidgetTester tester, Size screen) async {
  tester.view.physicalSize = screen;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(const KungFoodApp());
  await tester.pumpAndSettle();
}

/// Scrolls to a control and taps it, and waits until all is still.
Future<void> tapSettled(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Finds a tab in the bar by its label.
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

/// The labels of the tabs.
const tabs = ['Tonight', 'Recipes', 'Plan', 'Pantry', 'Shopping'];

/// Opens every tab and then the gallery, from its top to its end, and calls
/// [look] at each place.
Future<void> lookThroughApp(
  WidgetTester tester,
  Future<void> Function() look,
) async {
  for (final tab in tabs.reversed) {
    await tapSettled(tester, findTab(tab));
    await look();
  }
  await tapSettled(tester, find.text('Gallery'));
  await lookDownPage(tester, look);
}
