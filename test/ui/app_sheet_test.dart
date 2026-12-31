import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/ui/app_sheet.dart';
import 'package:kung_food/ui/generated/app_colors.dart';
import 'package:material_ui/material_ui.dart';

import '../support/load_fonts.dart';
import '../support/pump_app.dart';

const _sheet = Key('sheet body');
var _moves = 0;

void main() {
  setUpAll(loadFonts);

  Future<void> openSheet(
    WidgetTester tester, {
    double height = 100,
    Size screen = const Size(400, 800),
    bool isOnSecondPage = false,
  }) async {
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const page = SizedBox.expand(key: Key('page'));
    await pumpInApp(tester, isOnSecondPage ? const SizedBox() : page);
    if (isOnSecondPage) {
      unawaited(
        tester
            .state<NavigatorState>(find.byType(Navigator))
            .push(MaterialPageRoute<void>(builder: (_) => page)),
      );
      await tester.pumpAndSettle();
    }
    openAppSheet(
      tester.element(find.byKey(const Key('page'))),
      title: 'Plain yogurt',
      description: 'Use by tomorrow',
      builder: (_) => Column(
        key: _sheet,
        children: [
          SizedBox(height: height),
          const Text('The end'),
        ],
      ),
      foot: (_) => const SizedBox(height: 40, child: Text('Foot')),
    );
    await tester.pumpAndSettle();
  }

  final ways = <String, Future<void> Function(WidgetTester)>{
    'its X': (tester) => tester.tap(find.bySemanticsLabel('Close')),
    'a swipe down': (tester) =>
        tester.fling(find.text('Plain yogurt'), const Offset(0, 400), 1000),
    'a tap beside it': (tester) => tester.tapAt(const Offset(200, 20)),
    'back': (tester) => tester.binding.handlePopRoute(),
  };
  for (final MapEntry(key: way, value: close) in ways.entries) {
    testWidgets('a sheet closes by $way', (tester) async {
      await openSheet(tester);
      expect(find.text('Use by tomorrow'), findsOneWidget);

      await close(tester);
      await tester.pumpAndSettle();

      expect(find.text('Plain yogurt'), findsNothing);
    });
  }

  testWidgets('long content scrolls in a sheet at most 90% high, and the foot '
      'stays', (tester) async {
    await openSheet(tester, height: 2000);

    expect(
      tester.getTopLeft(find.text('Plain yogurt')).dy,
      greaterThanOrEqualTo(80),
    );
    final foot = tester.getRect(find.text('Foot'));
    expect(foot.bottom, lessThanOrEqualTo(800));
    expect(find.text('The end').hitTestable(), findsNothing);

    await tester.dragFrom(const Offset(200, 400), const Offset(0, -3000));
    await tester.pumpAndSettle();

    expect(find.text('The end').hitTestable(), findsOneWidget);
    expect(tester.getRect(find.text('Foot')), foot);
  });

  testWidgets('the foot stays above the home indicator and the keyboard', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(bottom: 34);
    await openSheet(tester, height: 2000);
    expect(
      tester.getRect(find.text('Foot')).top + 40,
      lessThanOrEqualTo(800 - 34),
    );

    tester.view.padding = const FakeViewPadding();
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();

    expect(tester.getRect(find.text('Foot')).top + 40, lessThanOrEqualTo(500));
    expect(tester.takeException(), isNull);
  });

  testWidgets('with very large text the title and the X stay while the content '
      'scrolls, and a swipe down on the title still closes', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 3.1;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await openSheet(tester, height: 2000, screen: const Size(320, 568));
    final title = tester.getTopLeft(find.text('Plain yogurt'));

    await tester.dragFrom(const Offset(160, 400), const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('Plain yogurt')), title);
    expect(find.bySemanticsLabel('Close').hitTestable(), findsOneWidget);

    await tester.flingFrom(
      title + const Offset(10, 10),
      const Offset(0, 300),
      1000,
    );
    await tester.pumpAndSettle();

    expect(find.text('Plain yogurt'), findsNothing);
  }, variant: TargetPlatformVariant.mobile());

  group('a title too tall for its place', () {
    /// Opens a sheet whose title scrolls, and pulls it by each distance in
    /// turn without letting go.
    Future<TestGesture> pullTitle(
      WidgetTester tester,
      List<double> distances, {
      bool isOnSecondPage = false,
    }) async {
      tester.platformDispatcher.textScaleFactorTestValue = 3.1;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await openSheet(
        tester,
        height: 2000,
        screen: const Size(320, 568),
        isOnSecondPage: isOnSecondPage,
      );
      final finger = await tester.startGesture(
        tester.getTopLeft(find.text('Plain yogurt')) + const Offset(10, 10),
      );
      for (final distance in distances) {
        for (var step = 0; step < 10; step++) {
          await finger.moveBy(
            Offset(0, distance / 10),
            timeStamp: Duration(milliseconds: 100 * ++_moves),
          );
          await tester.pump();
        }
      }
      return finger;
    }

    Future<void> letGo(WidgetTester tester, TestGesture finger) async {
      await finger.up(timeStamp: Duration(milliseconds: 100 * ++_moves));
      await tester.pumpAndSettle();
    }

    testWidgets('closes the sheet when it is pulled down slowly', (
      tester,
    ) async {
      await letGo(tester, await pullTitle(tester, [120]));

      expect(find.text('Plain yogurt'), findsNothing);
    });

    testWidgets('closes the sheet after a short quick pull', (tester) async {
      await letGo(tester, await pullTitle(tester, [0]));
      await tester.fling(find.text('Plain yogurt'), const Offset(0, 50), 1500);
      await tester.pumpAndSettle();

      expect(find.text('Plain yogurt'), findsNothing);
    });

    testWidgets('keeps the sheet after a short slow pull', (tester) async {
      await letGo(tester, await pullTitle(tester, [40]));

      expect(find.text('Plain yogurt'), findsOneWidget);
    });

    testWidgets('keeps the sheet when the pull is taken back', (tester) async {
      await letGo(tester, await pullTitle(tester, [120, -110]));

      expect(find.text('Plain yogurt'), findsOneWidget);
    });

    testWidgets('keeps the sheet when the pull is flicked back', (
      tester,
    ) async {
      final finger = await pullTitle(tester, [200]);
      for (var step = 0; step < 8; step++) {
        await finger.moveBy(
          const Offset(0, -10),
          timeStamp: Duration(milliseconds: 100 * _moves + 5 * (step + 1)),
        );
      }
      await finger.up(timeStamp: Duration(milliseconds: 100 * _moves + 41));
      await tester.pumpAndSettle();

      expect(find.text('Plain yogurt'), findsOneWidget);
    });

    testWidgets(
      'keeps the sheet when a slow pull only scrolls the title back',
      (tester) async {
        await letGo(tester, await pullTitle(tester, [-90]));
        await tester.timedDrag(
          find.text('Plain yogurt'),
          const Offset(0, 70),
          const Duration(seconds: 2),
        );
        await tester.pumpAndSettle();

        expect(find.text('Plain yogurt'), findsOneWidget);
      },
    );

    testWidgets('keeps the sheet when a screen reader scrolls the title down '
        'and back', (tester) async {
      final semantics = tester.ensureSemantics();
      await letGo(tester, await pullTitle(tester, [0]));
      final title = find.semantics.ancestor(
        of: find.semantics.byLabel('Plain yogurt'),
        matching: find.semantics.scrollable(),
      );
      for (final action in [
        SemanticsAction.scrollUp,
        SemanticsAction.scrollDown,
      ]) {
        tester.semantics.performAction(title, action);
        await tester.pumpAndSettle();
      }

      expect(find.text('Plain yogurt'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('keeps the sheet when the phone takes the touch away', (
      tester,
    ) async {
      final finger = await pullTitle(tester, [120]);
      await finger.cancel();
      await tester.pumpAndSettle();

      expect(find.text('Plain yogurt'), findsOneWidget);
    });

    testWidgets('closes the sheet when the phone turns dark in the pull', (
      tester,
    ) async {
      final finger = await pullTitle(tester, [120]);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pump(const Duration(seconds: 1));
      await letGo(tester, finger);

      expect(find.text('Plain yogurt'), findsNothing);
    });

    testWidgets('leaves the page under it when back closes the sheet in the '
        'pull', (tester) async {
      final finger = await pullTitle(tester, [120], isOnSecondPage: true);
      await tester.binding.handlePopRoute();
      await letGo(tester, finger);

      expect(find.text('Plain yogurt'), findsNothing);
      expect(find.byKey(const Key('page')), findsOneWidget);
    });

    testWidgets('leaves what opens over the sheet in the pull', (tester) async {
      final finger = await pullTitle(tester, [120]);
      openAppSheet(
        tester.element(find.byKey(const Key('page'), skipOffstage: false)),
        title: 'Rye loaf',
        builder: (_) => const SizedBox(height: 40),
      );
      await tester.pump();
      await letGo(tester, finger);

      expect(find.text('Rye loaf'), findsOneWidget);
      expect(find.text('Plain yogurt'), findsOneWidget);
    });

    testWidgets('leaves room for the content', (tester) async {
      await openSheet(tester, height: 2000, screen: const Size(320, 568));
      tester.platformDispatcher.textScaleFactorTestValue = 3.1;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpAndSettle();

      final content = tester.getRect(
        find
            .ancestor(
              of: find.byKey(_sheet),
              matching: find.byType(SingleChildScrollView),
            )
            .first,
      );
      expect(content.height, greaterThanOrEqualTo(100));
    });
  });

  testWidgets('a keyboard taller than the room left breaks nothing', (
    tester,
  ) async {
    await openSheet(tester);

    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('an open sheet turns dark with the phone', (tester) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await openSheet(tester);
    Color readGround() => tester
        .widgetList<Material>(
          find.ancestor(
            of: find.text('Plain yogurt'),
            matching: find.byType(Material),
          ),
        )
        .map((material) => material.color)
        .nonNulls
        .firstWhere((color) => color.a > 0);
    expect(readGround(), AppColors.light.surface);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();

    expect(readGround(), AppColors.dark.surface);
  });

  testWidgets('a sheet stays clear of a notch', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 120);
    tester.view.viewPadding = const FakeViewPadding(top: 120);
    await openSheet(tester, height: 2000);

    expect(
      tester.getTopLeft(find.text('Plain yogurt')).dy,
      greaterThanOrEqualTo(120),
    );
  });

  testWidgets('on a wide screen a sheet is 576 wide in the middle', (
    tester,
  ) async {
    await openSheet(tester, screen: const Size(1024, 800));

    final body = tester.getRect(find.byKey(_sheet));
    expect(body.width, lessThanOrEqualTo(576));
    expect(body.center.dx, 512);
  });
}
