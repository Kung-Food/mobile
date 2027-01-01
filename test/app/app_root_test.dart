import 'package:kung_food/platform/sheet_answer.dart';

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/ui/app_tab_bar.dart';
import 'package:kung_food/ui/app_toasts.dart';

import '../support/signed_in_app.dart';
import '../support/test_phone.dart';
import '../support/walk_app.dart';

void main() {
  Future<void> comeToFront(WidgetTester tester) async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('after a restart with no signal the kitchen is shown', (
    tester,
  ) async {
    final phone = await createSignedInPhone();
    phone.home.isUnreachable = true;

    await pumpPhone(tester, phone);

    expect(find.byType(AppTabBar), findsOneWidget);
    expect(find.text('Flat'), findsOneWidget);
  });

  testWidgets('the servers are asked at start and when the app comes to the '
      'front, and new names show', (tester) async {
    final phone = await createSignedInPhone();
    phone.home.households = {'flat': ('Big flat', false)};
    await pumpPhone(tester, phone);
    expect(find.text('Big flat'), findsOneWidget);

    phone.home.households = {'flat': ('Bigger flat', false)};
    await comeToFront(tester);

    expect(find.text('Bigger flat'), findsOneWidget);
  });

  testWidgets('when the open kitchen is gone the list of kitchens is shown', (
    tester,
  ) async {
    final phone = await createSignedInPhone();
    await pumpPhone(tester, phone);
    phone.home.households = {'other': ('Other', false)};

    await comeToFront(tester);

    expect(find.text('Kitchens'), findsOneWidget);
    expect(find.text('Other'), findsOneWidget);
    expect(find.byType(AppTabBar), findsNothing);
  });

  for (final (level, words) in [
    (0, 'home.example.com needs an update before this app can use it.'),
    (2, 'Update the Kung Food app to use home.example.com.'),
  ]) {
    testWidgets('an update that is needed is named above the tab bar: '
        'level $level', (tester) async {
      final phone = await createSignedInPhone();
      phone.home
        ..apiLevel = level
        ..oldestAppLevel = level;

      await pumpPhone(tester, phone);

      expect(find.text(words), findsOneWidget);
      expect(
        tester.getBottomLeft(find.text(words)).dy,
        lessThan(tester.getTopLeft(find.byType(AppTabBar)).dy),
      );
    });
  }

  testWidgets('nothing is said above the tab bar when all is well', (
    tester,
  ) async {
    final phone = TestPhone();
    await signInBefore(phone);
    await pumpPhone(tester, phone);

    expect(find.textContaining('update'), findsNothing);
    expect(find.textContaining('signed out'), findsNothing);
  });

  /// Collects what is reported, in place of failing the test.
  List<FlutterErrorDetails> collectReports() {
    final reports = <FlutterErrorDetails>[];
    final before = FlutterError.onError;
    FlutterError.onError = reports.add;
    addTearDown(() => FlutterError.onError = before);
    return reports;
  }

  testWidgets('a sign-in that cannot be taken up is reported, and the servers '
      'are still asked', (tester) async {
    final phone = await createSignedInPhone();
    phone.home.households = {'flat': ('Big flat', false)};
    phone.sheet.failsTaking = true;
    final before = FlutterError.onError;
    final reports = collectReports();

    await pumpPhone(tester, phone);
    FlutterError.onError = before;

    expect(reports.map((report) => report.library), ['kung_food']);
    expect(find.text('Big flat'), findsOneWidget);
    expect(find.text(AppToasts.didNotWork), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('servers that cannot be asked when the app comes to the front '
      'are reported', (tester) async {
    final phone = await createSignedInPhone();
    await pumpPhone(tester, phone);
    phone.secrets.failsReadsOf = 'tokens|';
    final before = FlutterError.onError;
    final reports = collectReports();

    await comeToFront(tester);
    FlutterError.onError = before;

    expect(reports.map((report) => report.library), ['kung_food']);
  });

  testWidgets('a list that cannot be read is said, and read again on Try '
      'again', (tester) async {
    final phone = await createSignedInPhone();
    phone.files.failsReads = true;
    final before = FlutterError.onError;
    collectReports();
    await pumpPhone(tester, phone);
    FlutterError.onError = before;
    expect(find.text('Kung Food'), findsOneWidget);
    expect(find.text('Your kitchens could not be read.'), findsOneWidget);

    phone.files.failsReads = false;
    await tapSettled(tester, find.text('Try again'));

    expect(find.byType(AppTabBar), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('and is read again when the app comes to the front', (
    tester,
  ) async {
    final phone = await createSignedInPhone();
    // So that asking the servers changes nothing in the list by itself.
    phone.home.isUnreachable = true;
    phone.files.failsReads = true;
    final before = FlutterError.onError;
    final reports = collectReports();
    await pumpPhone(tester, phone);
    await comeToFront(tester);
    FlutterError.onError = before;
    expect(reports.map((report) => report.library).toSet(), {'kung_food'});
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text(AppToasts.didNotWork), findsNothing);

    phone.files.failsReads = false;
    await comeToFront(tester);

    expect(find.byType(AppTabBar), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('a sign-in that could not be taken up at the start is when the '
      'app comes to the front', (tester) async {
    final phone = await createSignedInPhone();
    final cabin = phone.network.findServer('cabin.example.com')
      ..households = {'shed': ('Shed', false)};
    final data = phone.startData();
    final page = Completer<Uri>();
    phone.sheet.answer = (address) {
      page.complete(address);
      return Completer<SheetAnswer>().future;
    };
    unawaited(phone.signIn(data, 'cabin.example.com'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    phone.sheet.keptRedirect = cabin.allow(await page.future);
    data.dispose();
    phone.files.failingReads = 1;
    final before = FlutterError.onError;
    collectReports();
    await pumpPhone(tester, phone);
    FlutterError.onError = before;

    await comeToFront(tester);

    expect(find.text('Shed'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('coming to the front does not take the answer of an open '
      'page once the start is over', (tester) async {
    final phone = await createSignedInPhone();
    await pumpPhone(tester, phone);
    final answer = Uri.parse('dev.kungfood.app:/signed-in?code=a&state=b');
    phone.sheet.keptRedirect = answer;

    await comeToFront(tester);

    expect(phone.sheet.keptRedirect, answer);
  });
}
