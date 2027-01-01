import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/app/open_page.dart';
import 'package:kung_food/features/gallery/gallery_screen.dart';
import 'package:kung_food/ui/app_page.dart';
import 'package:kung_food/ui/app_sheet.dart';
import 'package:kung_food/ui/app_tab_bar.dart';
import 'package:kung_food/ui/app_toasts.dart';

import '../support/signed_in_app.dart';

const _placeholder = 'This screen is not built yet.';

void main() {
  Future<void> startApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildApp(await createSignedInPhone()));
    await tester.pumpAndSettle();
  }

  Finder findTab(String label) =>
      find.descendant(of: find.byType(AppTabBar), matching: find.text(label));

  Future<void> selectTab(WidgetTester tester, String label) async {
    await tester.tap(findTab(label));
    await tester.pumpAndSettle();
  }

  /// Opens a page, long enough to scroll, on the tab that is shown.
  Future<void> openLongPage(WidgetTester tester, String title) async {
    openPage(
      tester.element(find.text(_placeholder)),
      (_) => AppPage(
        title: title,
        children: const [SizedBox(height: 2000), Text('The end')],
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> goBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  for (final title in ['Recipes', 'Plan', 'Pantry', 'Shopping']) {
    testWidgets('$title shows its title and that it is not built', (
      tester,
    ) async {
      await startApp(tester);

      await selectTab(tester, title);

      expect(find.text(title), findsNWidgets(2));
      expect(find.text(_placeholder), findsOneWidget);
    });
  }

  testWidgets('a tab keeps the page open in it and how far it is scrolled', (
    tester,
  ) async {
    await startApp(tester);
    await selectTab(tester, 'Recipes');
    await openLongPage(tester, 'A recipe');
    await tester.drag(find.text('A recipe'), const Offset(0, -300));
    await tester.pumpAndSettle();
    final place = tester.getTopLeft(find.text('A recipe'));

    await selectTab(tester, 'Plan');
    expect(find.text('A recipe'), findsNothing);
    await selectTab(tester, 'Recipes');

    expect(tester.getTopLeft(find.text('A recipe')), place);
  });

  testWidgets('a tap on the current tab goes back to its first page, and from '
      'there to the top', (tester) async {
    await startApp(tester);
    await selectTab(tester, 'Recipes');
    // A short screen with large text, so that the first page scrolls.
    tester.view.physicalSize = const Size(320, 300);
    tester.platformDispatcher.textScaleFactorTestValue = 3;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpAndSettle();
    final top = tester.getTopLeft(find.text(_placeholder));
    await tester.dragFrom(const Offset(160, 150), const Offset(0, -100));
    await tester.pumpAndSettle();
    final scrolled = tester.getTopLeft(find.text(_placeholder));
    expect(scrolled.dy, lessThan(top.dy));
    await openLongPage(tester, 'A recipe');

    await selectTab(tester, 'Recipes');
    expect(find.text('A recipe'), findsNothing);
    expect(tester.getTopLeft(find.text(_placeholder)), scrolled);

    await selectTab(tester, 'Recipes');
    expect(tester.getTopLeft(find.text(_placeholder)), top);
  });

  for (final isUnderAnother in [false, true]) {
    testWidgets('a tap on the current tab leaves a page that refuses to go, '
        '${isUnderAnother ? 'under another page' : 'on top'}', (tester) async {
      var refusals = 0;
      await startApp(tester);
      openPage(
        tester.element(find.text(_placeholder)),
        (_) => PopScope<void>(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) => refusals++,
          child: const AppPage(title: 'Unsaved', children: [Text('Kept')]),
        ),
      );
      await tester.pumpAndSettle();
      if (isUnderAnother) {
        openPage(
          tester.element(find.text('Kept')),
          (_) => const AppPage(title: 'Above', children: []),
        );
        await tester.pumpAndSettle();
      }

      await selectTab(tester, 'Tonight');

      expect(find.text('Above'), findsNothing);
      expect(find.text('Unsaved'), findsOneWidget);
      expect(refusals, 1);
    });
  }

  testWidgets(
    'Android back goes back in the tab, then to Tonight, then out of the app',
    (tester) async {
      final calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          calls.add(call);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      bool hasLeft() =>
          calls.any((call) => call.method == 'SystemNavigator.pop');
      Object? readHandlesBack() => calls
          .lastWhere(
            (call) => call.method == 'SystemNavigator.setFrameworkHandlesBack',
          )
          .arguments;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await startApp(tester);
      await selectTab(tester, 'Plan');
      await openLongPage(tester, 'A week');

      await goBack(tester);
      expect(find.text('A week'), findsNothing);
      expect(find.text('Plan'), findsNWidgets(2));
      expect(readHandlesBack(), isTrue);

      await goBack(tester);
      expect(find.text('Tonight'), findsNWidgets(2));
      // Android shows its own way out only when the app says it has no other.
      expect(readHandlesBack(), isFalse);
      expect(hasLeft(), isFalse);

      await goBack(tester);
      expect(hasLeft(), isTrue);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('on iPhone a swipe from the edge goes back', (tester) async {
    await startApp(tester);
    await selectTab(tester, 'Recipes');
    await openLongPage(tester, 'A recipe');

    await tester.dragFrom(const Offset(5, 400), const Offset(350, 0));
    await tester.pumpAndSettle();

    expect(find.text('A recipe'), findsNothing);
    expect(find.text(_placeholder), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('on iPhone a tap on the status bar scrolls the page to the top', (
    tester,
  ) async {
    // The status bar has a height only when the phone says so.
    tester.view.padding = const FakeViewPadding(top: 47);
    await startApp(tester);
    await openLongPage(tester, 'A recipe');
    final top = tester.getTopLeft(find.text('A recipe'));
    await tester.drag(find.text('A recipe'), const Offset(0, -300));
    await tester.pumpAndSettle();

    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'flutter/status_bar',
      const JSONMethodCodec().encodeMethodCall(
        const MethodCall('handleScrollToTop'),
      ),
      (_) {},
    );
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('A recipe')), top);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  Future<void> swipeBackOnAndroid(WidgetTester tester) async {
    Future<void> send(String method, [Object? arguments]) =>
        tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          'flutter/backgesture',
          const StandardMethodCodec().encodeMethodCall(
            MethodCall(method, arguments),
          ),
          (_) {},
        );
    await send('startBackGesture', {
      'touchOffset': [5.0, 400.0],
      'progress': 0.0,
      'swipeEdge': 0,
    });
    await tester.pump();
    await send('commitBackGesture');
    await tester.pumpAndSettle();
  }

  testWidgets(
    "Android's predictive back goes back in the tab that is shown, and no "
    'other',
    (tester) async {
      await startApp(tester);
      await selectTab(tester, 'Recipes');
      await openLongPage(tester, 'A recipe');
      await selectTab(tester, 'Plan');
      await openLongPage(tester, 'A week');

      await swipeBackOnAndroid(tester);

      expect(find.text('A week'), findsNothing);
      await selectTab(tester, 'Recipes');
      expect(find.text('A recipe'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    "Android's predictive back closes a sheet, not the page under it",
    (tester) async {
      await startApp(tester);
      await openLongPage(tester, 'A recipe');
      openAppSheet(
        tester.element(find.text('A recipe')),
        title: 'A sheet',
        builder: (_) => const SizedBox(height: 100),
      );
      await tester.pumpAndSettle();

      await swipeBackOnAndroid(tester);

      expect(find.text('A sheet'), findsNothing);
      expect(find.text('A recipe'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('a screen reader is told of the tabs and which one is current', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await startApp(tester);
    await selectTab(tester, 'Plan');

    expect(
      tester.getSemantics(findTab('Plan')),
      isSemantics(
        label: 'Plan',
        isButton: true,
        isSelected: true,
        role: SemanticsRole.tab,
      ),
    );
    expect(
      tester.getSemantics(findTab('Pantry')),
      isSemantics(
        label: 'Pantry',
        isButton: true,
        isSelected: false,
        role: SemanticsRole.tab,
      ),
    );
    semantics.dispose();
  });

  testWidgets('the labels of the tabs grow to 1.3 times and no more', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 3;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await startApp(tester);

    final label = tester.renderObject<RenderParagraph>(findTab('Plan'));

    expect(label.textScaler.scale(10), 13);
  });

  testWidgets('a sheet covers the tab bar', (tester) async {
    await startApp(tester);

    openAppSheet(
      tester.element(find.text(_placeholder)),
      title: 'A sheet',
      builder: (_) => const SizedBox(height: 100),
    );
    await tester.pumpAndSettle();

    expect(findTab('Plan').hitTestable(), findsNothing);
  });

  testWidgets('a message sits just above the tab bar', (tester) async {
    await startApp(tester);
    final bar = tester.getTopLeft(find.byType(AppTabBar)).dy;

    AppToasts.of(tester.element(find.text(_placeholder))).say('Saved.');
    await tester.pumpAndSettle();

    final bottom = tester.getBottomLeft(find.text('Saved.')).dy;
    expect(bottom, lessThan(bar));
    expect(bottom, greaterThan(bar - 40));
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });

  testWidgets('Tonight opens the gallery', (tester) async {
    await startApp(tester);

    await tester.tap(find.text('Gallery'));
    await tester.pumpAndSettle();

    expect(find.byType(GalleryScreen), findsOneWidget);
  });
}
