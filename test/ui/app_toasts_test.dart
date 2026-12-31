import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/ui/app_button.dart';
import 'package:kung_food/ui/app_sheet.dart';

import '../support/load_fonts.dart';
import '../support/pump_app.dart';

const _failure = 'That did not work. Try again.';

void main() {
  setUpAll(loadFonts);

  Future<void> pumpEmpty(WidgetTester tester) =>
      pumpInApp(tester, const SizedBox.expand());

  /// Pumps past the time given and the fade after it.
  Future<void> wait(WidgetTester tester, Duration time) async {
    await tester.pump(time);
    await tester.pumpAndSettle();
  }

  const second = Duration(seconds: 1);

  testWidgets('a message goes after 5 seconds', (tester) async {
    await pumpEmpty(tester);

    readToasts(tester).say('Saved.');
    await tester.pumpAndSettle();

    await wait(tester, second * 4);
    expect(find.text('Saved.'), findsOneWidget);
    await wait(tester, second);
    expect(find.text('Saved.'), findsNothing);
  });

  testWidgets('a failure and an offer to undo stay 8 seconds', (tester) async {
    await pumpEmpty(tester);

    for (final offer in [
      () => readToasts(tester).fail('Not saved.'),
      () => readToasts(tester).offerUndo('Not saved.', () async => null),
    ]) {
      offer();
      await tester.pumpAndSettle();
      await wait(tester, second * 7);
      expect(find.text('Not saved.'), findsOneWidget);
      await wait(tester, second);
      expect(find.text('Not saved.'), findsNothing);
    }
  });

  testWidgets('a new message takes the place of the last', (tester) async {
    var undone = 0;
    await pumpEmpty(tester);
    final toasts = readToasts(tester);

    toasts.offerUndo('Removed rice.', () async {
      undone++;
      return null;
    });
    await tester.pumpAndSettle();
    final old = tester.getCenter(find.text('Undo'));
    toasts.offerUndo('Removed flour.', () async => 'Flour is gone.');
    await tester.pumpAndSettle();

    expect(find.text('Removed rice.'), findsNothing);
    await tester.tapAt(old);
    await tester.pumpAndSettle();
    expect(undone, 0);
    expect(find.text('Flour is gone.'), findsOneWidget);
    await wait(tester, const Duration(seconds: 10));
  });

  testWidgets('Undo runs once, the offer goes at once, and then it says '
      '"Undone."', (tester) async {
    var undone = 0;
    final work = Completer<String?>();
    await pumpEmpty(tester);
    readToasts(tester).offerUndo('Removed rice.', () {
      undone++;
      return work.future;
    });
    await tester.pumpAndSettle();

    await tester.tap(find.text('Undo'));
    await tester.tap(find.text('Undo'));
    await tester.pump();

    expect(find.text('Removed rice.'), findsNothing);
    work.complete(null);
    await tester.pumpAndSettle();
    expect(undone, 1);
    expect(find.text('Undone.'), findsOneWidget);
    await wait(tester, const Duration(seconds: 10));
  });

  testWidgets('an undo that fails says why', (tester) async {
    await pumpEmpty(tester);
    readToasts(tester)
        .offerUndo('Removed rice.', () async => 'Rice is on the list again.');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(find.text('Rice is on the list again.'), findsOneWidget);
    await wait(tester, const Duration(seconds: 10));
  });

  testWidgets('an undo that throws is reported and told', (tester) async {
    await pumpEmpty(tester);
    readToasts(tester)
        .offerUndo('Removed rice.', () async => throw StateError('no room'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isStateError);
    expect(find.text(_failure), findsOneWidget);
    await wait(tester, const Duration(seconds: 10));
  });

  testWidgets('with a screen reader on, an offer to undo stays until closed', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pumpEmpty(tester);

    readToasts(tester).offerUndo('Removed rice.', () async => null);
    await tester.pumpAndSettle();
    await wait(tester, const Duration(minutes: 5));
    expect(find.text('Removed rice.'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Removed rice.'), findsNothing);

    readToasts(tester).say('Saved.');
    await tester.pumpAndSettle();
    await wait(tester, const Duration(seconds: 6));
    expect(find.text('Saved.'), findsNothing);
  });

  testWidgets('a screen reader turned on while an offer to undo shows keeps '
      'it', (tester) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pumpEmpty(tester);
    readToasts(tester).offerUndo('Removed rice.', () async => null);
    await tester.pumpAndSettle();
    await tester.pump(second * 2);

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    await tester.pumpAndSettle();
    await wait(tester, const Duration(minutes: 5));

    expect(find.text('Removed rice.'), findsOneWidget);
  });

  testWidgets('a message shown while an undo runs is not replaced by '
      '"Undone."', (tester) async {
    final work = Completer<String?>();
    await pumpEmpty(tester);
    readToasts(tester).offerUndo('Removed rice.', () => work.future);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    readToasts(tester).say('Saved.');

    work.complete(null);
    await tester.pumpAndSettle();

    expect(find.text('Saved.'), findsOneWidget);
    expect(find.text('Undone.'), findsNothing);
    await wait(tester, second * 10);
  });

  testWidgets('a failed undo is told over a newer message', (tester) async {
    final work = Completer<String?>();
    await pumpEmpty(tester);
    readToasts(tester).offerUndo('Removed rice.', () => work.future);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    readToasts(tester).say('Saved.');

    work.complete('Rice is on the list again.');
    await tester.pumpAndSettle();

    expect(find.text('Rice is on the list again.'), findsOneWidget);
    await wait(tester, second * 10);
  });

  for (final brightness in Brightness.values) {
    testWidgets('messages can be read in ${brightness.name}', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final semantics = tester.ensureSemantics();
      await pumpEmpty(tester);
      final toasts = readToasts(tester);

      for (final show in [
        () => toasts.say('Saved.'),
        () => toasts.fail('Not saved.'),
        () => toasts.offerUndo('Removed rice.', () async => null),
      ]) {
        show();
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }

      semantics.dispose();
      await wait(tester, second * 10);
    });
  }

  testWidgets('a keyboard taller than the room left breaks nothing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    addTearDown(tester.view.reset);
    await pumpEmpty(tester);

    readToasts(tester).say('Saved.');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await wait(tester, second * 6);
  });

  testWidgets('a message can be swiped away', (tester) async {
    await pumpEmpty(tester);
    readToasts(tester).say('Saved.');
    await tester.pumpAndSettle();

    await tester.drag(find.text('Saved.'), const Offset(600, 0));
    await tester.pumpAndSettle();

    expect(find.text('Saved.'), findsNothing);
    expect(readToasts(tester).current, isNull);
  });

  testWidgets('a screen reader reads a message out', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpEmpty(tester);

    readToasts(tester).say('Saved.');
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.text('Saved.')),
      isSemantics(label: 'Saved.', isLiveRegion: true),
    );
    semantics.dispose();
    await wait(tester, const Duration(seconds: 6));
  });

  testWidgets('a message is over an open sheet', (tester) async {
    await pumpEmpty(tester);
    openAppSheet(
      tester.element(find.byType(SizedBox).last),
      title: 'Plain yogurt',
      builder: (_) => const SizedBox(height: 500),
    );
    await tester.pumpAndSettle();

    readToasts(tester).say('Saved.');
    await tester.pumpAndSettle();

    expect(find.text('Saved.').hitTestable(), findsOneWidget);
    await wait(tester, const Duration(seconds: 6));
  });

  testWidgets('a message sits above the keyboard', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.reset);
    await pumpEmpty(tester);

    readToasts(tester).say('Saved.');
    await tester.pumpAndSettle();

    final bottom = tester.getBottomLeft(find.text('Saved.')).dy;
    expect(bottom, lessThan(500));
    expect(bottom, greaterThan(440));
    await wait(tester, const Duration(seconds: 6));
  });

  for (final (scale, place) in [(1.0, 'beside'), (2.0, 'under')]) {
    testWidgets('at $scale times the text size Undo is $place the words', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await pumpEmpty(tester);

      readToasts(tester).offerUndo('Removed rice.', () async => null);
      await tester.pumpAndSettle();

      final words = tester.getRect(find.text('Removed rice.'));
      final undo = tester.getRect(find.byType(AppButton));
      if (place == 'beside') {
        expect(undo.left, greaterThanOrEqualTo(words.right));
        expect(undo.top, lessThan(words.bottom));
      } else {
        expect(undo.top, greaterThanOrEqualTo(words.bottom));
      }
      await wait(tester, second * 9);
    });
  }

  testWidgets('with very large text the whole message and its Undo show', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 3.1;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pumpEmpty(tester);

    readToasts(tester).offerUndo('Removed rice.', () async => null);
    await tester.pumpAndSettle();

    final window = tester.getRect(find.byType(SingleChildScrollView));
    expect(
      window.bottom,
      greaterThanOrEqualTo(tester.getRect(find.byType(AppButton)).bottom),
    );
    await wait(tester, second * 9);
  });

  testWidgets('a message and a late undo after the app is gone break nothing '
      'and leave no timer', (tester) async {
    final work = Completer<String?>();
    await pumpEmpty(tester);
    final toasts = readToasts(tester);
    toasts.offerUndo('Removed rice.', () => work.future);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    toasts.say('Saved.');
    await tester.pump();

    await tester.pumpWidget(const SizedBox());
    work.complete(null);
    toasts.say('Too late.');
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
