import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:kung_food/data/sign_in/sign_in_repository.dart';
import 'package:kung_food/domain/account.dart';
import 'package:kung_food/domain/connect_outcome.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/server_fit.dart';
import 'package:kung_food/domain/sign_out_outcome.dart';

import '../../support/fake_server.dart';
import '../../support/test_phone.dart';

void main() {
  late TestPhone phone;
  late ProviderContainer data;
  late FakeServer cabin;

  setUp(() async {
    phone = TestPhone();
    data = phone.startData();
    addTearDown(() => data.dispose());
    cabin = phone.network.findServer('cabin.example.com');
    cabin.households = {'shed': ('Shed', false)};
    await phone.signIn(data);
  });

  Future<Account> readAccount([String host = 'home.example.com']) async =>
      (await phone.readKitchens(data)).accounts
          .singleWhere((account) => account.server.host == host);

  Future<void> refresh() => phone.readRepository(data).refreshServers();

  Future<SignOutOutcome> signOutOfHome() async {
    final account = await readAccount();
    return phone.readRepository(data).signOut(account.server, account.id);
  }

  test('a refresh shows new, renamed and lost households', () async {
    phone.home.households = {
      'flat': ('Big flat', false),
      'new': ('New', false),
    };

    await refresh();

    expect(
      [
        for (final household in (await readAccount()).households)
          household.name,
      ],
      ['Big flat', 'New'],
    );
  });

  test('a server that cannot be reached changes nothing', () async {
    final before = phone.files.readText('kitchens.json');
    phone.home.isUnreachable = true;

    await refresh();

    expect(phone.files.readText('kitchens.json'), before);
  });

  test('a server that needs an update is noted, and not asked for its '
      'households', () async {
    phone.home
      ..apiLevel = 0
      ..oldestAppLevel = 0;
    phone.home.requests.clear();

    await refresh();

    expect((await readAccount()).fit, ServerFit.serverTooOld);
    expect(phone.home.listRequests('/api/households'), isEmpty);
  });

  test('a phone ended on the account page is signed out at the next ask, with '
      'its kitchens listed', () async {
    phone.home.endSignIns();

    await refresh();

    final account = await readAccount();
    expect(account.isSignedOut, isTrue);
    expect(account.households, isNotEmpty);
    expect((await phone.readKitchens(data)).open, isNotNull);
  });

  test('signing out revokes, and deletes the tokens and the entry, leaving the '
      'other as it was', () async {
    await phone.signIn(data, 'cabin.example.com');
    final other = await readAccount('cabin.example.com');

    expect(await signOutOfHome(), isA<SignedOut>());

    expect(phone.home.signIns.single.isEnded, isTrue);
    expect(cabin.signIns.single.isEnded, isFalse);
    final list = await phone.readKitchens(data);
    expect(list.accounts.single.server, other.server);
    expect(list.open?.householdId, 'shed');
    expect(phone.secrets.values.keys.single, contains('cabin'));
  });

  test('signing out with no signal signs out here and says so', () async {
    phone.home.isUnreachable = true;

    final outcome = await signOutOfHome();

    expect((outcome as SignedOutHereOnly).host, 'home.example.com');
    expect((await phone.readKitchens(data)).accounts, isEmpty);
    expect(phone.secrets.values, isEmpty);
  });

  test('signing out drops a sign-in of that server that still waits', () async {
    phone.secrets.failsDeleteOf = 'signing-in';
    await phone.signIn(data);
    phone.secrets.failsDeleteOf = null;
    phone.home.isUnreachable = true;

    await signOutOfHome();

    expect(phone.secrets.values, isEmpty);
    phone.home.isUnreachable = false;
    data.dispose();
    data = phone.startData();
    await data.read(signInRepositoryProvider).resumeSignIn();
    expect((await phone.readKitchens(data)).accounts, isEmpty);
  });

  test('signing out drops the waiting sign-in before it revokes', () async {
    phone.secrets.failsDeleteOf = 'signing-in';
    await phone.signIn(data);
    phone.secrets.failsDeleteOf = null;
    phone.home.holds['/oauth/revoke'] = Completer<void>();
    phone.home.requests.clear();

    unawaited(signOutOfHome());
    await pumpEventQueue();

    expect(phone.home.listRequests('/oauth/revoke'), hasLength(1));
    expect(phone.secrets.values.keys, isNot(contains('signing-in')));
  });

  test('signing out leaves the waiting sign-in of another server', () async {
    phone.secrets.failsDeleteOf = 'signing-in';
    await phone.signIn(data, 'cabin.example.com');
    phone.secrets.failsDeleteOf = null;

    await signOutOfHome();

    expect(phone.secrets.values.keys, contains('signing-in'));
  });

  test('signing out of an account whose sign-in had ended says signed '
      'out', () async {
    phone.home.endSignIns();
    await refresh();

    expect(await signOutOfHome(), isA<SignedOut>());
  });

  test('signing out with tokens that cannot be read signs out here only and '
      'says so', () async {
    phone.secrets.lostKeys.addAll(phone.secrets.listAccountKeys());

    expect(await signOutOfHome(), isA<SignedOutHereOnly>());

    expect((await phone.readKitchens(data)).accounts, isEmpty);
  });

  test('signing out while a renewal runs waits for it and revokes the newest '
      'token', () async {
    final account = await readAccount();
    final client = phone
        .readSessions(data)
        .openClient(account.server, account.id);
    phone.clock.advance(const Duration(hours: 2));
    final hold = phone.home.holds['/oauth/token'] = Completer<void>();
    final asking = client.get(account.server.buildUri('/api/households'));
    unawaited(asking.then<void>((_) {}, onError: (Object _) {}));
    await pumpEventQueue();

    final signingOut = signOutOfHome();
    await pumpEventQueue();
    expect(phone.home.listRequests('/oauth/revoke'), isEmpty);
    hold.complete();
    await signingOut;
    await pumpEventQueue();

    final newest = phone.home.signIns.single.givenFor.keys.last;
    expect(
      phone.home.listRequests('/oauth/revoke').single.form['token'],
      newest,
    );
    expect(phone.secrets.values, isEmpty);
    expect((await phone.readKitchens(data)).accounts, isEmpty);
  });

  test('households that arrive after signing out are not written', () async {
    final hold = phone.home.holds['/api/households'] = Completer<void>();
    final refreshing = refresh();
    await pumpEventQueue();

    await signOutOfHome();
    hold.complete();
    await refreshing;

    expect((await phone.readKitchens(data)).accounts, isEmpty);
    expect(phone.secrets.values, isEmpty);
  });

  test('households asked for before a new sign-in are not written over '
      'it', () async {
    phone.home.households = {'old': ('Old', false)};
    final hold = phone.home.holds['/api/households'] = Completer<void>();
    final refreshing = refresh();
    await pumpEventQueue();
    phone.home.households = {'flat': ('Flat', false)};
    await phone.signIn(data);

    hold.complete();
    await refreshing;

    expect((await readAccount()).households.single.id, 'flat');
  });

  test('a sign-in that ends after signing out keeps nothing', () async {
    final hold = phone.home.holds['/api/households'] = Completer<void>();
    final signingIn = phone.signIn(data);
    await pumpEventQueue();

    await signOutOfHome();
    hold.complete();
    await signingIn;

    expect((await phone.readKitchens(data)).accounts, isEmpty);
    expect(phone.secrets.values, isEmpty);
    expect(phone.home.signIns.map((signIn) => signIn.isEnded), [true, true]);
  });

  test('a switch during a refresh stays', () async {
    await phone.signIn(data, 'cabin.example.com');
    final account = await readAccount();
    final flat = Kitchen(
      server: account.server,
      accountId: account.id,
      householdId: 'flat',
    );
    final hold = cabin.holds['/api/households'] = Completer<void>();
    final refreshing = refresh();
    await pumpEventQueue();

    await phone.readRepository(data).openKitchen(flat);
    hold.complete();
    await refreshing;

    expect((await phone.readKitchens(data)).open, flat);
  });

  test('a new install, with no file, empties the secure store', () async {
    data.dispose();
    phone.files.files.clear();
    data = phone.startData();

    expect((await phone.readKitchens(data)).accounts, isEmpty);

    expect(phone.secrets.values, isEmpty);
    expect(phone.files.files, contains('kitchens.json'));
  });

  for (final (name, bytes) in [
    ('not JSON', utf8.encode('{"version":1,')),
    ('not text', [0xff, 0xfe]),
    ('of another version', utf8.encode('{"version":2}')),
    (
      'with an account that is not one',
      utf8.encode('{"version":1,"open":null,"accounts":[{}]}'),
    ),
  ]) {
    test('a file that is $name is put aside, and the secure store is '
        'kept', () async {
      data.dispose();
      phone.files.files['kitchens.json'] = bytes;
      final secrets = Map.of(phone.secrets.values);
      data = phone.startData();

      expect((await phone.readKitchens(data)).accounts, isEmpty);

      expect(phone.files.files['kitchens.damaged.json'], bytes);
      expect(phone.files.files, contains('kitchens.json'));
      expect(phone.secrets.values, secrets);
    });
  }

  test('a sign-in while there is another account keeps both', () async {
    phone.home.households = {'flat': ('Flat', false)};

    expect(
      await phone.signIn(data, 'cabin.example.com'),
      isA<ConnectSignedIn>(),
    );

    final list = await phone.readKitchens(data);
    expect(list.accounts, hasLength(2));
    expect(list.open?.householdId, 'shed');
  });

  test('a 503 for the households keeps them', () async {
    phone.home.intercept = (request) =>
        request.path == '/api/households' ? http.Response('', 503) : null;

    await refresh();

    expect((await readAccount()).households.single.name, 'Flat');
  });

  test('a damaged file stays until the new list is written over it, so a '
      'stop between does not empty the secure store', () async {
    final phone = TestPhone();
    var data = phone.startData();
    phone.files.files['kitchens.json'] = [1, 2, 3];
    phone.secrets.values['attempt'] = 'kept';
    phone.files.failsWritesOf.add('kitchens.json');
    await expectLater(phone.readKitchens(data), throwsA(anything));
    data.dispose();
    phone.files.failsWritesOf.clear();
    data = phone.startData();
    addTearDown(data.dispose);

    await phone.readKitchens(data);

    expect(phone.secrets.values, {'attempt': 'kept'});
    expect(phone.files.files['kitchens.damaged.json'], [1, 2, 3]);
  });

  test(
    'one account that cannot be refreshed does not stop the others',
    () async {
      final phone = TestPhone();
      final data = phone.startData();
      addTearDown(data.dispose);
      await phone.signIn(data);
      await phone.signIn(data, 'cabin.example.com');
      phone.secrets.failsReadsOf = 'tokens|https://home.example.com';
      phone.network.findServer('cabin.example.com').households = {
        'new': ('Renamed', false),
      };

      await expectLater(
        phone.readRepository(data).refreshServers(),
        throwsA(anything),
      );

      final list = await phone.readKitchens(data);
      expect(list.accounts.last.households.single.name, 'Renamed');
    },
  );
}
