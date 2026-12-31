import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/ui/app_page.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('a page has a back button only when there is something to go '
      'back to', (tester) async {
    await pumpInApp(tester, const AppPage(title: 'First', children: []));
    expect(find.bySemanticsLabel('Back'), findsNothing);

    Navigator.of(tester.element(find.text('First'))).push<void>(
      MaterialPageRoute(
        builder: (_) => const AppPage(title: 'Second', children: []),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsNothing);
    expect(find.text('First'), findsOneWidget);
  });

  testWidgets('with very large text a title grows to twice its size', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 3.1;
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await pumpInApp(tester, const AppPage(title: 'Shopping', children: []));

    final title = tester.renderObject<RenderParagraph>(find.text('Shopping'));
    expect(title.textScaler.scale(30), 60);
  });

  testWidgets('the page stays clear of a notch', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 120);
    addTearDown(tester.view.reset);

    await pumpInApp(tester, const AppPage(title: 'Pantry', children: []));

    expect(
      tester.getTopLeft(find.text('Pantry')).dy,
      greaterThanOrEqualTo(120 / tester.view.devicePixelRatio),
    );
  });

  testWidgets('on a wide screen the content is 640 wide in the middle', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpInApp(
      tester,
      const AppPage(
        title: 'Pantry',
        children: [SizedBox(key: Key('content'), height: 10)],
      ),
    );

    final content = tester.getRect(find.byKey(const Key('content')));
    expect(content.width, 640 - 32);
    expect(content.center.dx, 512);
  });

  for (final (brightness, icons) in [
    (Brightness.light, Brightness.dark),
    (Brightness.dark, Brightness.light),
  ]) {
    testWidgets('the status bar is readable in ${brightness.name}', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await pumpInApp(tester, const AppPage(title: 'Pantry', children: []));
      await tester.pumpAndSettle();

      expect(SystemChrome.latestStyle?.statusBarIconBrightness, icons);
      expect(SystemChrome.latestStyle?.statusBarBrightness, brightness);
    });
  }
}
