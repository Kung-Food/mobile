import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:kung_food/platform/sheet_answer.dart';
import 'package:kung_food/ui/app_avatar_button.dart';
import 'package:kung_food/ui/app_icon_button.dart';
import 'package:kung_food/ui/app_tab_bar.dart';

import '../../support/signed_in_app.dart';
import '../../support/test_phone.dart';
import '../../support/walk_app.dart';

const _field = 'kitchen.example.com';

void main() {
  late TestPhone phone;

  setUp(() {
    phone = TestPhone();
    phone.home;
  });

  Future<void> continueWith(WidgetTester tester, String typed) async {
    await tester.enterText(find.byType(EditableText), typed);
    await tapSettled(tester, find.text('Continue'));
  }

  testWidgets('a new install shows Connect, without tabs', (tester) async {
    await pumpPhone(tester, phone);

    expect(find.text('Kung Food'), findsOneWidget);
    expect(find.text('Sign in to your Kung Food server.'), findsOneWidget);
    expect(find.text('Server address'), findsOneWidget);
    expect(find.text(_field), findsOneWidget);
    expect(find.byType(AppTabBar), findsNothing);
  });

  testWidgets('a typed address opens its sign-in page, and one household is '
      'shown in its tabs', (tester) async {
    phone.network.findServer('kitchen.example.com');
    await pumpPhone(tester, phone);

    await continueWith(tester, 'Kitchen.Example.com/recipes');

    expect(phone.sheet.opened.single.origin, 'https://kitchen.example.com');
    expect(find.byType(AppTabBar), findsOneWidget);
    expect(find.text('Flat'), findsOneWidget);
  });

  testWidgets('the Done key does what Continue does', (tester) async {
    await pumpPhone(tester, phone);

    await tester.enterText(find.byType(EditableText), 'home.example.com');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.byType(AppTabBar), findsOneWidget);
  });

  final rows = <String, (void Function(TestPhone), String, String)>{
    'an http address': (
      (_) {},
      'http://home.example.com',
      'Only https addresses work.',
    ),
    'what is not an address': (
      (_) {},
      'my kitchen',
      'That is not a server address.',
    ),
    'no connection': (
      (phone) => phone.home.isUnreachable = true,
      'home.example.com',
      'Could not reach home.example.com. Check the address and your '
          'connection.',
    ),
    'an untrusted certificate': (
      (phone) => phone.home.isUntrusted = true,
      'home.example.com',
      'This phone does not trust the certificate of home.example.com.',
    ),
    'a 404': (
      (phone) => phone.home.intercept = (_) => http.Response('', 404),
      'home.example.com',
      'home.example.com is not a Kung Food server, or is too old for this app.',
    ),
    'a server below the level': (
      (phone) => phone.home
        ..apiLevel = 0
        ..oldestAppLevel = 0,
      'home.example.com',
      'home.example.com needs an update before this app can use it.',
    ),
    'a server above the app': (
      (phone) => phone.home
        ..apiLevel = 3
        ..oldestAppLevel = 3,
      'home.example.com',
      'Update the Kung Food app to use home.example.com.',
    ),
  };
  for (final MapEntry(key: name, value: (arrange, typed, words))
      in rows.entries) {
    testWidgets('$name is said under the field, which keeps what was '
        'typed', (tester) async {
      final semantics = tester.ensureSemantics();
      arrange(phone);
      await pumpPhone(tester, phone);

      await continueWith(tester, typed);

      expect(find.text(words), findsOneWidget);
      expect(
        tester.getSemantics(find.text(words)),
        isSemantics(isLiveRegion: true),
      );
      expect(find.text(typed), findsOneWidget);
      semantics.dispose();
    });
  }

  testWidgets('typing takes the words away', (tester) async {
    await pumpPhone(tester, phone);
    await continueWith(tester, 'http://home.example.com');

    await tester.enterText(find.byType(EditableText), 'home.example.com');
    await tester.pump();

    expect(find.text('Only https addresses work.'), findsNothing);
  });

  testWidgets('closing the sheet goes back without a message', (tester) async {
    phone.sheet.answer = (_) async => const SheetCancelled();
    await pumpPhone(tester, phone);

    await continueWith(tester, 'home.example.com');

    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('home.example.com'), findsOneWidget);
    expect(find.textContaining('did not'), findsNothing);
  });

  testWidgets('another failure says the sign-in did not finish', (
    tester,
  ) async {
    phone.sheet.answer = (_) async => const SheetFailed();
    await pumpPhone(tester, phone);

    await continueWith(tester, 'home.example.com');

    expect(find.text('The sign-in did not finish. Try again.'), findsOneWidget);
  });

  /// Has the app stopped while the page is open, and gives the page's answer
  /// to the app that starts again.
  Future<void> stopWhileSigningIn(WidgetTester tester) async {
    final page = Completer<Uri>();
    phone.sheet.answer = (address) {
      page.complete(address);
      return Completer<SheetAnswer>().future;
    };
    await pumpPhone(tester, phone);
    await tester.enterText(find.byType(EditableText), 'home.example.com');
    await tester.tap(find.text('Continue'));
    await tester.pump();
    phone.sheet.keptRedirect = phone.home.allow(await page.future);
    await tester.pumpWidget(const SizedBox());
  }

  testWidgets('an answer that comes after the app was stopped signs in when it '
      'starts again', (tester) async {
    await stopWhileSigningIn(tester);

    await pumpPhone(tester, phone);

    expect(find.byType(AppTabBar), findsOneWidget);
  });

  testWidgets('and one that fails is said', (tester) async {
    await stopWhileSigningIn(tester);
    phone.home.intercept = (request) =>
        request.path == '/oauth/token' ? http.Response('', 503) : null;

    await pumpPhone(tester, phone);

    expect(find.text('The sign-in did not finish. Try again.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('leaving the page while the server is asked opens no sign-in '
      'page', (tester) async {
    final signedIn = await createSignedInPhone();
    final held =
        signedIn.network.findServer('cabin.example.com').holds['/api/server'] =
            Completer<void>();
    await pumpPhone(tester, signedIn);
    await tapSettled(tester, find.byType(AppAvatarButton));
    await tapSettled(tester, find.text('Add a server'));
    await tester.enterText(find.byType(EditableText), 'cabin.example.com');
    await tester.tap(find.text('Continue'));
    await tester.pump();

    // Not settled: the spinner would run the clock past the request's limit.
    await tester.tap(find.byType(AppIconButton).last);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    held.complete();
    await tester.pumpAndSettle();

    expect(signedIn.sheet.opened, hasLength(1));
    expect(signedIn.secrets.values.keys, isNot(contains('attempt')));
  });

  testWidgets('Continue while a sign-in is taken up waits for it, and opens no '
      'page when it signs in', (tester) async {
    phone.network.findServer('home.example.com');
    final data = phone.startData();
    phone.home.holds['/api/auth/me'] = Completer<void>();
    unawaited(phone.signIn(data));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    data.dispose();
    final account = phone.home.holds['/api/auth/me'] = Completer<void>();
    await tester.pumpWidget(buildApp(phone));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    await tester.enterText(find.byType(EditableText), 'home.example.com');
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    expect(phone.sheet.opened, hasLength(1));

    account.complete();
    await tester.pumpAndSettle();

    expect(find.byType(AppTabBar), findsOneWidget);
    expect(phone.sheet.opened, hasLength(1));
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
  });
}
