import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/data/database/kitchen_databases.dart';
import 'package:kung_food/domain/server_address.dart';
import 'package:kung_food/ui/app_avatar_button.dart';
import 'package:kung_food/ui/app_tab_bar.dart';

import '../support/signed_in_app.dart';
import '../support/test_phone.dart';
import '../support/walk_app.dart';

void main() {
  late TestPhone phone;

  setUp(() async {
    phone = await createSignedInPhone();
    phone.home.households = {'flat': ('Flat', false)};
  });

  /// Counts how often the stamps of a household were asked.
  int countSyncs(String household) => phone.home
      .listRequests('/api/households/$household/recipes/stamps')
      .length;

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

  testWidgets('recipes are synced at start and on coming to the front', (
    tester,
  ) async {
    await pumpPhone(tester, phone);
    expect(countSyncs('flat'), 1);

    phone.clock.advance(const Duration(minutes: 2));
    await comeToFront(tester);

    expect(countSyncs('flat'), 2);
  });

  testWidgets('a server that is slow to say what it is holds no sync up, and '
      'a kitchen it then names is synced too', (tester) async {
    phone.home.households = {
      'flat': ('Flat', false),
      'cabin': ('Cabin', false),
    };
    final hold = Completer<void>();
    phone.home.holds['/api/households'] = hold;

    await pumpPhone(tester, phone);

    expect((countSyncs('flat'), countSyncs('cabin')), (1, 0));

    hold.complete();
    await tester.pumpAndSettle();

    expect((countSyncs('flat'), countSyncs('cabin')), (1, 1));
  });

  testWidgets('and when another kitchen is opened', (tester) async {
    phone.home.households = {
      'flat': ('Flat', false),
      'cabin': ('Cabin', false),
    };
    await pumpPhone(tester, phone);
    expect((countSyncs('flat'), countSyncs('cabin')), (1, 1));

    phone.clock.advance(const Duration(minutes: 2));
    await tapSettled(tester, find.byType(AppAvatarButton));
    await tapSettled(tester, find.text('Cabin'));

    expect(countSyncs('cabin'), 2);
  });

  testWidgets('a database that no account has is deleted at start', (
    tester,
  ) async {
    const server = ServerAddress('gone.example.com', 443);
    final left = KitchenDatabases.buildFileName(server, 'gone');
    await phone.databases.openDatabase(left);

    await pumpPhone(tester, phone);

    expect(phone.databases.databases.keys, isNot(contains(left)));
    expect(phone.databases.databases, hasLength(1));
  });
  testWidgets('and when a kitchen that was signed out is signed in to again', (
    tester,
  ) async {
    await pumpPhone(tester, phone);
    phone.home.endSignIns();
    phone.clock.advance(const Duration(minutes: 2));
    await comeToFront(tester);
    final before = countSyncs('flat');
    final data = ProviderScope.containerOf(
      tester.element(find.byType(AppTabBar)),
    );

    await phone.signIn(data);
    await tester.pumpAndSettle();

    expect(countSyncs('flat'), before + 1);
  });

  testWidgets('old databases are not deleted before a sign-in that waits was '
      'taken up', (tester) async {
    const server = ServerAddress('gone.example.com', 443);
    final left = KitchenDatabases.buildFileName(server, 'gone');
    await phone.databases.openDatabase(left);
    phone.secrets.failsReadsOf = 'signing-in';
    // The app reports what it could not take up.
    final report = FlutterError.onError;
    FlutterError.onError = (_) {};
    try {
      await pumpPhone(tester, phone);
    } finally {
      FlutterError.onError = report;
    }

    expect(phone.databases.databases.keys, contains(left));

    phone.secrets.failsReadsOf = null;
    await tester.pump(const Duration(seconds: 9));
    await comeToFront(tester);

    expect(phone.databases.databases.keys, isNot(contains(left)));
  });
}
