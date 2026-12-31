import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/ui/app_button.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump_app.dart';

const _failure = 'That did not work. Try again.';

void main() {
  testWidgets('two taps do slow work once, and it is off until that is done', (
    tester,
  ) async {
    var runs = 0;
    final work = Completer<void>();
    await pumpInApp(
      tester,
      AppButton(
        label: 'Save',
        onTap: () {
          runs++;
          return work.future;
        },
      ),
    );

    await tester.tap(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(runs, 1);
    expect(
      tester.getSemantics(find.text('Save')),
      isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
    );

    work.complete();
    await tester.pump();
    await tester.tap(find.text('Save'));
    expect(runs, 2);
    await tester.pumpAndSettle();
  });

  testWidgets('a spinner shows only when work takes 300 ms', (tester) async {
    final work = Completer<void>();
    await pumpInApp(tester, AppButton(label: 'Save', onTap: () => work.future));

    await tester.tap(find.text('Save'));
    await tester.pump(const Duration(milliseconds: 299));
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.pump(const Duration(milliseconds: 1));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    work.complete();
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('work that fails is reported and told, and can be tried again', (
    tester,
  ) async {
    var runs = 0;
    await pumpInApp(
      tester,
      AppButton(
        label: 'Save',
        onTap: () async {
          runs++;
          throw StateError('no room');
        },
      ),
    );

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isStateError);
    expect(find.text(_failure), findsOneWidget);
    await tester.tap(find.text('Save'));
    expect(runs, 2);
    expect(tester.takeException(), isStateError);
    await tester.pumpAndSettle();
  });

  testWidgets('a button that is gone when its work fails breaks nothing, and '
      'the failure is still told', (tester) async {
    final work = Completer<void>();
    final shown = ValueNotifier(true);
    await pumpInApp(
      tester,
      ValueListenableBuilder(
        valueListenable: shown,
        builder: (context, isShown, _) => isShown
            ? AppButton(label: 'Save', onTap: () => work.future)
            : const SizedBox(),
      ),
    );

    await tester.tap(find.text('Save'));
    shown.value = false;
    await tester.pump();
    work.completeError(StateError('no room'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isStateError);
    expect(find.text(_failure), findsOneWidget);
  });

  /// Pumps a button that is on the screen while [shown] says so.
  Future<void> pumpRemovable(
    WidgetTester tester,
    ValueNotifier<bool> shown,
    Future<void> work,
  ) => pumpInApp(
    tester,
    ValueListenableBuilder(
      valueListenable: shown,
      builder: (context, isShown, _) => isShown
          ? AppButton(label: 'Save', onTap: () => work)
          : const SizedBox(),
    ),
  );

  testWidgets('a button removed after its spinner showed breaks nothing when '
      'the work is done', (tester) async {
    final work = Completer<void>();
    final shown = ValueNotifier(true);
    await pumpRemovable(tester, shown, work.future);
    await tester.tap(find.text('Save'));
    await tester.pump(const Duration(milliseconds: 400));

    shown.value = false;
    await tester.pump();
    work.complete();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('a button removed before its spinner shows breaks nothing as '
      'time passes', (tester) async {
    final work = Completer<void>();
    final shown = ValueNotifier(true);
    await pumpRemovable(tester, shown, work.future);
    await tester.tap(find.text('Save'));
    await tester.pump(const Duration(milliseconds: 100));

    shown.value = false;
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(tester.takeException(), isNull);
    work.complete();
  });

  testWidgets('a button with nothing to do is off', (tester) async {
    await pumpInApp(tester, const AppButton(label: 'Save', onTap: null));

    expect(
      tester.getSemantics(find.text('Save')),
      isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
    );
  });

  testWidgets('a long label wraps and the button grows with it', (
    tester,
  ) async {
    const label = 'Add everything for this week to the shopping list';
    await pumpInApp(
      tester,
      Center(
        child: SizedBox(
          width: 200,
          child: AppButton(label: 'Save', onTap: () async {}),
        ),
      ),
    );
    final short = tester.getSize(find.byType(AppButton)).height;
    expect(short, 48);

    await pumpInApp(
      tester,
      Center(
        child: SizedBox(
          width: 200,
          child: AppButton(label: label, onTap: () async {}),
        ),
      ),
    );

    expect(tester.getSize(find.byType(AppButton)).height, greaterThan(short));
    expect(tester.takeException(), isNull);
  });
}
