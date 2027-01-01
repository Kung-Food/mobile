import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:kung_food/data/api/server_refused_exception.dart';
import 'package:kung_food/data/api/server_unreached_exception.dart';
import 'package:kung_food/data/session/access_answer.dart';
import 'package:kung_food/data/session/sign_in_session.dart';
import 'package:kung_food/data/session/token_store.dart';
import 'package:kung_food/data/sign_in/bearer_client.dart';
import 'package:kung_food/domain/server_address.dart';

import '../../support/test_phone.dart';

void main() {
  late TestPhone phone;
  late ProviderContainer data;
  late ServerAddress server;
  late String key;

  setUp(() async {
    phone = TestPhone();
    data = phone.startData();
    addTearDown(() => data.dispose());
    await phone.signIn(data);
    final account = (await phone.readKitchens(data)).accounts.single;
    server = account.server;
    key = TokenStore.buildKey(server, account.id);
    phone.home.requests.clear();
  });

  SignInSession findSession() =>
      phone.readSessions(data).findSession(server, phone.home.accountId);

  /// Sends a request as a repository of the account would.
  Future<http.Response> ask([String path = '/api/households']) => phone
      .readSessions(data)
      .openClient(server, phone.home.accountId)
      .get(server.buildUri(path));

  /// Restarts the app a day later.
  void restartNextDay() {
    data.dispose();
    phone.clock.advance(const Duration(days: 1));
    data = phone.startData();
  }

  Future<bool> isSignedOut() async =>
      (await phone.readKitchens(data)).accounts.single.isSignedOut;

  test('a token with more than a minute left is sent as it is', () async {
    phone.clock.advance(const Duration(minutes: 58));

    await ask();

    expect(phone.home.listRenewals(), isEmpty);
  });

  test('a token with less than a minute left is renewed first', () async {
    phone.clock.advance(const Duration(minutes: 59, seconds: 30));

    await ask();

    expect(phone.home.listRenewals(), hasLength(1));
    expect(phone.home.listRequests('/api/households'), hasLength(1));
  });

  test('a renewal sends what the server expects', () async {
    phone.clock.advance(const Duration(hours: 2));
    final refresh = phone.secrets.listTokenValues().single;

    await ask();

    final form = phone.home.listRenewals().single.form;
    expect(refresh, contains(form['refresh_token']));
    expect(form, {
      'grant_type': 'refresh_token',
      'refresh_token': form['refresh_token'],
      'client_id': 'kungfood-app',
      'resource': 'https://home.example.com/api',
    });
  });

  test('three requests at once send one renewal and all get their '
      'answer', () async {
    phone.clock.advance(const Duration(hours: 2));

    final answers = await Future.wait([ask(), ask(), ask()]);

    expect(answers.map((answer) => answer.statusCode), [200, 200, 200]);
    expect(phone.home.listRenewals(), hasLength(1));
  });

  test('two sessions of one account never renew at once', () async {
    final sessions = phone.readSessions(data);
    final second = SignInSession(
      server: server,
      accountId: phone.home.accountId,
      tokens: sessions.tokens,
      locks: sessions.locks,
      oauth: sessions.oauth,
      clock: phone.clock,
      onEnded: () async {},
    );
    phone.clock.advance(const Duration(hours: 2));

    final answers = await Future.wait([
      findSession().readAccess(),
      second.readAccess(),
    ]);

    expect(answers, everyElement(isA<AccessGiven>()));
    expect(phone.home.listRenewals(), hasLength(1));
  });

  test('after a 401 the sign-in is renewed and the request sent once '
      'more', () async {
    var refusals = 1;
    phone.home.intercept = (request) =>
        request.path == '/api/households' && refusals-- > 0
        ? http.Response('', 401)
        : null;

    final answer = await ask();

    expect(answer.statusCode, 200);
    final [first, second] = phone.home.listRequests('/api/households');
    expect(second.token, isNot(first.token));
    expect(phone.home.listRenewals(), hasLength(1));
  });

  test('a second 401 is the answer, and keeps the sign-in', () async {
    phone.home.intercept = (request) =>
        request.path == '/api/households' ? http.Response('', 401) : null;

    await expectLater(ask(), throwsA(isA<ServerRefusedException>()));

    expect(phone.home.listRequests('/api/households'), hasLength(2));
    expect(await isSignedOut(), isFalse);
  });

  test('a body that can be read only once is not sent again', () async {
    phone.home.intercept = (request) =>
        request.path == '/api/households' ? http.Response('', 401) : null;
    final request = http.MultipartRequest(
      'POST',
      server.buildUri('/api/households'),
    )..fields['a'] = 'b';

    await expectLater(
      phone
          .readSessions(data)
          .openClient(server, phone.home.accountId)
          .send(request),
      throwsA(isA<ServerRefusedException>()),
    );

    expect(phone.home.listRequests('/api/households'), hasLength(1));
    expect(phone.home.listRenewals(), hasLength(1));
  });

  test('a token goes to no other origin', () async {
    final other = phone.network.findServer('other.example.com');
    final client = phone
        .readSessions(data)
        .openClient(server, phone.home.accountId);

    for (final address in [
      'https://other.example.com/api/households',
      'https://home.example.com:8443/api/households',
      'http://home.example.com/api/households',
    ]) {
      await expectLater(
        client.get(Uri.parse(address)),
        throwsStateError,
        reason: address,
      );
    }

    expect(other.requests, isEmpty);
    expect(phone.home.requests, isEmpty);
  });

  test('a redirect is not followed', () async {
    final other = phone.network.findServer('other.example.com');
    phone.home.intercept = (request) => http.Response(
      '',
      302,
      headers: {'location': 'https://other.example.com/api/households'},
    );

    await expectLater(ask(), throwsA(isA<ServerRefusedException>()));

    expect(other.requests, isEmpty);
  });

  final notEnding = <String, http.Response?>{
    'a 503': http.Response('Down for a moment', 503),
    'a 500 with invalid_grant': http.Response('{"error":"invalid_grant"}', 500),
    'another OAuth error': http.Response('{"error":"invalid_client"}', 400),
    'a 400 page': http.Response('<html>invalid_grant</html>', 400),
    'a page of a Wi-Fi': http.Response('<html>Sign in to Wi-Fi</html>', 200),
    'a 401': http.Response('{"error":"invalid_grant"}', 401),
    'a redirect': http.Response('', 302),
    'no signal': null,
  };
  for (final MapEntry(key: name, value: answer) in notEnding.entries) {
    test('$name as the answer to a renewal keeps the sign-in', () async {
      phone.clock.advance(const Duration(hours: 2));
      final before = Map.of(phone.secrets.values);
      if (answer == null) {
        phone.home.isUnreachable = true;
      } else {
        phone.home.intercept = (request) =>
            request.path == '/oauth/token' ? answer : null;
      }

      await expectLater(ask(), throwsA(isA<ServerUnreachedException>()));

      expect(await isSignedOut(), isFalse);
      expect(phone.secrets.values, before);
    });
  }

  test(
    'a token that is still good is sent when it cannot be renewed',
    () async {
      phone.clock.advance(const Duration(minutes: 59, seconds: 30));
      phone.home.intercept = (request) =>
          request.path == '/oauth/token' ? http.Response('', 503) : null;

      final answer = await ask();

      expect(answer.statusCode, 200);
    },
  );

  test('invalid_grant ends the sign-in: the tokens go and the kitchens '
      'stay', () async {
    phone.home.endSignIns();

    await expectLater(ask(), throwsA(isA<ServerRefusedException>()));

    expect(phone.secrets.listTokenValues(), isEmpty);
    final account = (await phone.readKitchens(data)).accounts.single;
    expect(account.isSignedOut, isTrue);
    expect(account.households, isNotEmpty);
    await expectLater(ask(), throwsA(isA<ServerRefusedException>()));
    expect(phone.home.listRenewals(), hasLength(1));
  });

  test('a renewal whose answer was lost is sent again a day later with the '
      'same token', () async {
    phone.clock.advance(const Duration(hours: 2));
    phone.home.losses.add('/oauth/token');
    await expectLater(ask(), throwsA(isA<ServerUnreachedException>()));

    restartNextDay();
    final answer = await ask();

    expect(answer.statusCode, 200);
    final [first, second] = phone.home.listRenewals();
    expect(second.form['refresh_token'], first.form['refresh_token']);
    expect(await isSignedOut(), isFalse);
  });

  test('each renewal keeps the new refresh token for the next', () async {
    for (var day = 0; day < 3; day++) {
      restartNextDay();
      expect((await ask()).statusCode, 200);
    }

    final sent = [
      for (final renewal in phone.home.listRenewals())
        renewal.form['refresh_token'],
    ];
    expect(sent.toSet(), hasLength(3));
  });

  test('when the new tokens cannot be stored the old pair stays and the call '
      'fails', () async {
    phone.clock.advance(const Duration(hours: 2));
    final before = Map.of(phone.secrets.values);
    phone.secrets.failsWrites = true;

    await expectLater(ask(), throwsA(isA<PlatformException>()));

    expect(phone.secrets.values, before);
    expect(phone.home.listRequests('/api/households'), isEmpty);
    expect(await isSignedOut(), isFalse);

    // The same pair renews once the store takes writes again.
    phone.secrets.failsWrites = false;
    expect((await ask()).statusCode, 200);
  });

  test('an app stopped before the old pair was deleted starts with the newer '
      'one', () async {
    phone.clock.advance(const Duration(hours: 2));
    phone.secrets.failsDeletes = true;
    await ask();
    final newest = phone.home.listRequests('/api/households').single.token;
    data.dispose();
    data = phone.startData();
    phone.home.requests.clear();

    await ask();

    expect(phone.home.listRequests('/api/households').single.token, newest);
    expect(phone.home.listRenewals(), isEmpty);
  });

  test('a renewal keeps one pair', () async {
    for (var i = 0; i < 3; i++) {
      phone.clock.advance(const Duration(hours: 2));
      await ask();
      expect(phone.secrets.listAccountKeys(), hasLength(1));
    }
  });

  test('a pair that cannot be deleted does not keep the other', () async {
    phone.clock.advance(const Duration(hours: 2));
    phone.secrets.failsDeletes = true;
    await ask();
    phone.secrets.failsDeletes = false;
    final [first, second] = phone.secrets.listAccountKeys()..sort();
    phone.secrets.failsDeleteOf = first;

    await expectLater(
      phone.readSessions(data).tokens.deleteTokens(key),
      throwsA(isA<PlatformException>()),
    );

    expect(phone.secrets.listAccountKeys(), [first]);
    expect(phone.secrets.values.keys, isNot(contains(second)));
  });

  test('reading never deletes what cannot be read', () async {
    final slot = phone.secrets.listAccountKeys().single;
    phone.secrets.lostKeys.add(slot);

    await phone.readSessions(data).tokens.readTokens(key);

    expect(phone.secrets.values.keys, contains(slot));
  });

  test('a request refused with an old token after another renewed does not '
      'renew again', () async {
    final session = findSession();
    final old = (await session.readAccess() as AccessGiven).token;
    await session.renewRefusedAccess(old);

    final answer = await session.renewRefusedAccess(old);

    expect((answer as AccessGiven).token, isNot(old));
    expect(phone.home.listRenewals(), hasLength(1));
  });

  test('a key that is gone from the phone signs the account out', () async {
    phone.secrets.lostKeys.addAll(phone.secrets.listAccountKeys());

    await expectLater(ask(), throwsA(isA<ServerRefusedException>()));

    expect(await isSignedOut(), isTrue);
  });

  test('no token is in the file', () async {
    final file = phone.files.readText('kitchens.json');
    expect(file, contains('sam@example.com'));
    expect(file, isNot(contains('access-')));
    expect(file, isNot(contains('refresh-')));
  });

  test('the client of a new sign-in refuses another origin', () {
    final client = BearerClient(
      phone.readSessions(data).client,
      server,
      'secret',
    );

    expect(
      () => client.get(Uri.parse('https://evil.example.com/api')),
      throwsStateError,
    );
    expect(phone.home.requests, isEmpty);
  });

  test('the newest pair counts, whichever slot it is in', () async {
    phone.clock.advance(const Duration(hours: 2));
    await ask();
    phone.clock.advance(const Duration(hours: 2));
    phone.secrets.failsDeletes = true;
    await ask();
    final newest = phone.home.listRequests('/api/households').last.token;

    final tokens = await phone.readSessions(data).tokens.readTokens(key);

    expect(phone.secrets.listAccountKeys(), hasLength(2));
    expect(tokens?.access, newest);
  });
}
